-- ============================================================================
-- Production-ready rehearsal schema: migrations 026-040.
--
-- Mirrors db/migrations/026_coach_pilot_schema.sql through
-- db/migrations/040_training_generation_provenance.sql with IF NOT EXISTS
-- guards so the file can be re-applied to a database that already ran the
-- migrations. Includes staging's 027_practice_context_flag
-- (sessions.context.synthetic -> practice and coach_current gating on practice
-- or legacy synthetic) and 028_coach_feedback_sentence (coach_result.feedback),
-- plus Milestone 6's 035_legacy_session_progress, 036_clinical_validity,
-- 037_backup_runs, 038_recovery_test_runs, 039_multimodal_http, and
-- 040_training_generation_provenance.
--
-- Migrations 027-040 depend on base tables and columns from earlier
-- migrations (workspaces, users.workspace_id, audit_logs, sessions,
-- training_session_messages, audio_recordings, transcriptions,
-- multimodal_fusion_results). Some rehearsal harnesses apply this file after
-- a minimal 017 schema that has only users(id), sessions(id, therapist_id,
-- session_type, context) and training_session_messages. Blocks whose
-- prerequisite tables or columns are absent are skipped there so the coach
-- pilot tables, the updated coach_current view, and the 4-column sessions
-- shape still work. This file is a rehearsal mirror, not a replacement for the
-- migration runner.
-- ============================================================================

BEGIN;

-- ---------------------------------------------------------------------------
-- Migration 026: coach pilot serving schema
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS coach_assignment (
  session_id uuid PRIMARY KEY REFERENCES sessions(id) ON DELETE CASCADE,
  tenant uuid NOT NULL,
  trainee uuid NOT NULL,
  faculty uuid NOT NULL,
  opening text NOT NULL CHECK(length(opening) BETWEEN 1 AND 2000),
  release text NOT NULL CHECK(release ~ '^[a-f0-9]{64}$'),
  expires timestamptz NOT NULL,
  revoked boolean NOT NULL DEFAULT true,
  epoch uuid NOT NULL DEFAULT gen_random_uuid(),
  CHECK(trainee <> faculty)
);

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_trigger WHERE tgname = 'rotate'
      AND tgrelid = 'coach_assignment'::regclass
  ) THEN
    CREATE FUNCTION coach_rotate() RETURNS trigger LANGUAGE plpgsql AS $fn$
    BEGIN
      NEW.epoch := gen_random_uuid();
      RETURN NEW;
    END $fn$;
    CREATE TRIGGER rotate BEFORE UPDATE ON coach_assignment
      FOR EACH ROW EXECUTE FUNCTION coach_rotate();
  END IF;
END $$;

CREATE TABLE IF NOT EXISTS coach_result (
  session_id uuid REFERENCES coach_assignment ON DELETE CASCADE,
  tenant uuid,
  epoch uuid,
  revision text,
  release text,
  ticket uuid NOT NULL,
  lease timestamptz NOT NULL,
  turn_id uuid REFERENCES training_session_messages(id) ON DELETE CASCADE,
  skill text CHECK(skill IN ('reflect','clarify')),
  CHECK((turn_id IS NULL) = (skill IS NULL)),
  PRIMARY KEY(session_id,tenant,epoch,revision,release)
);

-- coach_current (migration 026): gates on the legacy synthetic flag.
DO $$ BEGIN
  IF to_regclass('coach_assignment') IS NOT NULL
     AND to_regclass('sessions') IS NOT NULL
     AND to_regclass('training_session_messages') IS NOT NULL
  THEN
    EXECUTE $view$
      CREATE OR REPLACE VIEW coach_current AS
       SELECT a.*, m.turns,
              sha256(convert_to(m.turns::text,'UTF8'))::text AS revision
         FROM coach_assignment a
         JOIN sessions s ON s.id=a.session_id AND s.therapist_id=a.trainee
         CROSS JOIN LATERAL (
           SELECT jsonb_agg(jsonb_build_object('id',id,'text',content) ORDER BY created_at,id) turns
             FROM (SELECT id,content,created_at FROM training_session_messages
               WHERE session_id=s.id AND therapist_id=a.trainee
               ORDER BY created_at,id LIMIT 32) bounded
         ) m
        WHERE NOT a.revoked AND a.expires>clock_timestamp() AND s.session_type='training'
          AND s.context->>'synthetic'='true'
          AND jsonb_array_length(m.turns) BETWEEN 1 AND 31
    $view$;
  END IF;
END $$;

-- ---------------------------------------------------------------------------
-- Migration 027: practice context flag (staging)
-- Renames sessions.context.synthetic to practice on existing rows and
-- rewrites coach_current to accept either flag (legacy synthetic rows keep
-- working during the transition).
-- ---------------------------------------------------------------------------
DO $guard$
BEGIN
  IF to_regclass('sessions') IS NULL THEN
    RETURN;
  END IF;

  UPDATE sessions
     SET context = (context - 'synthetic')
                   || jsonb_build_object('practice', context -> 'synthetic')
   WHERE context ? 'synthetic';

  IF to_regclass('coach_assignment') IS NOT NULL
     AND to_regclass('training_session_messages') IS NOT NULL
  THEN
    EXECUTE $view$
      CREATE OR REPLACE VIEW coach_current AS
       SELECT a.*, m.turns,
              sha256(convert_to(m.turns::text,'UTF8'))::text AS revision
         FROM coach_assignment a
         JOIN sessions s ON s.id=a.session_id AND s.therapist_id=a.trainee
         CROSS JOIN LATERAL (
           SELECT jsonb_agg(jsonb_build_object('id',id,'text',content) ORDER BY created_at,id) turns
             FROM (SELECT id,content,created_at FROM training_session_messages
               WHERE session_id=s.id AND therapist_id=a.trainee
               ORDER BY created_at,id LIMIT 32) bounded
         ) m
        WHERE NOT a.revoked AND a.expires>clock_timestamp() AND s.session_type='training'
          AND (s.context->>'practice'='true' OR s.context->>'synthetic'='true')
          AND jsonb_array_length(m.turns) BETWEEN 1 AND 31
    $view$;
  END IF;
END
$guard$;

-- ---------------------------------------------------------------------------
-- Migration 028: coach feedback sentence (staging)
-- The v34 coach output is {turn, skill, feedback}: a short coaching sentence
-- stored alongside the skill and cited turn.
-- ---------------------------------------------------------------------------
DO $guard$
BEGIN
  IF to_regclass('coach_result') IS NULL THEN
    RETURN;
  END IF;

  ALTER TABLE coach_result ADD COLUMN IF NOT EXISTS feedback text;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'coach_result_feedback_length'
      AND conrelid = 'coach_result'::regclass
  ) THEN
    ALTER TABLE coach_result
      ADD CONSTRAINT coach_result_feedback_length
      CHECK (feedback IS NULL OR length(feedback) BETWEEN 1 AND 400);
  END IF;
END
$guard$;

-- ---------------------------------------------------------------------------
-- Migration 029: workspace scoping, severity, and append-only audit_logs
-- Guarded by the 010/011 base tables it alters and backfills from.
-- ---------------------------------------------------------------------------
DO $guard$
BEGIN
  IF to_regclass('audit_logs') IS NOT NULL
     AND to_regclass('workspaces') IS NOT NULL
     AND to_regclass('users') IS NOT NULL
     AND EXISTS (
       SELECT 1
         FROM pg_attribute
        WHERE attrelid = 'users'::regclass
          AND attname = 'workspace_id'
          AND NOT attisdropped
     )
  THEN
    ALTER TABLE audit_logs
      ADD COLUMN IF NOT EXISTS workspace_id UUID REFERENCES workspaces(id);

    IF NOT EXISTS (
      SELECT 1
        FROM pg_constraint
       WHERE conrelid = 'audit_logs'::regclass
         AND conname = 'audit_logs_workspace_id_fkey'
    ) THEN
      ALTER TABLE audit_logs
        ADD CONSTRAINT audit_logs_workspace_id_fkey
        FOREIGN KEY (workspace_id) REFERENCES workspaces(id);
    END IF;

    ALTER TABLE audit_logs
      ADD COLUMN IF NOT EXISTS severity VARCHAR(16) NOT NULL DEFAULT 'LOW';

    IF NOT EXISTS (
      SELECT 1
        FROM pg_constraint
       WHERE conrelid = 'audit_logs'::regclass
         AND conname = 'audit_logs_severity_check'
    ) THEN
      ALTER TABLE audit_logs
        ADD CONSTRAINT audit_logs_severity_check
        CHECK (severity IN ('LOW', 'MEDIUM', 'HIGH'));
    END IF;

    UPDATE audit_logs AS a
       SET workspace_id = u.workspace_id
      FROM users AS u
     WHERE a.workspace_id IS NULL
       AND a.user_id IS NOT NULL
       AND a.user_id ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
       AND u.id = a.user_id::uuid;

    CREATE INDEX IF NOT EXISTS idx_audit_logs_workspace_created_at
      ON audit_logs (workspace_id, created_at DESC);
    CREATE INDEX IF NOT EXISTS idx_audit_logs_action
      ON audit_logs (action);
    CREATE INDEX IF NOT EXISTS idx_audit_logs_user_id
      ON audit_logs (user_id);
    CREATE INDEX IF NOT EXISTS idx_audit_logs_resource
      ON audit_logs (resource_type, resource_id);

    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pixelated_ehr_app') THEN
      REVOKE UPDATE, DELETE ON audit_logs FROM pixelated_ehr_app;
    END IF;
  END IF;
END
$guard$;

-- ---------------------------------------------------------------------------
-- Migration 030: patient-rights data export requests
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS data_exports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  requested_by UUID NOT NULL,
  subject_user_id UUID NOT NULL,
  workspace_id UUID NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'pending'
    CONSTRAINT data_exports_status_check
    CHECK (status IN ('pending', 'processing', 'completed', 'failed', 'cancelled', 'expired')),
  format VARCHAR(10) NOT NULL DEFAULT 'json'
    CONSTRAINT data_exports_format_check
    CHECK (format IN ('json', 'csv')),
  data_types TEXT[],
  reason TEXT,
  priority VARCHAR(20),
  content TEXT,
  content_type TEXT,
  file_name TEXT,
  file_sha256 CHAR(64),
  file_size_bytes BIGINT,
  error_code TEXT,
  download_token_hash CHAR(64),
  download_token_expires_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  completed_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_data_exports_requested_by
  ON data_exports (requested_by);
CREATE INDEX IF NOT EXISTS idx_data_exports_subject_user_id
  ON data_exports (subject_user_id);
CREATE INDEX IF NOT EXISTS idx_data_exports_workspace_created_at
  ON data_exports (workspace_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_data_exports_download_token_expires_at
  ON data_exports (download_token_expires_at);

DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pixelated_ehr_app') THEN
    GRANT SELECT, INSERT, UPDATE, DELETE ON data_exports TO pixelated_ehr_app;
  END IF;
END $$;

-- ---------------------------------------------------------------------------
-- Migration 031: training journey session scoping and attempt chains
-- Guarded so the minimal coach rehearsal schema keeps its 4-column sessions
-- table (positional inserts in the route SQL test depend on that shape).
-- ---------------------------------------------------------------------------
DO $guard$
DECLARE
  existing record;
BEGIN
  IF to_regclass('workspaces') IS NULL
     OR to_regclass('users') IS NULL
     OR NOT EXISTS (
       SELECT 1
         FROM pg_attribute
        WHERE attrelid = 'users'::regclass
          AND attname = 'workspace_id'
          AND NOT attisdropped
     )
  THEN
    RETURN;
  END IF;

  ALTER TABLE sessions
    ADD COLUMN IF NOT EXISTS workspace_id UUID REFERENCES workspaces(id),
    ADD COLUMN IF NOT EXISTS scenario_id TEXT,
    ADD COLUMN IF NOT EXISTS scenario_version TEXT,
    ADD COLUMN IF NOT EXISTS attempt_number INTEGER NOT NULL DEFAULT 1,
    ADD COLUMN IF NOT EXISTS parent_session_id UUID REFERENCES sessions(id);

  IF NOT EXISTS (
    SELECT 1
      FROM pg_constraint
     WHERE conrelid = 'sessions'::regclass
       AND conname = 'sessions_workspace_id_fkey'
  ) THEN
    ALTER TABLE sessions
      ADD CONSTRAINT sessions_workspace_id_fkey
      FOREIGN KEY (workspace_id) REFERENCES workspaces(id);
  END IF;

  IF NOT EXISTS (
    SELECT 1
      FROM pg_constraint
     WHERE conrelid = 'sessions'::regclass
       AND conname = 'sessions_parent_session_id_fkey'
  ) THEN
    ALTER TABLE sessions
      ADD CONSTRAINT sessions_parent_session_id_fkey
      FOREIGN KEY (parent_session_id) REFERENCES sessions(id);
  END IF;

  UPDATE sessions
     SET attempt_number = 1
   WHERE attempt_number IS NULL;

  ALTER TABLE sessions
    ALTER COLUMN attempt_number SET DEFAULT 1;
  ALTER TABLE sessions
    ALTER COLUMN attempt_number SET NOT NULL;

  IF NOT EXISTS (
    SELECT 1
      FROM pg_constraint
     WHERE conrelid = 'sessions'::regclass
       AND conname = 'sessions_attempt_number_check'
  ) THEN
    ALTER TABLE sessions
      ADD CONSTRAINT sessions_attempt_number_check
      CHECK (attempt_number >= 1);
  END IF;

  UPDATE sessions AS s
     SET workspace_id = u.workspace_id
    FROM users AS u
   WHERE s.workspace_id IS NULL
     AND u.id = s.therapist_id;

  IF EXISTS (SELECT 1 FROM sessions WHERE workspace_id IS NULL) THEN
    RAISE EXCEPTION
      'sessions.workspace_id could not be backfilled from users.workspace_id';
  END IF;

  ALTER TABLE sessions
    ALTER COLUMN workspace_id SET NOT NULL;

  CREATE INDEX IF NOT EXISTS idx_sessions_workspace_id
    ON sessions (workspace_id);
  CREATE INDEX IF NOT EXISTS idx_sessions_therapist_id
    ON sessions (therapist_id);
  CREATE INDEX IF NOT EXISTS idx_sessions_scenario_id
    ON sessions (scenario_id);

  SELECT i.indrelid,
         i.indisunique,
         pg_get_expr(i.indpred, i.indrelid) AS predicate
    INTO existing
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    JOIN pg_index i ON i.indexrelid = c.oid
   WHERE n.nspname = current_schema()
     AND c.relname = 'idx_sessions_parent_session_id'
   LIMIT 1;

  IF FOUND AND (
    existing.indrelid <> 'sessions'::regclass
    OR NOT existing.indisunique
    OR existing.predicate IS DISTINCT FROM '(parent_session_id IS NOT NULL)'
  ) THEN
    DROP INDEX IF EXISTS idx_sessions_parent_session_id;
  END IF;

  CREATE UNIQUE INDEX IF NOT EXISTS idx_sessions_parent_session_id
    ON sessions (parent_session_id)
    WHERE parent_session_id IS NOT NULL;

  UPDATE sessions
     SET context = jsonb_set(
         context,
         ARRAY[flag.key],
         to_jsonb(lower(btrim(context->>flag.key)) = 'true'),
         false
       )
    FROM (VALUES ('practice'), ('synthetic')) AS flag(key)
   WHERE context IS NOT NULL
     AND jsonb_typeof(context) = 'object'
     AND context ? flag.key
     AND jsonb_typeof(context->flag.key) = 'string'
     AND lower(btrim(context->>flag.key)) IN ('true', 'false');

  CREATE OR REPLACE FUNCTION normalize_sessions_synthetic()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  AS $fn$
  DECLARE
    flag_key TEXT;
  BEGIN
    IF NEW.context IS NOT NULL
       AND jsonb_typeof(NEW.context) = 'object'
    THEN
      FOREACH flag_key IN ARRAY ARRAY['practice', 'synthetic'] LOOP
        IF NEW.context ? flag_key
           AND jsonb_typeof(NEW.context->flag_key) = 'string'
           AND lower(btrim(NEW.context->>flag_key)) IN ('true', 'false')
        THEN
          NEW.context := jsonb_set(
              NEW.context,
              ARRAY[flag_key],
              to_jsonb(lower(btrim(NEW.context->>flag_key)) = 'true'),
              false
          );
        END IF;
      END LOOP;
    END IF;
    RETURN NEW;
  END;
  $fn$;

  DROP TRIGGER IF EXISTS normalize_sessions_synthetic ON sessions;
  CREATE TRIGGER normalize_sessions_synthetic
    BEFORE INSERT OR UPDATE ON sessions
    FOR EACH ROW
    EXECUTE FUNCTION normalize_sessions_synthetic();

  CREATE OR REPLACE FUNCTION enforce_sessions_attempt_chain()
  RETURNS TRIGGER
  LANGUAGE plpgsql
  AS $fn$
  DECLARE
    parent_session sessions%ROWTYPE;
    root_session sessions%ROWTYPE;
  BEGIN
    IF TG_OP = 'UPDATE'
       AND EXISTS (SELECT 1 FROM sessions WHERE parent_session_id = NEW.id)
       AND (
         OLD.therapist_id IS DISTINCT FROM NEW.therapist_id
         OR OLD.workspace_id IS DISTINCT FROM NEW.workspace_id
         OR OLD.scenario_id IS DISTINCT FROM NEW.scenario_id
         OR OLD.scenario_version IS DISTINCT FROM NEW.scenario_version
         OR OLD.attempt_number IS DISTINCT FROM NEW.attempt_number
         OR OLD.parent_session_id IS DISTINCT FROM NEW.parent_session_id
       )
    THEN
      RAISE EXCEPTION
        'cannot change attempt chain fields for session % with child attempts',
        NEW.id
        USING ERRCODE = '23514';
    END IF;

    IF NEW.attempt_number IS NULL OR NEW.attempt_number < 1 THEN
      RAISE EXCEPTION 'attempt_number must be at least 1'
        USING ERRCODE = '23514';
    END IF;

    IF NEW.parent_session_id IS NULL THEN
      IF NEW.attempt_number <> 1 THEN
        RAISE EXCEPTION 'root session % must have attempt_number 1', NEW.id
          USING ERRCODE = '23514';
      END IF;
      RETURN NEW;
    END IF;

    IF NEW.parent_session_id = NEW.id THEN
      RAISE EXCEPTION 'session % cannot be its own parent', NEW.id
        USING ERRCODE = '23514';
    END IF;

    SELECT * INTO parent_session
      FROM sessions
     WHERE id = NEW.parent_session_id;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'parent session % does not exist', NEW.parent_session_id
        USING ERRCODE = '23503';
    END IF;

    IF NEW.attempt_number <> parent_session.attempt_number + 1 THEN
      RAISE EXCEPTION
        'attempt_number % must equal parent attempt_number % + 1',
        NEW.attempt_number, parent_session.attempt_number
        USING ERRCODE = '23514';
    END IF;

    IF EXISTS (
      WITH RECURSIVE ancestors AS (
        SELECT s.id, s.parent_session_id, 0 AS depth
          FROM sessions s
         WHERE s.id = NEW.parent_session_id
        UNION ALL
        SELECT s.id, s.parent_session_id, a.depth + 1
          FROM sessions s
          JOIN ancestors a ON s.id = a.parent_session_id
         WHERE a.depth < 1000
      )
      SELECT 1 FROM ancestors WHERE id = NEW.id
    ) THEN
      RAISE EXCEPTION 'attempt chain for session % contains a cycle', NEW.id
        USING ERRCODE = '23514';
    END IF;

    WITH RECURSIVE ancestors AS (
      SELECT p.id, p.parent_session_id, 0 AS depth
        FROM sessions p
       WHERE p.id = NEW.parent_session_id
      UNION ALL
      SELECT p.id, p.parent_session_id, a.depth + 1
        FROM sessions p
        JOIN ancestors a ON p.id = a.parent_session_id
       WHERE a.depth < 1000
    )
    SELECT s.* INTO root_session
      FROM sessions s
      JOIN ancestors a ON a.id = s.id
     ORDER BY a.depth DESC
     LIMIT 1;

    IF NOT FOUND THEN
      RAISE EXCEPTION 'root session for % could not be resolved', NEW.id
        USING ERRCODE = '23514';
    END IF;

    IF root_session.therapist_id IS DISTINCT FROM NEW.therapist_id THEN
      RAISE EXCEPTION 'attempt % must keep root trainee %', NEW.id,
        root_session.therapist_id
        USING ERRCODE = '23514';
    END IF;

    IF root_session.workspace_id IS DISTINCT FROM NEW.workspace_id THEN
      RAISE EXCEPTION 'attempt % must keep root workspace %', NEW.id,
        root_session.workspace_id
        USING ERRCODE = '23514';
    END IF;

    IF root_session.scenario_id IS DISTINCT FROM NEW.scenario_id THEN
      RAISE EXCEPTION 'attempt % must keep root scenario %', NEW.id,
        root_session.scenario_id
        USING ERRCODE = '23514';
    END IF;

    IF root_session.scenario_version IS DISTINCT FROM NEW.scenario_version THEN
      RAISE EXCEPTION 'attempt % must keep root scenario version %', NEW.id,
        root_session.scenario_version
        USING ERRCODE = '23514';
    END IF;

    RETURN NEW;
  END;
  $fn$;

  DROP TRIGGER IF EXISTS enforce_sessions_attempt_chain ON sessions;
  CREATE TRIGGER enforce_sessions_attempt_chain
    BEFORE INSERT OR UPDATE ON sessions
    FOR EACH ROW
    EXECUTE FUNCTION enforce_sessions_attempt_chain();
END
$guard$;

-- ---------------------------------------------------------------------------
-- Migration 032: training message authors and model-backed client turn metadata
-- Replaces coach_current so the view serves trainee turns only.
-- ---------------------------------------------------------------------------
ALTER TABLE training_session_messages
  ADD COLUMN IF NOT EXISTS author_role VARCHAR NOT NULL DEFAULT 'trainee'
    CONSTRAINT training_session_messages_author_role_check
    CHECK (author_role IN ('trainee', 'client')),
  ADD COLUMN IF NOT EXISTS scenario_turn_index INTEGER,
  ADD COLUMN IF NOT EXISTS reply_rule_id TEXT;

UPDATE training_session_messages
   SET author_role = 'trainee'
 WHERE author_role IS NULL;

ALTER TABLE training_session_messages
  ALTER COLUMN author_role SET DEFAULT 'trainee';
ALTER TABLE training_session_messages
  ALTER COLUMN author_role SET NOT NULL;

DO $$ BEGIN
  IF NOT EXISTS (
    SELECT 1
      FROM pg_constraint
     WHERE conrelid = 'training_session_messages'::regclass
       AND conname = 'training_session_messages_author_role_check'
  ) THEN
    ALTER TABLE training_session_messages
      ADD CONSTRAINT training_session_messages_author_role_check
      CHECK (author_role IN ('trainee', 'client'));
  END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_training_session_messages_session_author_created
  ON training_session_messages (session_id, author_role, created_at, id);

CREATE INDEX IF NOT EXISTS idx_training_session_messages_session_turn
  ON training_session_messages (session_id, scenario_turn_index)
  WHERE scenario_turn_index IS NOT NULL;

-- coach_current (migration 032): only trainee turns are served to the coach
-- route; client rows stay out of the bounded turn snapshot and revision hash.
DO $$ BEGIN
  IF to_regclass('coach_assignment') IS NOT NULL THEN
    EXECUTE $view$
      CREATE OR REPLACE VIEW coach_current AS
       SELECT a.*, m.turns,
              sha256(convert_to(m.turns::text,'UTF8'))::text AS revision
         FROM coach_assignment a
         JOIN sessions s ON s.id=a.session_id AND s.therapist_id=a.trainee
         CROSS JOIN LATERAL (
           SELECT jsonb_agg(jsonb_build_object('id',id,'text',content) ORDER BY created_at,id) turns
             FROM (SELECT id,content,created_at FROM training_session_messages
               WHERE session_id=s.id AND therapist_id=a.trainee AND author_role='trainee'
               ORDER BY created_at,id LIMIT 32) bounded
         ) m
        WHERE NOT a.revoked AND a.expires>clock_timestamp() AND s.session_type='training'
          AND (s.context->>'practice'='true' OR s.context->>'synthetic'='true')
          AND jsonb_array_length(m.turns) BETWEEN 1 AND 31
    $view$;
  END IF;
END $$;

-- ---------------------------------------------------------------------------
-- Migration 033: persisted system and faculty feedback
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS training_session_feedback (
  id UUID PRIMARY KEY,
  session_id UUID NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
  author_role TEXT NOT NULL
    CONSTRAINT training_session_feedback_author_role_check
    CHECK (author_role IN ('system', 'faculty')),
  author_user_id UUID,
  transcript_revision_hash CHAR(64) NOT NULL,
  rubric_version TEXT NOT NULL,
  dimensions JSONB NOT NULL,
  cited_turn_ids UUID[] NOT NULL,
  comments TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_training_session_feedback_system_revision
  ON training_session_feedback (session_id, transcript_revision_hash)
  WHERE author_role = 'system';

CREATE INDEX IF NOT EXISTS idx_training_session_feedback_session_created
  ON training_session_feedback (session_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_training_session_feedback_author
  ON training_session_feedback (author_user_id);

DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pixelated_ehr_app') THEN
    GRANT SELECT, INSERT ON training_session_feedback TO pixelated_ehr_app;
  END IF;
END $$;

-- ---------------------------------------------------------------------------
-- Migration 034: persisted journey events and practice cohort metrics
-- Guarded by sessions.workspace_id, which migration 031 adds.
-- ---------------------------------------------------------------------------
DO $guard$
BEGIN
  IF to_regclass('sessions') IS NULL
     OR NOT EXISTS (
       SELECT 1
         FROM pg_attribute
        WHERE attrelid = 'sessions'::regclass
          AND attname = 'workspace_id'
          AND NOT attisdropped
     )
     OR to_regclass('training_session_feedback') IS NULL
  THEN
    RETURN;
  END IF;

  CREATE UNIQUE INDEX IF NOT EXISTS idx_training_journey_sessions_id_workspace
    ON sessions (id, workspace_id);

  CREATE TABLE IF NOT EXISTS training_journey_events (
    id UUID PRIMARY KEY,
    session_id UUID NOT NULL,
    workspace_id UUID NOT NULL,
    event_type TEXT NOT NULL,
    actor_user_id UUID NOT NULL,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT training_journey_events_session_workspace_fkey
      FOREIGN KEY (session_id, workspace_id)
      REFERENCES sessions (id, workspace_id) ON DELETE CASCADE,
    CONSTRAINT training_journey_events_metadata_check CHECK (
      jsonb_typeof(metadata) = 'object'
      AND metadata - ARRAY[
        'sessionId', 'parentSessionId', 'rootSessionId',
        'scenarioId', 'scenarioVersion', 'attemptNumber',
        'messageId', 'replyToMessageId', 'authorRole',
        'scenarioTurnIndex', 'replyRuleId', 'feedbackId', 'rubricVersion'
      ] = '{}'::jsonb
      AND NOT jsonb_path_exists(
        metadata,
        'strict $.* ? (@.type() == "object" || @.type() == "array" ||
          (@.type() == "string" && !(@ like_regex "^[A-Za-z0-9_.+-]{1,120}$")))'
      )
    )
  );

  CREATE INDEX IF NOT EXISTS idx_training_journey_events_workspace_created
    ON training_journey_events (workspace_id, created_at);
  CREATE INDEX IF NOT EXISTS idx_training_journey_events_workspace_type_created
    ON training_journey_events (workspace_id, event_type, created_at);
  CREATE INDEX IF NOT EXISTS idx_training_journey_events_session_created
    ON training_journey_events (session_id, created_at);

  CREATE OR REPLACE VIEW training_cohort_session_facts AS
  SELECT
    s.workspace_id,
    s.id AS session_id,
    (TO_TIMESTAMP(EXTRACT(EPOCH FROM s.created_at)) AT TIME ZONE 'UTC')::date AS cohort_day,
    s.attempt_number,
    s.parent_session_id IS NOT NULL AS is_retry,
    s.state IS NOT DISTINCT FROM 'completed' AS is_completed,
    m.message_count,
    m.trainee_message_count,
    m.client_message_count,
    f.feedback_count,
    f.system_feedback_count,
    f.faculty_feedback_count
  FROM sessions AS s
  CROSS JOIN LATERAL (
    SELECT
      COUNT(*) AS message_count,
      COUNT(*) FILTER (WHERE author_role = 'trainee') AS trainee_message_count,
      COUNT(*) FILTER (WHERE author_role = 'client') AS client_message_count
    FROM training_session_messages
    WHERE session_id = s.id
  ) AS m
  CROSS JOIN LATERAL (
    SELECT
      COUNT(*) AS feedback_count,
      COUNT(*) FILTER (WHERE author_role = 'system') AS system_feedback_count,
      COUNT(*) FILTER (WHERE author_role = 'faculty') AS faculty_feedback_count
    FROM training_session_feedback
    WHERE session_id = s.id
  ) AS f
  WHERE s.session_type = 'training'
    AND (s.context->>'practice' = 'true' OR s.context->>'synthetic' = 'true');

  CREATE OR REPLACE VIEW training_cohort_daily AS
  SELECT
    workspace_id,
    cohort_day,
    COUNT(*) AS session_count,
    COUNT(*) FILTER (WHERE is_retry) AS retry_count,
    COUNT(*) FILTER (WHERE is_completed) AS completed_session_count,
    SUM(message_count)::bigint AS message_count,
    SUM(trainee_message_count)::bigint AS trainee_message_count,
    SUM(client_message_count)::bigint AS client_message_count,
    SUM(feedback_count)::bigint AS feedback_count,
    SUM(system_feedback_count)::bigint AS system_feedback_count,
    SUM(faculty_feedback_count)::bigint AS faculty_feedback_count
  FROM training_cohort_session_facts
  GROUP BY workspace_id, cohort_day;

  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pixelated_ehr_app') THEN
    REVOKE UPDATE, DELETE ON training_journey_events FROM pixelated_ehr_app;
    REVOKE INSERT, UPDATE, DELETE
      ON training_cohort_session_facts, training_cohort_daily FROM pixelated_ehr_app;
    GRANT SELECT, INSERT ON training_journey_events TO pixelated_ehr_app;
    GRANT SELECT ON training_cohort_session_facts, training_cohort_daily TO pixelated_ehr_app;
  END IF;
END
$guard$;

-- ---------------------------------------------------------------------------
-- Migration 035: legacy session progress tables and sessions progress columns
-- Guarded by sessions.workspace_id and sessions.started_at so the minimal
-- coach rehearsal schema keeps its 4-column sessions shape.
-- ---------------------------------------------------------------------------
DO $guard$
DECLARE
  seq text;
BEGIN
  IF to_regclass('sessions') IS NULL
     OR to_regclass('users') IS NULL
     OR NOT EXISTS (
       SELECT 1 FROM pg_attribute
        WHERE attrelid = 'sessions'::regclass
          AND attname = 'workspace_id'
          AND NOT attisdropped
     )
     OR NOT EXISTS (
       SELECT 1 FROM pg_attribute
        WHERE attrelid = 'sessions'::regclass
          AND attname = 'started_at'
          AND NOT attisdropped
     )
  THEN
    RETURN;
  END IF;

  ALTER TABLE sessions
    ADD COLUMN IF NOT EXISTS progress_metrics JSONB,
    ADD COLUMN IF NOT EXISTS progress_snapshots JSONB,
    ADD COLUMN IF NOT EXISTS skill_scores JSONB;

  CREATE INDEX IF NOT EXISTS idx_sessions_therapist_progress
    ON sessions (therapist_id, started_at)
    WHERE progress_metrics IS NOT NULL;

  IF to_regclass('evaluations') IS NULL THEN
    CREATE TABLE IF NOT EXISTS evaluations (
      id SERIAL PRIMARY KEY,
      session_id UUID REFERENCES sessions(id) ON DELETE CASCADE,
      therapist_id UUID REFERENCES users(id) ON DELETE CASCADE,
      feedback TEXT NOT NULL,
      rating INTEGER CHECK (rating >= 1 AND rating <= 5),
      feedback_type VARCHAR(50) DEFAULT 'general',
      is_anonymous BOOLEAN DEFAULT false,
      created_at TIMESTAMP DEFAULT NOW()
    );
    COMMENT ON TABLE evaluations IS 'pixelated:migration-035:legacy_session_progress';
  END IF;

  CREATE TABLE IF NOT EXISTS session_analytics (
    id SERIAL PRIMARY KEY,
    session_id UUID REFERENCES sessions(id) ON DELETE CASCADE,
    metric_name VARCHAR(100) NOT NULL,
    metric_value NUMERIC,
    metric_category VARCHAR(50),
    recorded_at TIMESTAMP DEFAULT NOW(),
    metadata JSONB
  );
  CREATE INDEX IF NOT EXISTS idx_session_analytics_session
    ON session_analytics (session_id, recorded_at);
  CREATE INDEX IF NOT EXISTS idx_session_analytics_metric
    ON session_analytics (metric_name, recorded_at);

  CREATE TABLE IF NOT EXISTS skill_development (
    id SERIAL PRIMARY KEY,
    therapist_id UUID NOT NULL,
    skill_name TEXT NOT NULL,
    skill_category VARCHAR(50),
    current_score NUMERIC,
    target_score NUMERIC,
    practice_sessions INTEGER DEFAULT 0,
    last_practiced TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
  );

  IF EXISTS (
    SELECT 1
      FROM information_schema.columns
     WHERE table_schema = current_schema()
       AND table_name = 'skill_development'
       AND column_name = 'skill_name'
       AND data_type != 'text'
  ) THEN
    ALTER TABLE skill_development
      ALTER COLUMN skill_name TYPE TEXT;
  END IF;

  WITH duplicates AS (
    SELECT
      ctid,
      ROW_NUMBER() OVER (
        PARTITION BY therapist_id, skill_name
        ORDER BY updated_at DESC, created_at DESC, ctid
      ) AS rn
    FROM skill_development
  )
  DELETE FROM skill_development
  WHERE ctid IN (SELECT ctid FROM duplicates WHERE rn > 1);

  IF NOT EXISTS (
    SELECT 1
      FROM information_schema.table_constraints
     WHERE table_schema = current_schema()
       AND table_name = 'skill_development'
       AND constraint_type = 'UNIQUE'
       AND constraint_name = 'ux_skill_development_therapist_skill'
  ) THEN
    ALTER TABLE skill_development
      ADD CONSTRAINT ux_skill_development_therapist_skill
      UNIQUE (therapist_id, skill_name);
  END IF;

  CREATE TABLE IF NOT EXISTS session_milestones (
    id SERIAL PRIMARY KEY,
    session_id UUID REFERENCES sessions(id) ON DELETE CASCADE,
    milestone_name VARCHAR(100) NOT NULL,
    milestone_value NUMERIC,
    achieved_at TIMESTAMP DEFAULT NOW(),
    metadata JSONB
  );
  CREATE INDEX IF NOT EXISTS idx_session_milestones_session
    ON session_milestones (session_id, achieved_at);

  CREATE TABLE IF NOT EXISTS session_comparisons (
    id SERIAL PRIMARY KEY,
    therapist_id UUID NOT NULL,
    current_session_id UUID REFERENCES sessions(id),
    previous_session_id UUID REFERENCES sessions(id),
    improvement_score NUMERIC,
    comparison_metrics JSONB,
    analyzed_at TIMESTAMP DEFAULT NOW()
  );
  CREATE INDEX IF NOT EXISTS idx_session_comparisons_therapist
    ON session_comparisons (therapist_id, analyzed_at);

  COMMENT ON TABLE session_analytics IS 'Detailed analytics data for therapist training sessions';
  COMMENT ON TABLE skill_development IS 'Skill development tracking for therapists';
  COMMENT ON TABLE session_milestones IS 'Milestone tracking for individual sessions';
  COMMENT ON TABLE session_comparisons IS 'Comparative analysis between sessions';

  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pixelated_ehr_app') THEN
    GRANT SELECT, INSERT, UPDATE, DELETE
      ON evaluations,
         session_analytics,
         skill_development,
         session_milestones,
         session_comparisons
      TO pixelated_ehr_app;

    FOREACH seq IN ARRAY ARRAY[
      'evaluations_id_seq',
      'session_analytics_id_seq',
      'skill_development_id_seq',
      'session_milestones_id_seq',
      'session_comparisons_id_seq'
    ] LOOP
      IF to_regclass(seq) IS NOT NULL THEN
        EXECUTE format(
          'GRANT USAGE, SELECT ON SEQUENCE %I TO pixelated_ehr_app',
          seq
        );
      END IF;
    END LOOP;
  END IF;
END
$guard$;

-- ---------------------------------------------------------------------------
-- Migration 036: clinical validity runs and run items
-- Guarded by workspaces/users/sessions.workspace_id.
-- ---------------------------------------------------------------------------
DO $guard$
BEGIN
  IF to_regclass('workspaces') IS NULL
     OR to_regclass('users') IS NULL
     OR to_regclass('sessions') IS NULL
     OR NOT EXISTS (
       SELECT 1 FROM pg_attribute
        WHERE attrelid = 'sessions'::regclass
          AND attname = 'workspace_id'
          AND NOT attisdropped
     )
  THEN
    RETURN;
  END IF;

  CREATE TABLE IF NOT EXISTS clinical_validity_runs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    workspace_id UUID NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
    requested_by UUID REFERENCES users(id) ON DELETE SET NULL,
    scope VARCHAR(32) NOT NULL DEFAULT 'workspace'
      CHECK (scope IN ('workspace')),
    status VARCHAR(16) NOT NULL DEFAULT 'queued'
      CHECK (status IN ('queued', 'running', 'succeeded', 'failed')),
    session_count INTEGER NOT NULL DEFAULT 0 CHECK (session_count >= 0),
    scored_count INTEGER NOT NULL DEFAULT 0 CHECK (scored_count >= 0),
    failed_count INTEGER NOT NULL DEFAULT 0 CHECK (failed_count >= 0),
    aggregate JSONB,
    error_code TEXT,
    error_message TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  );
  CREATE INDEX IF NOT EXISTS idx_clinical_validity_runs_workspace_created
    ON clinical_validity_runs (workspace_id, created_at DESC);
  CREATE INDEX IF NOT EXISTS idx_clinical_validity_runs_status
    ON clinical_validity_runs (status, created_at);
  CREATE UNIQUE INDEX IF NOT EXISTS ux_clinical_validity_runs_active_workspace
    ON clinical_validity_runs (workspace_id)
    WHERE status IN ('queued', 'running');

  CREATE TABLE IF NOT EXISTS clinical_validity_run_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    run_id UUID NOT NULL
      REFERENCES clinical_validity_runs(id) ON DELETE CASCADE,
    workspace_id UUID NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
    session_id UUID NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
    transcript_sha256 CHAR(64) NOT NULL
      CHECK (transcript_sha256 ~ '^[0-9a-f]{64}$'),
    message_count INTEGER NOT NULL DEFAULT 0 CHECK (message_count >= 0),
    status VARCHAR(16) NOT NULL DEFAULT 'scored'
      CHECK (status IN ('scored', 'failed')),
    validity_score DOUBLE PRECISION
      CHECK (
        validity_score IS NULL
        OR (validity_score >= 0 AND validity_score <= 1)
      ),
    classification VARCHAR(32)
      CHECK (
        classification IS NULL
        OR classification IN ('excluded', 'annotation_needed', 'accepted')
      ),
    category VARCHAR(32),
    flags JSONB NOT NULL DEFAULT '[]'::jsonb,
    detail JSONB,
    error_code TEXT,
    error_message TEXT,
    scored_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (run_id, session_id)
  );
  CREATE INDEX IF NOT EXISTS idx_clinical_validity_run_items_run
    ON clinical_validity_run_items (run_id, created_at);
  CREATE INDEX IF NOT EXISTS idx_clinical_validity_run_items_session
    ON clinical_validity_run_items (session_id);
  CREATE INDEX IF NOT EXISTS idx_clinical_validity_run_items_workspace
    ON clinical_validity_run_items (workspace_id, created_at DESC);

  COMMENT ON TABLE clinical_validity_runs IS
    'Workspace-scoped clinical validity scoring runs processed by scripts/clinical-validity/run-scorer.mjs';
  COMMENT ON TABLE clinical_validity_run_items IS
    'Per-session clinical validity scorer output for a run, including the transcript hash that was scored';

  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pixelated_ehr_app') THEN
    GRANT SELECT, INSERT, UPDATE, DELETE
      ON clinical_validity_runs, clinical_validity_run_items
      TO pixelated_ehr_app;
  END IF;
END
$guard$;

-- ---------------------------------------------------------------------------
-- Migration 037: encrypted backup runs
-- ---------------------------------------------------------------------------
DO $guard$
BEGIN
  IF to_regclass('workspaces') IS NULL OR to_regclass('users') IS NULL THEN
    RETURN;
  END IF;

  CREATE TABLE IF NOT EXISTS backup_runs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    workspace_id UUID NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
    requested_by UUID REFERENCES users(id) ON DELETE SET NULL,
    kind VARCHAR(32) NOT NULL DEFAULT 'database'
      CHECK (kind IN ('database')),
    status VARCHAR(16) NOT NULL DEFAULT 'queued'
      CHECK (status IN ('queued', 'running', 'succeeded', 'failed', 'verified')),
    storage_provider VARCHAR(16)
      CHECK (
        storage_provider IS NULL
        OR storage_provider IN ('local', 's3', 'gcs', 'azure')
      ),
    storage_key TEXT,
    encryption_key_id TEXT,
    encryption_algorithm VARCHAR(32) NOT NULL DEFAULT 'aes-256-gcm',
    encryption_iv TEXT,
    size_bytes BIGINT CHECK (size_bytes IS NULL OR size_bytes >= 0),
    plaintext_size_bytes BIGINT
      CHECK (plaintext_size_bytes IS NULL OR plaintext_size_bytes >= 0),
    sha256 CHAR(64) CHECK (sha256 IS NULL OR sha256 ~ '^[0-9a-f]{64}$'),
    verification VARCHAR(16) NOT NULL DEFAULT 'pending'
      CHECK (verification IN ('pending', 'passed', 'failed')),
    verification_detail JSONB,
    verified_at TIMESTAMPTZ,
    error_code TEXT,
    error_message TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  );
  CREATE INDEX IF NOT EXISTS idx_backup_runs_workspace_created
    ON backup_runs (workspace_id, created_at DESC);
  CREATE INDEX IF NOT EXISTS idx_backup_runs_status_created
    ON backup_runs (status, created_at);
  CREATE INDEX IF NOT EXISTS idx_backup_runs_created
    ON backup_runs (created_at DESC);

  COMMENT ON TABLE backup_runs IS
    'Encrypted database backup runs produced by scripts/backup/db-backup.mjs and verified by scripts/backup/verify-backup.mjs';

  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pixelated_ehr_app') THEN
    GRANT SELECT, INSERT, UPDATE, DELETE ON backup_runs TO pixelated_ehr_app;
  END IF;
END
$guard$;

-- ---------------------------------------------------------------------------
-- Migration 038: recovery test runs
-- ---------------------------------------------------------------------------
DO $guard$
BEGIN
  IF to_regclass('workspaces') IS NULL
     OR to_regclass('users') IS NULL
     OR to_regclass('backup_runs') IS NULL
  THEN
    RETURN;
  END IF;

  CREATE TABLE IF NOT EXISTS recovery_test_runs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    workspace_id UUID NOT NULL REFERENCES workspaces(id) ON DELETE CASCADE,
    requested_by UUID REFERENCES users(id) ON DELETE SET NULL,
    kind VARCHAR(32) NOT NULL DEFAULT 'database'
      CHECK (kind IN ('database', 'auth0_config')),
    backup_run_id UUID REFERENCES backup_runs(id) ON DELETE SET NULL,
    status VARCHAR(16) NOT NULL DEFAULT 'queued'
      CHECK (status IN ('queued', 'running', 'passed', 'failed')),
    checks JSONB,
    error_code TEXT,
    error_message TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  );
  CREATE INDEX IF NOT EXISTS idx_recovery_test_runs_workspace_created
    ON recovery_test_runs (workspace_id, created_at DESC);
  CREATE INDEX IF NOT EXISTS idx_recovery_test_runs_status_created
    ON recovery_test_runs (status, created_at);
  CREATE INDEX IF NOT EXISTS idx_recovery_test_runs_backup_run
    ON recovery_test_runs (backup_run_id);

  COMMENT ON TABLE recovery_test_runs IS
    'Backup recovery test runs executed by scripts/backup/recovery-test.mjs against a scratch restore database or Auth0 recovery configuration';

  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pixelated_ehr_app') THEN
    GRANT SELECT, INSERT, UPDATE, DELETE ON recovery_test_runs TO pixelated_ehr_app;
  END IF;
END
$guard$;

-- ---------------------------------------------------------------------------
-- Migration 039: multimodal HTTP flow columns and workspace scope
-- Guarded by the 006 multimodal tables plus workspaces/users/sessions scope.
-- ---------------------------------------------------------------------------
DO $guard$
BEGIN
  IF to_regclass('audio_recordings') IS NULL
     OR to_regclass('transcriptions') IS NULL
     OR to_regclass('multimodal_fusion_results') IS NULL
     OR to_regclass('workspaces') IS NULL
     OR to_regclass('users') IS NULL
     OR to_regclass('sessions') IS NULL
     OR NOT EXISTS (
       SELECT 1 FROM pg_attribute
        WHERE attrelid = 'sessions'::regclass
          AND attname = 'workspace_id'
          AND NOT attisdropped
     )
     OR NOT EXISTS (
       SELECT 1 FROM pg_attribute
        WHERE attrelid = 'users'::regclass
          AND attname = 'workspace_id'
          AND NOT attisdropped
     )
  THEN
    RETURN;
  END IF;

  ALTER TABLE audio_recordings
    ADD COLUMN IF NOT EXISTS workspace_id UUID
      REFERENCES workspaces(id) ON DELETE CASCADE,
    ADD COLUMN IF NOT EXISTS uploaded_by UUID
      REFERENCES users(id) ON DELETE SET NULL,
    ADD COLUMN IF NOT EXISTS status VARCHAR(16) NOT NULL DEFAULT 'uploaded'
      CHECK (status IN ('uploaded', 'processing', 'completed', 'failed')),
    ADD COLUMN IF NOT EXISTS sha256 CHAR(64)
      CHECK (sha256 IS NULL OR sha256 ~ '^[0-9a-f]{64}$'),
    ADD COLUMN IF NOT EXISTS error_code TEXT;

  ALTER TABLE transcriptions
    ADD COLUMN IF NOT EXISTS status VARCHAR(16) NOT NULL DEFAULT 'completed'
      CHECK (status IN ('pending', 'processing', 'completed', 'failed')),
    ADD COLUMN IF NOT EXISTS error_code TEXT,
    ADD COLUMN IF NOT EXISTS error_message TEXT,
    ADD COLUMN IF NOT EXISTS request_id TEXT;

  ALTER TABLE multimodal_fusion_results
    ADD COLUMN IF NOT EXISTS workspace_id UUID
      REFERENCES workspaces(id) ON DELETE CASCADE;

  UPDATE audio_recordings ar
  SET workspace_id = s.workspace_id
  FROM sessions s
  WHERE ar.workspace_id IS NULL
    AND ar.session_id = s.id
    AND s.workspace_id IS NOT NULL;

  UPDATE audio_recordings ar
  SET workspace_id = u.workspace_id
  FROM users u
  WHERE ar.workspace_id IS NULL
    AND ar.user_id = u.id
    AND u.workspace_id IS NOT NULL;

  UPDATE multimodal_fusion_results mfr
  SET workspace_id = ar.workspace_id
  FROM audio_recordings ar
  WHERE mfr.workspace_id IS NULL
    AND mfr.audio_recording_id = ar.id
    AND ar.workspace_id IS NOT NULL;

  UPDATE multimodal_fusion_results mfr
  SET workspace_id = s.workspace_id
  FROM sessions s
  WHERE mfr.workspace_id IS NULL
    AND mfr.session_id = s.id
    AND s.workspace_id IS NOT NULL;

  CREATE INDEX IF NOT EXISTS idx_audio_recordings_workspace_created
    ON audio_recordings (workspace_id, created_at DESC);
  CREATE INDEX IF NOT EXISTS idx_audio_recordings_workspace_session
    ON audio_recordings (workspace_id, session_id);
  CREATE INDEX IF NOT EXISTS idx_audio_recordings_sha256
    ON audio_recordings (sha256);
  CREATE INDEX IF NOT EXISTS idx_transcriptions_recording_created
    ON transcriptions (audio_recording_id, created_at DESC);
  CREATE INDEX IF NOT EXISTS idx_transcriptions_status
    ON transcriptions (status, created_at);
  CREATE INDEX IF NOT EXISTS idx_fusion_workspace_created
    ON multimodal_fusion_results (workspace_id, created_at DESC);
  CREATE INDEX IF NOT EXISTS idx_fusion_recording_created
    ON multimodal_fusion_results (audio_recording_id, created_at DESC);

  COMMENT ON COLUMN audio_recordings.workspace_id IS
    'Workspace that owns the recording; every API read filters on this column';
  COMMENT ON COLUMN audio_recordings.status IS
    'Upload/processing state: uploaded, processing, completed, failed';
  COMMENT ON COLUMN audio_recordings.sha256 IS
    'SHA-256 of the uploaded audio bytes used to verify the stored object';
  COMMENT ON COLUMN transcriptions.status IS
    'Transcription state: pending, processing, completed, failed';
  COMMENT ON COLUMN multimodal_fusion_results.workspace_id IS
    'Workspace that owns the fusion result; mirrors audio_recordings.workspace_id';

  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pixelated_ehr_app') THEN
    GRANT SELECT, INSERT, UPDATE, DELETE
      ON audio_recordings, transcriptions, multimodal_fusion_results
      TO pixelated_ehr_app;
  END IF;
END
$guard$;

-- ---------------------------------------------------------------------------
-- Migration 040: append-only model provenance for generated training artifacts
-- Guarded by sessions.workspace_id, messages, and feedback (031-033).
-- ---------------------------------------------------------------------------
DO $guard$
BEGIN
  IF to_regclass('sessions') IS NULL
     OR to_regclass('training_session_messages') IS NULL
     OR to_regclass('training_session_feedback') IS NULL
     OR NOT EXISTS (
       SELECT 1 FROM pg_attribute
        WHERE attrelid = 'sessions'::regclass
          AND attname = 'workspace_id'
          AND NOT attisdropped
     )
  THEN
    RETURN;
  END IF;

  CREATE TABLE IF NOT EXISTS training_generation_provenance (
    id UUID PRIMARY KEY,
    session_id UUID NOT NULL,
    workspace_id UUID NOT NULL,
    kind TEXT NOT NULL
      CONSTRAINT training_generation_provenance_kind_check
      CHECK (kind IN ('client_reply', 'rubric')),
    message_id UUID,
    feedback_id UUID,
    model TEXT NOT NULL
      CONSTRAINT training_generation_provenance_model_check
      CHECK (char_length(model) BETWEEN 1 AND 200),
    attempts INTEGER NOT NULL DEFAULT 1
      CONSTRAINT training_generation_provenance_attempts_check
      CHECK (attempts >= 1),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT training_generation_provenance_session_workspace_fkey
      FOREIGN KEY (session_id, workspace_id)
      REFERENCES sessions (id, workspace_id) ON DELETE CASCADE,
    CONSTRAINT training_generation_provenance_message_fkey
      FOREIGN KEY (message_id)
      REFERENCES training_session_messages (id) ON DELETE CASCADE,
    CONSTRAINT training_generation_provenance_feedback_fkey
      FOREIGN KEY (feedback_id)
      REFERENCES training_session_feedback (id) ON DELETE CASCADE,
    CONSTRAINT training_generation_provenance_target_check CHECK (
      (kind = 'client_reply' AND message_id IS NOT NULL AND feedback_id IS NULL)
      OR (kind = 'rubric' AND feedback_id IS NOT NULL AND message_id IS NULL)
    )
  );

  CREATE UNIQUE INDEX IF NOT EXISTS idx_training_generation_provenance_message
    ON training_generation_provenance (message_id)
    WHERE message_id IS NOT NULL;
  CREATE UNIQUE INDEX IF NOT EXISTS idx_training_generation_provenance_feedback
    ON training_generation_provenance (feedback_id)
    WHERE feedback_id IS NOT NULL;
  CREATE INDEX IF NOT EXISTS idx_training_generation_provenance_session_created
    ON training_generation_provenance (session_id, created_at);
  CREATE INDEX IF NOT EXISTS idx_training_generation_provenance_workspace_kind_created
    ON training_generation_provenance (workspace_id, kind, created_at);

  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'pixelated_ehr_app') THEN
    REVOKE UPDATE, DELETE ON training_generation_provenance FROM pixelated_ehr_app;
    GRANT SELECT, INSERT ON training_generation_provenance TO pixelated_ehr_app;
  END IF;
END
$guard$;

-- Wire the training deletion ledger (migration 025) if present.
DO $$ BEGIN
  IF to_regprocedure('public.wire_training_deletion_scope()') IS NOT NULL THEN
    PERFORM public.wire_training_deletion_scope();
  END IF;
END $$;

COMMIT;

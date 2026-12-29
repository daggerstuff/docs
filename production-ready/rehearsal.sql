BEGIN;
CREATE TABLE coach_assignment (
 session_id uuid PRIMARY KEY REFERENCES sessions(id) ON DELETE CASCADE,
 tenant uuid NOT NULL, trainee uuid NOT NULL, faculty uuid NOT NULL,
 opening text NOT NULL CHECK(length(opening) BETWEEN 1 AND 2000),
 release text NOT NULL CHECK(release ~ '^[a-f0-9]{64}$'),
 expires timestamptz NOT NULL, revoked boolean NOT NULL DEFAULT true,
 epoch uuid NOT NULL DEFAULT gen_random_uuid(), CHECK(trainee <> faculty)
);
CREATE FUNCTION coach_rotate() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN NEW.epoch := gen_random_uuid(); RETURN NEW; END $$;
CREATE TRIGGER rotate BEFORE UPDATE ON coach_assignment FOR EACH ROW EXECUTE FUNCTION coach_rotate();
CREATE TABLE coach_result (
 session_id uuid REFERENCES coach_assignment ON DELETE CASCADE,
 tenant uuid, epoch uuid, revision text, release text,
 ticket uuid NOT NULL, lease timestamptz NOT NULL,
 turn_id uuid REFERENCES training_session_messages(id) ON DELETE CASCADE,
 skill text CHECK(skill IN ('reflect','clarify')),
 CHECK((turn_id IS NULL) = (skill IS NULL)),
 PRIMARY KEY(session_id,tenant,epoch,revision,release)
);
CREATE VIEW coach_current AS
 SELECT a.*, m.turns, sha256(convert_to(m.turns::text,'UTF8'))::text AS revision
 FROM coach_assignment a JOIN sessions s ON s.id=a.session_id AND s.therapist_id=a.trainee
 CROSS JOIN LATERAL (
   SELECT jsonb_agg(jsonb_build_object('id',id,'text',content) ORDER BY created_at,id) turns
   FROM (SELECT id,content,created_at FROM training_session_messages
     WHERE session_id=s.id AND therapist_id=a.trainee ORDER BY created_at,id LIMIT 32) bounded
 ) m WHERE NOT a.revoked AND a.expires>clock_timestamp() AND s.session_type='training'
 AND (s.context->>'practice'='true' OR s.context->>'synthetic'='true') AND jsonb_array_length(m.turns) BETWEEN 1 AND 31;
DO $$ BEGIN
 IF to_regprocedure('public.wire_training_deletion_scope()') IS NOT NULL THEN
   PERFORM public.wire_training_deletion_scope();
 END IF;
END $$;
COMMIT;

-- Restore the PRD v1.0 record model after the simplified form experiment.
-- Existing consent inferred from anonymous gender is revoked for review.

UPDATE prayer_requests
SET display_consent = 'no'
WHERE requester_gender = 'anonymous' AND display_consent = 'anonymous';

UPDATE praise_reports
SET display_consent = 'no'
WHERE reporter_gender = 'anonymous' AND display_consent = 'anonymous';

-- An older copy of 000003 may already have merged answered and closed into
-- "done" without saving the original. Stop rather than silently mislabel it.
ALTER TABLE prayer_requests ADD COLUMN IF NOT EXISTS status_before_simplification VARCHAR(20);
DO $$ BEGIN
    IF EXISTS (
        SELECT 1 FROM prayer_requests
        WHERE status = 'done' AND status_before_simplification IS NULL
    ) THEN
        RAISE EXCEPTION 'Cannot restore ambiguous done statuses; recover answered/closed from a backup before applying 000005';
    END IF;
END $$;
ALTER TABLE prayer_requests DROP CONSTRAINT IF EXISTS prayer_requests_status_check;
UPDATE prayer_requests SET status = CASE
    WHEN status = 'done' AND status_before_simplification = 'closed' THEN 'closed'
    ELSE CASE status
    WHEN 'not_contacted' THEN 'open'
    WHEN 'in_progress' THEN 'in_prayer'
    WHEN 'done' THEN 'answered'
    ELSE 'open'
    END
END;
ALTER TABLE prayer_requests ALTER COLUMN status SET DEFAULT 'open';
ALTER TABLE prayer_requests ADD CONSTRAINT prayer_requests_status_check
    CHECK (status IN ('open', 'in_prayer', 'answered', 'closed'));
ALTER TABLE prayer_requests DROP COLUMN status_before_simplification;

ALTER TABLE prayer_requests DROP CONSTRAINT IF EXISTS prayer_requests_requester_gender_check;
UPDATE prayer_requests SET requester_gender = 'unspecified' WHERE requester_gender = 'anonymous';
ALTER TABLE prayer_requests ALTER COLUMN requester_gender SET DEFAULT 'unspecified';
ALTER TABLE prayer_requests ADD CONSTRAINT prayer_requests_requester_gender_check
    CHECK (requester_gender IN ('male', 'female', 'unspecified'));

ALTER TABLE praise_reports DROP CONSTRAINT IF EXISTS praise_reports_reporter_gender_check;
UPDATE praise_reports SET reporter_gender = 'unspecified' WHERE reporter_gender = 'anonymous';
ALTER TABLE praise_reports ALTER COLUMN reporter_gender SET DEFAULT 'unspecified';
ALTER TABLE praise_reports ADD CONSTRAINT praise_reports_reporter_gender_check
    CHECK (reporter_gender IN ('male', 'female', 'unspecified'));

DROP INDEX IF EXISTS idx_praise_urgent;
DROP INDEX IF EXISTS idx_praise_status;
ALTER TABLE praise_reports DROP CONSTRAINT IF EXISTS praise_reports_status_check;
ALTER TABLE praise_reports DROP COLUMN IF EXISTS status;
ALTER TABLE praise_reports DROP COLUMN IF EXISTS is_urgent;
ALTER TABLE prayer_requests DROP COLUMN IF EXISTS whatsapp_number;
ALTER TABLE praise_reports DROP COLUMN IF EXISTS whatsapp_number;

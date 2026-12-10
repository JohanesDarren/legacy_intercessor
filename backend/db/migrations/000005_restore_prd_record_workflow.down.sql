-- Reopen the simplified record fields if this migration is rolled back.
ALTER TABLE prayer_requests ADD COLUMN IF NOT EXISTS whatsapp_number VARCHAR(30);
ALTER TABLE praise_reports ADD COLUMN IF NOT EXISTS whatsapp_number VARCHAR(30);

ALTER TABLE prayer_requests DROP CONSTRAINT IF EXISTS prayer_requests_requester_gender_check;
UPDATE prayer_requests SET requester_gender = 'anonymous' WHERE requester_gender = 'unspecified';
ALTER TABLE prayer_requests ALTER COLUMN requester_gender SET DEFAULT 'anonymous';
ALTER TABLE prayer_requests ADD CONSTRAINT prayer_requests_requester_gender_check
    CHECK (requester_gender IN ('male', 'female', 'anonymous'));

ALTER TABLE praise_reports DROP CONSTRAINT IF EXISTS praise_reports_reporter_gender_check;
UPDATE praise_reports SET reporter_gender = 'anonymous' WHERE reporter_gender = 'unspecified';
ALTER TABLE praise_reports ALTER COLUMN reporter_gender SET DEFAULT 'anonymous';
ALTER TABLE praise_reports ADD CONSTRAINT praise_reports_reporter_gender_check
    CHECK (reporter_gender IN ('male', 'female', 'anonymous'));

ALTER TABLE prayer_requests DROP CONSTRAINT IF EXISTS prayer_requests_status_check;
ALTER TABLE prayer_requests ADD COLUMN IF NOT EXISTS status_before_simplification VARCHAR(20);
UPDATE prayer_requests SET status_before_simplification = status
WHERE status_before_simplification IS NULL;
UPDATE prayer_requests SET status = CASE status
    WHEN 'open' THEN 'not_contacted'
    WHEN 'in_prayer' THEN 'in_progress'
    ELSE 'done'
END;
ALTER TABLE prayer_requests ALTER COLUMN status SET DEFAULT 'not_contacted';
ALTER TABLE prayer_requests ADD CONSTRAINT prayer_requests_status_check
    CHECK (status IN ('not_contacted', 'in_progress', 'done'));

ALTER TABLE praise_reports ADD COLUMN IF NOT EXISTS is_urgent BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE praise_reports ADD COLUMN IF NOT EXISTS status VARCHAR(20) NOT NULL DEFAULT 'done';
ALTER TABLE praise_reports ADD CONSTRAINT praise_reports_status_check
    CHECK (status IN ('not_contacted', 'in_progress', 'done'));
CREATE INDEX IF NOT EXISTS idx_praise_urgent ON praise_reports (is_urgent) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_praise_status ON praise_reports (status) WHERE deleted_at IS NULL;

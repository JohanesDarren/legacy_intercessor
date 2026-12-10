-- ================================================================
-- 000004: give praise_reports the same urgency + status fields as
-- prayer_requests, so both forms are truly identical.
--
-- 000003 added whatsapp_number but praise_reports never had
-- is_urgent or status, so the praise form 500'd on insert.
-- ================================================================

ALTER TABLE praise_reports
    ADD COLUMN IF NOT EXISTS is_urgent BOOLEAN NOT NULL DEFAULT false;

ALTER TABLE praise_reports
    ADD COLUMN IF NOT EXISTS status VARCHAR(20) NOT NULL DEFAULT 'done';

-- Constrain to the same three values used by prayer_requests.
ALTER TABLE praise_reports DROP CONSTRAINT IF EXISTS praise_reports_status_check;
ALTER TABLE praise_reports
    ADD CONSTRAINT praise_reports_status_check
    CHECK (status IN ('not_contacted', 'in_progress', 'done'));

-- Existing praise rows are testimonies of completed things, so 'done' is the
-- correct backfill (the column default already covers this).

CREATE INDEX IF NOT EXISTS idx_praise_urgent ON praise_reports (is_urgent) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_praise_status ON praise_reports (status) WHERE deleted_at IS NULL;

ALTER TABLE praise_reports DROP CONSTRAINT IF EXISTS praise_reports_status_check;
DROP INDEX IF EXISTS idx_praise_urgent;
DROP INDEX IF EXISTS idx_praise_status;
ALTER TABLE praise_reports DROP COLUMN IF EXISTS status;
ALTER TABLE praise_reports DROP COLUMN IF EXISTS is_urgent;

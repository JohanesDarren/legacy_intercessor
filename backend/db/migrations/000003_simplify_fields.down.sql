ALTER TABLE prayer_requests DROP CONSTRAINT IF EXISTS prayer_requests_status_check;
UPDATE prayer_requests SET status = CASE
    WHEN status = 'done' AND status_before_simplification = 'closed' THEN 'closed'
    ELSE CASE status
    WHEN 'not_contacted' THEN 'open'
    WHEN 'in_progress'   THEN 'in_prayer'
    ELSE 'answered'
    END
END;
ALTER TABLE prayer_requests
    ADD CONSTRAINT prayer_requests_status_check
    CHECK (status IN ('open', 'in_prayer', 'answered', 'closed'));
ALTER TABLE prayer_requests DROP COLUMN status_before_simplification;

ALTER TABLE prayer_requests DROP CONSTRAINT IF EXISTS prayer_requests_requester_gender_check;
UPDATE prayer_requests SET requester_gender = 'unspecified' WHERE requester_gender = 'anonymous';
ALTER TABLE prayer_requests
    ADD CONSTRAINT prayer_requests_requester_gender_check
    CHECK (requester_gender IN ('male', 'female', 'unspecified'));

ALTER TABLE praise_reports DROP CONSTRAINT IF EXISTS praise_reports_reporter_gender_check;
UPDATE praise_reports SET reporter_gender = 'unspecified' WHERE reporter_gender = 'anonymous';
ALTER TABLE praise_reports
    ADD CONSTRAINT praise_reports_reporter_gender_check
    CHECK (reporter_gender IN ('male', 'female', 'unspecified'));

ALTER TABLE prayer_requests DROP COLUMN IF EXISTS whatsapp_number;
ALTER TABLE praise_reports  DROP COLUMN IF EXISTS whatsapp_number;

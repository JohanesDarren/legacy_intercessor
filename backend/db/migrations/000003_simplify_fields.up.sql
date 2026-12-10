-- ================================================================
-- 000003: simplify prayer/praise to the requested field set
--
-- Fields kept: name, gender, whatsapp, category, urgency,
--              follow-up status, detail, date
-- Removed from the product surface: title (now derived from detail),
-- display_consent (derived from gender), the separate follow-up log.
-- ================================================================

-- ---------------------------------------------------------------- WHATSAPP
ALTER TABLE prayer_requests ADD COLUMN IF NOT EXISTS whatsapp_number VARCHAR(30) NULL;
ALTER TABLE praise_reports  ADD COLUMN IF NOT EXISTS whatsapp_number VARCHAR(30) NULL;

-- ---------------------------------------------------------------- GENDER
-- "anonym" replaces "unspecified" as the third option.
ALTER TABLE prayer_requests DROP CONSTRAINT IF EXISTS prayer_requests_requester_gender_check;
UPDATE prayer_requests SET requester_gender = 'anonymous' WHERE requester_gender = 'unspecified';
ALTER TABLE prayer_requests
    ADD CONSTRAINT prayer_requests_requester_gender_check
    CHECK (requester_gender IN ('male', 'female', 'anonymous'));

ALTER TABLE praise_reports DROP CONSTRAINT IF EXISTS praise_reports_reporter_gender_check;
UPDATE praise_reports SET reporter_gender = 'anonymous' WHERE reporter_gender = 'unspecified';
ALTER TABLE praise_reports
    ADD CONSTRAINT praise_reports_reporter_gender_check
    CHECK (reporter_gender IN ('male', 'female', 'anonymous'));

-- ---------------------------------------------------------------- STATUS
-- Not Contacted / In Progress / Done replaces open/in_prayer/answered/closed.
-- Keep the original value so a later rollback can distinguish answered from closed.
ALTER TABLE prayer_requests ADD COLUMN IF NOT EXISTS status_before_simplification VARCHAR(20);
UPDATE prayer_requests SET status_before_simplification = status
WHERE status_before_simplification IS NULL;
ALTER TABLE prayer_requests DROP CONSTRAINT IF EXISTS prayer_requests_status_check;
UPDATE prayer_requests SET status = CASE status
    WHEN 'open'      THEN 'not_contacted'
    WHEN 'in_prayer' THEN 'in_progress'
    WHEN 'answered'  THEN 'done'
    WHEN 'closed'    THEN 'done'
    ELSE 'not_contacted'
END;
ALTER TABLE prayer_requests ALTER COLUMN status SET DEFAULT 'not_contacted';
ALTER TABLE prayer_requests
    ADD CONSTRAINT prayer_requests_status_check
    CHECK (status IN ('not_contacted', 'in_progress', 'done'));

-- ---------------------------------------------------------------- CATEGORIES
-- One shared category list for both kinds.
INSERT INTO categories (kind, name, sort_order) VALUES
    ('prayer', 'Financial', 1),
    ('prayer', 'Business/Job', 2),
    ('prayer', 'Study', 3),
    ('prayer', 'Health', 4),
    ('prayer', 'Family', 5),
    ('prayer', 'Relationship', 6),
    ('prayer', 'Sin', 7),
    ('prayer', 'Spirituality', 8),
    ('prayer', 'Mental Health', 9),
    ('praise', 'Financial', 1),
    ('praise', 'Business/Job', 2),
    ('praise', 'Study', 3),
    ('praise', 'Health', 4),
    ('praise', 'Family', 5),
    ('praise', 'Relationship', 6),
    ('praise', 'Sin', 7),
    ('praise', 'Spirituality', 8),
    ('praise', 'Mental Health', 9)
ON CONFLICT (kind, name) DO NOTHING;

-- Remap existing records onto the new names before retiring the old ones.
UPDATE prayer_requests p
SET category_id = nc.id
FROM categories oc, categories nc
WHERE oc.id = p.category_id
  AND oc.kind = 'prayer'
  AND nc.kind = 'prayer'
  AND nc.deleted_at IS NULL
  AND nc.name = CASE oc.name
        WHEN 'Finance'      THEN 'Financial'
        WHEN 'Work'         THEN 'Business/Job'
        WHEN 'Spiritual'    THEN 'Spirituality'
        WHEN 'Other'        THEN 'Spirituality'
        WHEN 'Healing'      THEN 'Health'
        WHEN 'Provision'    THEN 'Financial'
        WHEN 'Breakthrough' THEN 'Spirituality'
        WHEN 'Salvation'    THEN 'Spirituality'
        ELSE oc.name
      END
  AND nc.id <> oc.id;

UPDATE praise_reports r
SET category_id = nc.id
FROM categories oc, categories nc
WHERE oc.id = r.category_id
  AND oc.kind = 'praise'
  AND nc.kind = 'praise'
  AND nc.deleted_at IS NULL
  AND nc.name = CASE oc.name
        WHEN 'Finance'      THEN 'Financial'
        WHEN 'Work'         THEN 'Business/Job'
        WHEN 'Spiritual'    THEN 'Spirituality'
        WHEN 'Other'        THEN 'Spirituality'
        WHEN 'Healing'      THEN 'Health'
        WHEN 'Provision'    THEN 'Financial'
        WHEN 'Breakthrough' THEN 'Spirituality'
        WHEN 'Salvation'    THEN 'Spirituality'
        ELSE oc.name
      END
  AND nc.id <> oc.id;

-- Soft-delete the retired categories (keeps FKs on old summaries valid).
UPDATE categories
SET deleted_at = now(), updated_at = now()
WHERE deleted_at IS NULL
  AND name NOT IN (
    'Financial', 'Business/Job', 'Study', 'Health', 'Family',
    'Relationship', 'Sin', 'Spirituality', 'Mental Health'
  );

-- ---------------------------------------------------------------- CONSENT
-- Consent is no longer entered by hand; derive it from the gender choice so
-- the videotron export gate keeps working.
UPDATE prayer_requests
SET display_consent = 'anonymous'
WHERE requester_gender = 'anonymous' AND display_consent = 'no';

UPDATE praise_reports
SET display_consent = 'anonymous'
WHERE reporter_gender = 'anonymous' AND display_consent = 'no';

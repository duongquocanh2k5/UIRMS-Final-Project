-- ============================================================================
-- UIRMS Clean Demo Seed Script (PostgreSQL)
-- Purpose: Remove dev-only test strings, standardize staff & departments,
--          translate leftover Vietnamese category ("Sập nhà"), and preserve
--          at least one mismatched-image incident for Gemini Vision demo.
-- Safe to re-run inside a single ACID transaction.
-- ============================================================================

BEGIN;

-- 1. Remove dev-placeholder internal notes
DELETE FROM incident_notes
WHERE LOWER(TRIM(note)) IN (
    'hello world',
    'adwawd',
    'i just add a note',
    'test note',
    'test'
);

-- 2. Clean or replace dev-test incident titles (preserving any AI-mismatch demo ticket)
UPDATE incidents
SET
    title = 'Damaged road surface near Nguyen Tuyen intersection',
    description = 'Asphalt cracking and shallow pothole affecting two-lane traffic flow.'
WHERE LOWER(TRIM(title)) = 'chưa sửa'
  AND NOT EXISTS (
      SELECT 1
      FROM incident_images ii
      WHERE ii.incident_id = incidents.id
        AND (ii.ai_analysis->>'is_relevant')::boolean IS FALSE
  );

UPDATE incidents
SET
    title = 'Repaired roadside drainage grate on Nguyen Duy Trinh St.',
    description = 'Drainage cover restored and surrounding debris cleared by field crew.'
WHERE LOWER(TRIM(title)) IN ('đã sửa ( edited)', 'đã sửa (edited)', 'đã sửa');

-- 3. Standardize sample staff names to realistic Vietnamese names
UPDATE admins SET full_name = 'Trần Minh Khoa' WHERE TRIM(full_name) = 'Nguyễn Văn B con';
UPDATE admins SET full_name = 'Lê Hoàng Nam'   WHERE TRIM(full_name) = 'Nguyễn Văn 1';
UPDATE admins SET full_name = 'Phạm Quốc Bảo'  WHERE TRIM(full_name) = 'Nguyễn Văn B';

-- 4. Merge & standardize duplicate departments ("đội 1", "đội 2", "Đội 2", "Đội 3")
-- 4a. Ensure canonical department names exist
INSERT INTO departments (name, area)
VALUES
    ('Road & Drainage Maintenance Unit', 'District 2 & Thu Duc City'),
    ('Streetlight & Electrical Unit', 'Thu Duc City Central'),
    ('Environmental & Sanitation Unit', 'District 2 Residential Wards')
ON CONFLICT (name) DO NOTHING;

-- 4b. Reassign staff from legacy/duplicate departments to canonical departments
UPDATE admins
SET department_id = (SELECT id FROM departments WHERE name = 'Road & Drainage Maintenance Unit')
WHERE department_id IN (
    SELECT id FROM departments WHERE LOWER(TRIM(name)) = 'đội 1'
);

UPDATE admins
SET department_id = (SELECT id FROM departments WHERE name = 'Streetlight & Electrical Unit')
WHERE department_id IN (
    SELECT id FROM departments WHERE LOWER(TRIM(name)) = 'đội 2'
);

UPDATE admins
SET department_id = (SELECT id FROM departments WHERE name = 'Environmental & Sanitation Unit')
WHERE department_id IN (
    SELECT id FROM departments WHERE LOWER(TRIM(name)) = 'đội 3'
);

-- 4c. Delete now-unreferenced duplicate/legacy department rows
DELETE FROM departments
WHERE LOWER(TRIM(name)) IN ('đội 1', 'đội 2', 'đội 3')
  AND id NOT IN (SELECT DISTINCT department_id FROM admins WHERE department_id IS NOT NULL);

-- 5. Standardize leftover Vietnamese category "Sập nhà" -> "Structural Collapse"
DO $$
DECLARE
    v_old_id INTEGER;
    v_new_id INTEGER;
BEGIN
    SELECT id INTO v_old_id FROM categories WHERE LOWER(TRIM(name)) = 'sập nhà' LIMIT 1;
    SELECT id INTO v_new_id FROM categories WHERE name = 'Structural Collapse' LIMIT 1;

    IF v_old_id IS NOT NULL THEN
        IF v_new_id IS NULL THEN
            UPDATE categories
            SET name = 'Structural Collapse',
                description = COALESCE(NULLIF(description, ''), 'Collapsed structures, unstable walls, or severe building hazards')
            WHERE id = v_old_id;
        ELSE
            UPDATE incidents SET category_id = v_new_id WHERE category_id = v_old_id;
            DELETE FROM categories WHERE id = v_old_id;
        END IF;
    END IF;
END $$;

-- 6. Verify at least one mismatched-image incident exists for Gemini Vision demo
--    (If none exists in the database, insert a clean showcase record with ai_analysis mismatch)
DO $$
DECLARE
    v_demo_user_id INTEGER;
    v_cat_id INTEGER;
    v_inc_id INTEGER;
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM incident_images
        WHERE (ai_analysis->>'is_relevant')::boolean IS FALSE
           OR (ai_analysis->>'mismatch')::boolean IS TRUE
    ) THEN
        SELECT id INTO v_demo_user_id FROM users ORDER BY id ASC LIMIT 1;
        SELECT id INTO v_cat_id FROM categories WHERE name = 'Road Damage' LIMIT 1;

        IF v_demo_user_id IS NOT NULL AND v_cat_id IS NOT NULL THEN
            INSERT INTO incidents (
                user_id, category_id, title, description,
                latitude, longitude, location_point, location_name, district,
                priority, status, ai_confidence, ai_suggested_category
            )
            VALUES (
                v_demo_user_id, v_cat_id,
                'Reported road damage (AI mismatch demo)',
                'Demo submission with an unrelated photo to illustrate Gemini Vision spam/mismatch detection.',
                10.78677, 106.76421,
                ST_SetSRID(ST_Point(106.76421, 10.78677), 4326),
                '20 Nguyen Tuyen, Binh Trung Tay', 'Thu Duc City',
                'low', 'pending', 0.14, 'Other Urban Issues'
            )
            RETURNING id INTO v_inc_id;

            INSERT INTO incident_images (incident_id, image_url, is_before, ai_analysis)
            VALUES (
                v_inc_id,
                '/uploads/demo-mismatch-placeholder.jpg',
                TRUE,
                jsonb_build_object(
                    'is_relevant', FALSE,
                    'mismatch', TRUE,
                    'confidence', 0.14,
                    'suggested_category', 'Other Urban Issues',
                    'reason', 'Uploaded image does not depict road damage or urban infrastructure.'
                )
            );
        END IF;
    END IF;
END $$;

COMMIT;

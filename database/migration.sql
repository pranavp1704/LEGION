USE legion;

-- =====================================================
-- STEP 1: CREATE OFFICERS TABLE
-- =====================================================

CREATE TABLE IF NOT EXISTS officers (
    officer_id INT AUTO_INCREMENT PRIMARY KEY,
    officer_name VARCHAR(100) NOT NULL,
    username VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);


-- =====================================================
-- STEP 2: ADD OFFICER ID TO INSPECTIONS
-- =====================================================

ALTER TABLE inspections
ADD COLUMN officer_id INT NULL AFTER inspection_id;


-- =====================================================
-- STEP 3: ADD LOT CATEGORY SUPPORT
-- =====================================================

ALTER TABLE lots
ADD COLUMN suggested_category VARCHAR(100) NULL AFTER product_name,
ADD COLUMN confirmed_category VARCHAR(100) NULL AFTER suggested_category,
ADD COLUMN category_confirmed_by_officer BOOLEAN DEFAULT FALSE AFTER confirmed_category,
ADD COLUMN category_confirmed_officer_id INT NULL AFTER category_confirmed_by_officer,
ADD COLUMN category_confirmed_at DATETIME NULL AFTER category_confirmed_officer_id;


-- =====================================================
-- STEP 4: UPDATE EXTRACTED FIELDS
-- =====================================================

ALTER TABLE extracted_fields
ADD COLUMN confidence_score DECIMAL(5,2) NULL AFTER field_value,
ADD COLUMN bounding_box JSON NULL AFTER confidence_score,
ADD COLUMN detected BOOLEAN DEFAULT TRUE AFTER bounding_box,
ADD COLUMN is_manually_corrected BOOLEAN DEFAULT FALSE AFTER detected,
ADD COLUMN officer_remarks TEXT NULL AFTER is_manually_corrected;


-- =====================================================
-- STEP 5: UPDATE FINDINGS
-- =====================================================

ALTER TABLE findings
ADD COLUMN bounding_box JSON NULL AFTER evidence_image_id,
ADD COLUMN damage_indicator BOOLEAN DEFAULT FALSE AFTER bounding_box,
ADD COLUMN officer_remarks TEXT NULL AFTER status;


-- =====================================================
-- STEP 6: UPDATE OFFICER DECISIONS
-- =====================================================

ALTER TABLE officer_decisions
ADD COLUMN officer_id INT NULL AFTER finding_id;


-- =====================================================
-- STEP 7: ADD FOREIGN KEYS
-- =====================================================

ALTER TABLE inspections
ADD CONSTRAINT fk_inspections_officer
FOREIGN KEY (officer_id)
REFERENCES officers(officer_id)
ON DELETE CASCADE;


ALTER TABLE lots
ADD CONSTRAINT fk_lots_category_officer
FOREIGN KEY (category_confirmed_officer_id)
REFERENCES officers(officer_id)
ON DELETE SET NULL;


ALTER TABLE officer_decisions
ADD CONSTRAINT fk_decisions_officer
FOREIGN KEY (officer_id)
REFERENCES officers(officer_id)
ON DELETE CASCADE;


-- =====================================================
-- STEP 8: ADD INDEXES
-- =====================================================

CREATE INDEX idx_inspections_officer
ON inspections(officer_id);

CREATE INDEX idx_lots_inspection
ON lots(inspection_id);

CREATE INDEX idx_samples_lot
ON samples(lot_id);

CREATE INDEX idx_sample_images_sample
ON sample_images(sample_id);

CREATE INDEX idx_extracted_fields_image
ON extracted_fields(sample_image_id);

CREATE INDEX idx_findings_sample
ON findings(sample_id);

CREATE INDEX idx_decisions_finding
ON officer_decisions(finding_id);

CREATE INDEX idx_decisions_officer
ON officer_decisions(officer_id);
CREATE DATABASE IF NOT EXISTS legion;

USE legion;

-- =====================================================
-- 1. OFFICERS
-- =====================================================

CREATE TABLE IF NOT EXISTS officers (
    officer_id INT AUTO_INCREMENT PRIMARY KEY,
    officer_name VARCHAR(100) NOT NULL,
    username VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);


-- =====================================================
-- 2. INSPECTIONS
-- =====================================================

CREATE TABLE IF NOT EXISTS inspections (
    inspection_id INT AUTO_INCREMENT PRIMARY KEY,
    officer_id INT NOT NULL,
    location VARCHAR(255),
    inspection_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('IN_PROGRESS', 'COMPLETED') DEFAULT 'IN_PROGRESS',

    FOREIGN KEY (officer_id)
        REFERENCES officers(officer_id)
        ON DELETE CASCADE
);


-- =====================================================
-- 3. LOTS
-- =====================================================

CREATE TABLE IF NOT EXISTS lots (
    lot_id INT AUTO_INCREMENT PRIMARY KEY,
    inspection_id INT NOT NULL,
    lot_number VARCHAR(100) NOT NULL,
    product_name VARCHAR(255),
    suggested_category VARCHAR(100),
    product_category VARCHAR(100),
    confirmed_category VARCHAR(100),
    category_confirmed_by_officer BOOLEAN DEFAULT FALSE,
    category_confirmed_officer_id INT,
    category_confirmed_at DATETIME,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (inspection_id)
        REFERENCES inspections(inspection_id)
        ON DELETE CASCADE,

    FOREIGN KEY (category_confirmed_officer_id)
        REFERENCES officers(officer_id)
        ON DELETE SET NULL
);


-- =====================================================
-- 4. SAMPLES
-- =====================================================

CREATE TABLE IF NOT EXISTS samples (
    sample_id INT AUTO_INCREMENT PRIMARY KEY,
    lot_id INT NOT NULL,
    sample_number INT NOT NULL,
    captured_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (lot_id)
        REFERENCES lots(lot_id)
        ON DELETE CASCADE
);


-- =====================================================
-- 5. SAMPLE IMAGES
-- =====================================================

CREATE TABLE IF NOT EXISTS sample_images (
    sample_image_id INT AUTO_INCREMENT PRIMARY KEY,
    sample_id INT NOT NULL,
    image_path VARCHAR(500) NOT NULL,
    image_type ENUM(
        'FRONT',
        'BACK',
        'SIDE',
        'DECLARATION',
        'OTHER'
    ) DEFAULT 'OTHER',
    captured_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (sample_id)
        REFERENCES samples(sample_id)
        ON DELETE CASCADE
);


-- =====================================================
-- 6. EXTRACTED FIELDS
-- =====================================================

CREATE TABLE IF NOT EXISTS extracted_fields (
    field_id INT AUTO_INCREMENT PRIMARY KEY,
    sample_image_id INT NOT NULL,
    field_name VARCHAR(100) NOT NULL,
    field_value TEXT,
    confidence_score DECIMAL(5,2),
    bounding_box JSON,
    detected BOOLEAN DEFAULT TRUE,
    is_manually_corrected BOOLEAN DEFAULT FALSE,
    officer_remarks TEXT,
    extracted_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (sample_image_id)
        REFERENCES sample_images(sample_image_id)
        ON DELETE CASCADE
);


-- =====================================================
-- 7. FINDINGS
-- =====================================================

CREATE TABLE IF NOT EXISTS findings (
    finding_id INT AUTO_INCREMENT PRIMARY KEY,
    sample_id INT NOT NULL,
    finding_type VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    applicable_rule VARCHAR(255),
    severity ENUM('LOW', 'MEDIUM', 'HIGH') DEFAULT 'MEDIUM',
    evidence_image_id INT,
    bounding_box JSON,
    damage_indicator BOOLEAN DEFAULT FALSE,
    status ENUM(
        'POTENTIAL',
        'CONFIRMED',
        'REJECTED',
        'NEEDS_MANUAL_VERIFICATION'
    ) DEFAULT 'POTENTIAL',
    officer_remarks TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (sample_id)
        REFERENCES samples(sample_id)
        ON DELETE CASCADE,

    FOREIGN KEY (evidence_image_id)
        REFERENCES sample_images(sample_image_id)
        ON DELETE SET NULL
);


-- =====================================================
-- 8. OFFICER DECISIONS
-- =====================================================

CREATE TABLE IF NOT EXISTS officer_decisions (
    decision_id INT AUTO_INCREMENT PRIMARY KEY,
    finding_id INT NOT NULL,
    officer_id INT NOT NULL,
    decision ENUM(
        'CONFIRM',
        'REJECT',
        'NEEDS_MANUAL_VERIFICATION'
    ) NOT NULL,
    remarks TEXT,
    decided_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (finding_id)
        REFERENCES findings(finding_id)
        ON DELETE CASCADE,

    FOREIGN KEY (officer_id)
        REFERENCES officers(officer_id)
        ON DELETE CASCADE
);


-- =====================================================
-- INDEXES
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
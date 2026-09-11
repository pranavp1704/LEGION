CREATE DATABASE IF NOT EXISTS legion;

USE legion;

-- 1. Inspections
CREATE TABLE IF NOT EXISTS inspections (
    inspection_id INT AUTO_INCREMENT PRIMARY KEY,
    officer_name VARCHAR(100) NOT NULL,
    location VARCHAR(255),
    inspection_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('IN_PROGRESS', 'COMPLETED') DEFAULT 'IN_PROGRESS'
);

-- 2. Lots
CREATE TABLE IF NOT EXISTS lots (
    lot_id INT AUTO_INCREMENT PRIMARY KEY,
    inspection_id INT NOT NULL,
    lot_number VARCHAR(100) NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (inspection_id)
        REFERENCES inspections(inspection_id)
        ON DELETE CASCADE
);

-- 3. Samples
CREATE TABLE IF NOT EXISTS samples (
    sample_id INT AUTO_INCREMENT PRIMARY KEY,
    lot_id INT NOT NULL,
    sample_number INT NOT NULL,
    captured_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (lot_id)
        REFERENCES lots(lot_id)
        ON DELETE CASCADE
);

-- 4. Sample Images
CREATE TABLE IF NOT EXISTS sample_images (
    image_id INT AUTO_INCREMENT PRIMARY KEY,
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

-- 5. Extracted Fields
CREATE TABLE IF NOT EXISTS extracted_fields (
    field_id INT AUTO_INCREMENT PRIMARY KEY,
    sample_id INT NOT NULL,
    field_name VARCHAR(100) NOT NULL,
    field_value TEXT,
    confidence DECIMAL(5,2),
    source_image_id INT,
    extracted_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (sample_id)
        REFERENCES samples(sample_id)
        ON DELETE CASCADE,

    FOREIGN KEY (source_image_id)
        REFERENCES sample_images(image_id)
        ON DELETE SET NULL
);

-- 6. Findings
CREATE TABLE IF NOT EXISTS findings (
    finding_id INT AUTO_INCREMENT PRIMARY KEY,
    sample_id INT NOT NULL,
    finding_type VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    applicable_rule VARCHAR(255),
    severity ENUM('LOW', 'MEDIUM', 'HIGH') DEFAULT 'MEDIUM',
    evidence_image_id INT,
    status ENUM(
        'POTENTIAL',
        'CONFIRMED',
        'REJECTED',
        'NEEDS_MANUAL_VERIFICATION'
    ) DEFAULT 'POTENTIAL',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (sample_id)
        REFERENCES samples(sample_id)
        ON DELETE CASCADE,

    FOREIGN KEY (evidence_image_id)
        REFERENCES sample_images(image_id)
        ON DELETE SET NULL
);

-- 7. Officer Decisions
CREATE TABLE IF NOT EXISTS officer_decisions (
    decision_id INT AUTO_INCREMENT PRIMARY KEY,
    finding_id INT NOT NULL,
    officer_name VARCHAR(100) NOT NULL,
    decision ENUM(
        'CONFIRMED',
        'REJECTED',
        'NEEDS_MANUAL_VERIFICATION'
    ) NOT NULL,
    remarks TEXT,
    decided_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (finding_id)
        REFERENCES findings(finding_id)
        ON DELETE CASCADE
);
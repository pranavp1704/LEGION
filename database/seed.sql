USE legion;

-- ============================================
-- DEMO OFFICERS
-- ============================================

INSERT INTO officers
(officer_name, username, password_hash)
VALUES
('Demo Officer One', 'demo_officer_1', 'DEMO_HASH_1'),
('Demo Officer Two', 'demo_officer_2', 'DEMO_HASH_2');


-- ============================================
-- DEMO INSPECTIONS
-- ============================================

INSERT INTO inspections
(officer_id, location, inspection_date, status)
VALUES
(1, 'ABC Supermarket', '2026-09-01 10:00:00', 'COMPLETED'),
(2, 'Fresh Mart', '2026-09-03 11:30:00', 'COMPLETED'),
(1, 'City Grocery', '2026-09-05 14:00:00', 'COMPLETED');


-- ============================================
-- DEMO LOTS
-- ============================================

INSERT INTO lots
(
    inspection_id,
    lot_number,
    product_name,
    product_category,
    category_confirmed_by_officer,
    category_confirmed_officer_id,
    category_confirmed_at
)
VALUES
(
    1,
    'LOT-001',
    'Packaged Biscuits',
    'Food',
    TRUE,
    1,
    '2026-09-01 10:15:00'
),
(
    2,
    'LOT-002',
    'Packaged Snacks',
    'Food',
    TRUE,
    2,
    '2026-09-03 11:45:00'
),
(
    3,
    'LOT-003',
    'Cooking Oil',
    'Edible Oil',
    TRUE,
    1,
    '2026-09-05 14:15:00'
);


-- ============================================
-- DEMO SAMPLES
-- ============================================

INSERT INTO samples
(lot_id, sample_number)
VALUES
(1, 1),
(1, 2),
(1, 3),
(2, 1),
(2, 2),
(3, 1),
(3, 2);


-- ============================================
-- DEMO SAMPLE IMAGES
-- ============================================

INSERT INTO sample_images
(sample_id, image_path, image_type)
VALUES
(1, 'uploads/sample1.jpg', 'DECLARATION'),
(2, 'uploads/sample2.jpg', 'DECLARATION'),
(3, 'uploads/sample3.jpg', 'DECLARATION'),
(4, 'uploads/sample4.jpg', 'DECLARATION'),
(5, 'uploads/sample5.jpg', 'DECLARATION'),
(6, 'uploads/sample6.jpg', 'DECLARATION'),
(7, 'uploads/sample7.jpg', 'DECLARATION');


-- ============================================
-- DEMO OCR EXTRACTED FIELDS
-- Bounding boxes are normalized 0-1
-- ============================================

INSERT INTO extracted_fields
(
    sample_image_id,
    field_name,
    field_value,
    confidence_score,
    bounding_box,
    detected,
    is_manually_corrected,
    officer_remarks
)
VALUES
(
    1,
    'MRP',
    '250',
    94.50,
    '{"x":0.62,"y":0.08,"width":0.18,"height":0.06,"is_expected_area":false}',
    TRUE,
    FALSE,
    NULL
),
(
    1,
    'net_quantity',
    '500 g',
    87.30,
    '{"x":0.10,"y":0.15,"width":0.18,"height":0.045,"is_expected_area":false}',
    TRUE,
    FALSE,
    NULL
),
(
    1,
    'manufacturer',
    'ABC Foods Pvt Ltd',
    91.20,
    '{"x":0.10,"y":0.30,"width":0.40,"height":0.06,"is_expected_area":false}',
    TRUE,
    FALSE,
    NULL
),
(
    1,
    'expiry_date',
    NULL,
    NULL,
    '{"x":0.10,"y":0.50,"width":0.40,"height":0.08,"is_expected_area":true}',
    FALSE,
    FALSE,
    NULL
);


-- ============================================
-- DEMO FINDING
-- AI/rule-generated findings begin as POTENTIAL
-- ============================================

INSERT INTO findings
(
    sample_id,
    finding_type,
    description,
    applicable_rule,
    severity,
    evidence_image_id,
    bounding_box,
    damage_indicator,
    status
)
VALUES
(
    1,
    'MISSING_DECLARATION',
    'Expected expiry declaration was not detected',
    'FOOD-DATE-001',
    'MEDIUM',
    1,
    '{"x":0.10,"y":0.50,"width":0.40,"height":0.08,"is_expected_area":true}',
    FALSE,
    'POTENTIAL'
);


-- ============================================
-- DEMO OFFICER DECISION
-- ============================================

INSERT INTO officer_decisions
(
    finding_id,
    officer_id,
    decision,
    remarks
)
VALUES
(
    1,
    1,
    'NEEDS_MANUAL_VERIFICATION',
    'Text region requires manual review.'
);
const express = require("express");
const cors = require("cors");
const jwt = require("jsonwebtoken");
const bcrypt = require("bcryptjs");
const db = require("./db");
const multer = require("multer");
const path = require("path");

require("dotenv").config();

const app = express();

app.use(cors());
app.use(express.json());


// ===============================
// JWT AUTHENTICATION MIDDLEWARE
// ===============================

function authenticateToken(req, res, next) {
    const authHeader = req.headers["authorization"];
    const token = authHeader && authHeader.split(" ")[1];

    if (!token) {
        return res.status(401).json({
            error: "Access token required"
        });
    }

    jwt.verify(token, process.env.JWT_SECRET, (error, user) => {
        if (error) {
            return res.status(403).json({
                error: "Invalid or expired token"
            });
        }

        req.user = user;
        next();
    });
}


// ===============================
// FILE UPLOAD CONFIGURATION
// ===============================

const storage = multer.diskStorage({
    destination: function (req, file, cb) {
        cb(null, "uploads/");
    },

    filename: function (req, file, cb) {
        const uniqueName =
            Date.now() +
            "-" +
            Math.round(Math.random() * 1E9) +
            path.extname(file.originalname);

        cb(null, uniqueName);
    }
});

const upload = multer({ storage: storage });


// ===============================
// TEST ROUTE
// ===============================

app.get("/ping", (req, res) => {
    res.json({
        message: "LEGION backend is working"
    });
});


// ===============================
// CREATE INSPECTION
// ===============================

app.post(
    "/api/inspections",
    authenticateToken,
    async (req, res) => {

        try {
            const {
                officer_name,
                location,
                inspection_date,
                status
            } = req.body;

            const officer_id = req.user.officer_id;

            const [result] = await db.query(
                `INSERT INTO inspections
                (officer_id, officer_name, location, inspection_date, status)
                VALUES (?, ?, ?, ?, ?)`,
                [
                    officer_id,
                    officer_name,
                    location,
                    inspection_date,
                    status
                ]
            );

            res.json({
                message: "Inspection created successfully",
                inspection_id: result.insertId
            });

        } catch (error) {
            console.log(error);

            res.status(500).json({
                error: "Failed to create inspection"
            });
        }
    }
);


// ===============================
// GET INSPECTION HISTORY
// ===============================

app.get("/api/inspections", async (req, res) => {

    try {

        const [rows] = await db.query(
            `SELECT * FROM inspections
             ORDER BY inspection_id DESC`
        );

        res.json(rows);

    } catch (error) {

        console.log(error);

        res.status(500).json({
            error: "Failed to fetch inspections"
        });
    }
});


// ===============================
// SEARCH INSPECTIONS
// ===============================

app.get("/api/inspections/search", async (req, res) => {

    try {

        const q = req.query.q || "";

        const [rows] = await db.query(
            `SELECT * FROM inspections
             WHERE officer_name LIKE ?
             OR location LIKE ?
             OR status LIKE ?
             ORDER BY inspection_id DESC`,
            [
                `%${q}%`,
                `%${q}%`,
                `%${q}%`
            ]
        );

        res.json(rows);

    } catch (error) {

        console.log(error);

        res.status(500).json({
            error: "Search failed"
        });
    }
});


// ===============================
// GET INSPECTION DETAILS
// ===============================

app.get("/api/inspections/:inspection_id", async (req, res) => {

    try {

        const inspection_id = req.params.inspection_id;

        const [rows] = await db.query(
            `SELECT * FROM inspections
             WHERE inspection_id = ?`,
            [inspection_id]
        );

        if (rows.length === 0) {
            return res.status(404).json({
                error: "Inspection not found"
            });
        }

        res.json(rows[0]);

    } catch (error) {

        console.log(error);

        res.status(500).json({
            error: "Failed to fetch inspection"
        });
    }
});


// ===============================
// CREATE LOT
// ===============================

app.post(
    "/api/lots",
    authenticateToken,
    async (req, res) => {

        try {

            const {
                inspection_id,
                product_name,
                product_category
            } = req.body;

            if (!product_name) {
                return res.status(400).json({
                    error: "product_name is required"
                });
            }

            const [result] = await db.query(
                `INSERT INTO lots
                (inspection_id, product_name, product_category)
                VALUES (?, ?, ?)`,
                [
                    inspection_id,
                    product_name,
                    product_category
                ]
            );

            res.json({
                message: "Lot created successfully",
                lot_id: result.insertId
            });

        } catch (error) {

            console.log(error);

            res.status(500).json({
                error: "Failed to create lot"
            });
        }
    }
);


// ===============================
// GET LOTS FOR INSPECTION
// ===============================

app.get(
    "/api/inspections/:inspection_id/lots",
    async (req, res) => {

        try {

            const inspection_id = req.params.inspection_id;

            const [rows] = await db.query(
                `SELECT * FROM lots
                 WHERE inspection_id = ?
                 ORDER BY lot_id`,
                [inspection_id]
            );

            res.json(rows);

        } catch (error) {

            console.log(error);

            res.status(500).json({
                error: "Failed to fetch lots"
            });
        }
    }
);


// ===============================
// GET LOT DETAILS
// ===============================

app.get("/api/lots/:inspection_id", async (req, res) => {

    try {

        const inspection_id = req.params.inspection_id;

        const [rows] = await db.query(
            `SELECT * FROM lots
             WHERE inspection_id = ?
             ORDER BY lot_id`,
            [inspection_id]
        );

        res.json(rows);

    } catch (error) {

        console.log(error);

        res.status(500).json({
            error: "Failed to fetch lots"
        });
    }
});


// ===============================
// CREATE SAMPLE
// ===============================

app.post(
    "/api/samples",
    authenticateToken,
    async (req, res) => {

        try {

            const {
                lot_id,
                sample_number
            } = req.body;

            if (sample_number === undefined) {
                return res.status(400).json({
                    error: "sample_number is required"
                });
            }

            const [result] = await db.query(
                `INSERT INTO samples
                (lot_id, sample_number)
                VALUES (?, ?)`,
                [
                    lot_id,
                    sample_number
                ]
            );

            res.json({
                message: "Sample created successfully",
                sample_id: result.insertId
            });

        } catch (error) {

            console.log(error);

            res.status(500).json({
                error: "Failed to create sample"
            });
        }
    }
);


// ===============================
// GET SAMPLES FOR LOT
// ===============================

app.get(
    "/api/lots/:lot_id/samples",
    async (req, res) => {

        try {

            const lot_id = req.params.lot_id;

            const [rows] = await db.query(
                `SELECT * FROM samples
                 WHERE lot_id = ?
                 ORDER BY sample_id`,
                [lot_id]
            );

            res.json(rows);

        } catch (error) {

            console.log(error);

            res.status(500).json({
                error: "Failed to fetch samples"
            });
        }
    }
);


// ===============================
// GET SAMPLES BY LOT
// ===============================

app.get("/api/samples/:lot_id", async (req, res) => {

    try {

        const lot_id = req.params.lot_id;

        const [rows] = await db.query(
            `SELECT * FROM samples
             WHERE lot_id = ?
             ORDER BY sample_id`,
            [lot_id]
        );

        res.json(rows);

    } catch (error) {

        console.log(error);

        res.status(500).json({
            error: "Failed to fetch samples"
        });
    }
});


// ===============================
// UPLOAD SAMPLE IMAGE
// ===============================

app.post(
    "/api/sample-images",
    authenticateToken,
    upload.single("image"),
    async (req, res) => {

        try {

            const {
                sample_id,
                image_type
            } = req.body;

            if (!sample_id) {
                return res.status(400).json({
                    error: "sample_id is required"
                });
            }

            if (!req.file) {
                return res.status(400).json({
                    error: "image is required"
                });
            }

            const image_path = req.file.path;

            const [result] = await db.query(
                `INSERT INTO sample_images
                (sample_id, image_type, image_path)
                VALUES (?, ?, ?)`,
                [
                    sample_id,
                    image_type,
                    image_path
                ]
            );

            res.json({
                message: "Sample image uploaded successfully",
                image_id: result.insertId,
                sample_id: sample_id,
                image_path: image_path,
                image_type: image_type
            });

        } catch (error) {

            console.log(error);

            res.status(500).json({
                error: "Failed to upload sample image"
            });
        }
    }
);


// ===============================
// GET SAMPLE IMAGES
// ===============================

app.get(
    "/api/sample-images/:sample_id",
    async (req, res) => {

        try {

            const sample_id = req.params.sample_id;

            const [rows] = await db.query(
                `SELECT * FROM sample_images
                 WHERE sample_id = ?
                 ORDER BY image_id`,
                [sample_id]
            );

            res.json(rows);

        } catch (error) {

            console.log(error);

            res.status(500).json({
                error: "Failed to fetch sample images"
            });
        }
    }
);


// ===============================
// CREATE EXTRACTED FIELD
// ===============================

app.post(
    "/api/extracted-fields",
    authenticateToken,
    async (req, res) => {

        try {

            const {
                sample_id,
                field_name,
                field_value,
                confidence,
                source_image_id,
                bbox_x,
                bbox_y,
                bbox_width,
                bbox_height
            } = req.body;

            const [result] = await db.query(
                `INSERT INTO extracted_fields
                (
                    sample_id,
                    field_name,
                    field_value,
                    confidence,
                    source_image_id,
                    bbox_x,
                    bbox_y,
                    bbox_width,
                    bbox_height
                )
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
                [
                    sample_id,
                    field_name,
                    field_value,
                    confidence,
                    source_image_id,
                    bbox_x,
                    bbox_y,
                    bbox_width,
                    bbox_height
                ]
            );

            res.json({
                message: "Extracted field saved successfully",
                field_id: result.insertId
            });

        } catch (error) {

            console.log(error);

            res.status(500).json({
                error: "Failed to save extracted field"
            });
        }
    }
);


// ===============================
// GET EXTRACTED FIELDS
// ===============================

app.get(
    "/api/samples/:sample_id/extracted-fields",
    async (req, res) => {

        try {

            const sample_id = req.params.sample_id;

            const [rows] = await db.query(
                `SELECT * FROM extracted_fields
                 WHERE sample_id = ?
                 ORDER BY field_id`,
                [sample_id]
            );

            res.json(rows);

        } catch (error) {

            console.log(error);

            res.status(500).json({
                error: "Failed to fetch extracted fields"
            });
        }
    }
);


// ===============================
// CREATE FINDING
// ===============================

app.post(
    "/api/findings",
    authenticateToken,
    async (req, res) => {

        try {

            const {
                sample_id,
                finding_type,
                description,
                applicable_rule,
                severity,
                evidence_image_id,
                status,
                bbox_x,
                bbox_y,
                bbox_width,
                bbox_height,
                damage_indicator
            } = req.body;

            const [result] = await db.query(
                `INSERT INTO findings
                (
                    sample_id,
                    finding_type,
                    description,
                    applicable_rule,
                    severity,
                    evidence_image_id,
                    status,
                    bbox_x,
                    bbox_y,
                    bbox_width,
                    bbox_height,
                    damage_indicator
                )
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
                [
                    sample_id,
                    finding_type,
                    description,
                    applicable_rule,
                    severity,
                    evidence_image_id,
                    status,
                    bbox_x,
                    bbox_y,
                    bbox_width,
                    bbox_height,
                    damage_indicator
                ]
            );

            res.json({
                message: "Finding saved successfully",
                finding_id: result.insertId
            });

        } catch (error) {

            console.log(error);

            res.status(500).json({
                error: "Failed to save finding"
            });
        }
    }
);


// ===============================
// CREATE OFFICER DECISION
// ===============================

app.post(
    "/api/officer-decisions",
    authenticateToken,
    async (req, res) => {

        try {

            const {
                finding_id,
                decision,
                remarks
            } = req.body;

            const officer_id = req.user.officer_id;
            const officer_name = req.user.officer_name;

            const [result] = await db.query(
                `INSERT INTO officer_decisions
                (
                    finding_id,
                    officer_id,
                    officer_name,
                    decision,
                    remarks
                )
                VALUES (?, ?, ?, ?, ?)`,
                [
                    finding_id,
                    officer_id,
                    officer_name,
                    decision,
                    remarks
                ]
            );

            res.json({
                message: "Officer decision saved successfully",
                decision_id: result.insertId
            });

        } catch (error) {

            console.log(error);

            res.status(500).json({
                error: "Failed to save officer decision"
            });
        }
    }
);


// ===============================
// LOGIN
// ===============================

app.post("/api/auth/login", async (req, res) => {

    try {

        const {
            username,
            password
        } = req.body;

        const [rows] = await db.query(
            `SELECT * FROM officers
             WHERE username = ?`,
            [username]
        );

        if (rows.length === 0) {
            return res.status(401).json({
                error: "Invalid username or password"
            });
        }

        const officer = rows[0];

        const passwordMatch = await bcrypt.compare(
            password,
            officer.password_hash
        );

        if (!passwordMatch) {
            return res.status(401).json({
                error: "Invalid username or password"
            });
        }

        const token = jwt.sign(
            {
                officer_id: officer.officer_id,
                username: officer.username,
                officer_name: officer.officer_name
            },
            process.env.JWT_SECRET,
            {
                expiresIn: "8h"
            }
        );

        res.json({
            message: "Login successful",
            token: token,
            officer: {
                officer_id: officer.officer_id,
                officer_name: officer.officer_name,
                username: officer.username
            }
        });

    } catch (error) {

        console.log(error);

        res.status(500).json({
            error: "Login failed"
        });
    }
});


// ===============================
// GET FINDINGS FOR SAMPLE
// ===============================

app.get(
    "/api/samples/:sample_id/findings",
    async (req, res) => {

        try {

            const sample_id = req.params.sample_id;

            const [rows] = await db.query(
                `SELECT * FROM findings
                 WHERE sample_id = ?
                 ORDER BY finding_id`,
                [sample_id]
            );

            res.json(rows);

        } catch (error) {

            console.log(error);

            res.status(500).json({
                error: "Failed to fetch findings"
            });
        }
    }
);


// ===============================
// GET OFFICER DECISION FOR FINDING
// ===============================

app.get(
    "/api/findings/:finding_id/officer-decision",
    async (req, res) => {

        try {

            const finding_id = req.params.finding_id;

            const [rows] = await db.query(
                `SELECT
                    od.*,
                    o.officer_name,
                    o.username
                 FROM officer_decisions od
                 LEFT JOIN officers o
                 ON od.officer_id = o.officer_id
                 WHERE od.finding_id = ?
                 ORDER BY od.decision_id DESC`,
                [finding_id]
            );

            res.json(rows);

        } catch (error) {

            console.log(error);

            res.status(500).json({
                error: "Failed to fetch officer decision"
            });
        }
    }
);


// ===============================
// START SERVER
// ===============================

app.listen(3000, () => {
    console.log("LEGION backend running on http://localhost:3000");
});
const express = require("express");
const db = require("./db");

const app = express();
const PORT = 3000;

app.use(express.json());


// Test endpoint
app.get("/ping", (req, res) => {
    res.json({
        status: "ok",
        message: "LEGION backend is running"
    });
});


// Get all inspections
app.get("/api/inspections", async (req, res) => {
    try {
        const [rows] = await db.query(
            "SELECT * FROM inspections ORDER BY inspection_date DESC"
        );

        res.json(rows);
    } catch (error) {
        console.error("Database error:", error.message);

        res.status(500).json({
            error: "Failed to fetch inspections"
        });
    }
});


// Create a new inspection
app.post("/api/inspections", async (req, res) => {
    try {
        const { officer_name, location } = req.body;

        if (!officer_name) {
            return res.status(400).json({
                error: "officer_name is required"
            });
        }

        const [result] = await db.query(
            "INSERT INTO inspections (officer_name, location) VALUES (?, ?)",
            [officer_name, location || null]
        );

        res.status(201).json({
            message: "Inspection created successfully",
            inspection_id: result.insertId
        });

    } catch (error) {
        console.error("Database error:", error.message);

        res.status(500).json({
            error: "Failed to create inspection"
        });
    }
});


app.listen(PORT, () => {
    console.log(`LEGION backend running on http://localhost:${PORT}`);
});
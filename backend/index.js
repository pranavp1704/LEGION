const express = require("express");

const app = express();
const PORT = 3000;

app.get("/ping", (req, res) => {
    res.json({
        status: "ok",
        message: "LEGION backend is running"
    });
});

app.listen(PORT, () => {
    console.log(`LEGION backend running on http://localhost:${PORT}`);
});
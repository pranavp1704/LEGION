const express = require("express");
const cors = require("cors");

const app = express();

app.use(cors());
app.use(express.json());

app.get("/", (req, res) => {
    res.json({
        message: "LEGION Backend is running"
    });
});

const PORT = 5000;

app.listen(PORT, () => {
    console.log(`LEGION Backend running on port ${PORT}`);
});
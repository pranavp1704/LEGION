const { execFile } = require("child_process");
const { promisify } = require("util");

const execFileAsync = promisify(execFile);

async function runOCR(imagePath) {
    const { stdout } = await execFileAsync(
        "tesseract",
        [imagePath, "stdout", "--psm", "6", "tsv"],
        {
            maxBuffer: 10 * 1024 * 1024
        }
    );

    const lines = stdout.trim().split(/\r?\n/);

    if (lines.length <= 1) {
        return {
            text: "",
            confidence: 0,
            words: []
        };
    }

    const headers = lines[0].split("\t");

    const words = [];
    let imageWidth = 0;
    let imageHeight = 0;

    for (let i = 1; i < lines.length; i++) {
        const columns = lines[i].split("\t");

        if (columns.length < headers.length) {
            continue;
        }

        const level = Number(columns[0]);
        const left = Number(columns[6]);
        const top = Number(columns[7]);
        const width = Number(columns[8]);
        const height = Number(columns[9]);
        const confidence = Number(columns[10]);
        const text = columns[11] ? columns[11].trim() : "";

        // Page-level row gives image dimensions
        if (level === 1) {
            imageWidth = width;
            imageHeight = height;
        }

        // Word-level OCR result
        if (level === 5 && text) {
            words.push({
                text,
                confidence,
                bbox: {
                    x0: left,
                    y0: top,
                    x1: left + width,
                    y1: top + height
                }
            });
        }
    }

    const validWords = words.filter(
        word => Number.isFinite(word.confidence)
    );

    const overallConfidence =
        validWords.length > 0
            ? validWords.reduce(
                (sum, word) => sum + word.confidence,
                0
            ) / validWords.length
            : 0;

    const text = validWords
        .map(word => word.text)
        .join(" ");

    return {
        text,
        confidence: Number(overallConfidence.toFixed(2)),
        image_width: imageWidth,
        image_height: imageHeight,
        words
    };
}

module.exports = {
    runOCR
};
const { extractFields } = require("./fieldExtraction");

const testOCRData = {
    text: "MRP: Rs. 120 Net Quantity: 5 kg Manufactured by ABC Foods Pvt Ltd Consumer Care: 1800-123-4567 Mfg Date: 10/08/2026 Best Before: 10/08/2027",

    image_width: 1152,
    image_height: 648,

    words: [
        { text: "MRP:", confidence: 93, bbox: { x0: 314, y0: 173, x1: 351, y1: 184 } },
        { text: "Rs.", confidence: 96, bbox: { x0: 357, y0: 173, x1: 377, y1: 184 } },
        { text: "120", confidence: 97, bbox: { x0: 383, y0: 173, x1: 409, y1: 184 } },

        { text: "Net", confidence: 96, bbox: { x0: 314, y0: 195, x1: 340, y1: 206 } },
        { text: "Quantity:", confidence: 90, bbox: { x0: 344, y0: 194, x1: 411, y1: 209 } },
        { text: "5", confidence: 90, bbox: { x0: 416, y0: 195, x1: 424, y1: 206 } },
        { text: "kg", confidence: 96, bbox: { x0: 430, y0: 194, x1: 445, y1: 209 } },

        { text: "Manufactured", confidence: 94, bbox: { x0: 314, y0: 220, x1: 400, y1: 232 } },
        { text: "by", confidence: 95, bbox: { x0: 405, y0: 220, x1: 420, y1: 232 } },
        { text: "ABC", confidence: 93, bbox: { x0: 425, y0: 220, x1: 455, y1: 232 } },
        { text: "Foods", confidence: 92, bbox: { x0: 460, y0: 220, x1: 500, y1: 232 } },
        { text: "Pvt", confidence: 91, bbox: { x0: 505, y0: 220, x1: 530, y1: 232 } },
        { text: "Ltd", confidence: 90, bbox: { x0: 535, y0: 220, x1: 560, y1: 232 } },

        { text: "Consumer", confidence: 94, bbox: { x0: 314, y0: 245, x1: 370, y1: 257 } },
        { text: "Care:", confidence: 93, bbox: { x0: 375, y0: 245, x1: 410, y1: 257 } },
        { text: "1800-123-4567", confidence: 95, bbox: { x0: 415, y0: 245, x1: 510, y1: 257 } },

        { text: "Mfg", confidence: 94, bbox: { x0: 314, y0: 270, x1: 340, y1: 282 } },
        { text: "Date:", confidence: 93, bbox: { x0: 345, y0: 270, x1: 380, y1: 282 } },
        { text: "10/08/2026", confidence: 96, bbox: { x0: 385, y0: 270, x1: 460, y1: 282 } },

        { text: "Best", confidence: 94, bbox: { x0: 314, y0: 295, x1: 345, y1: 307 } },
        { text: "Before:", confidence: 93, bbox: { x0: 350, y0: 295, x1: 405, y1: 307 } },
        { text: "10/08/2027", confidence: 96, bbox: { x0: 410, y0: 295, x1: 485, y1: 307 } }
    ]
};

const result = extractFields(testOCRData);

console.log(JSON.stringify(result, null, 2));
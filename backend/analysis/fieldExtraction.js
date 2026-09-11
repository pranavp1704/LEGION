function normalizeText(text) {
    return String(text || "")
        .replace(/[₹]/g, "Rs")
        .replace(/\s+/g, " ")
        .trim();
}

function calculateFieldConfidence(words) {
    if (!words || words.length === 0) {
        return null;
    }

    const total = words.reduce(
        (sum, word) => sum + Number(word.confidence || 0),
        0
    );

    return Number((total / words.length).toFixed(2));
}

function createBoundingBox(words, imageWidth, imageHeight) {
    if (!words || words.length === 0 || !imageWidth || !imageHeight) {
        return null;
    }

    const validWords = words.filter(
        word => word.bbox && word.bbox.x0 !== undefined
    );

    if (validWords.length === 0) {
        return null;
    }

    const x0 = Math.min(...validWords.map(word => word.bbox.x0));
    const y0 = Math.min(...validWords.map(word => word.bbox.y0));
    const x1 = Math.max(...validWords.map(word => word.bbox.x1));
    const y1 = Math.max(...validWords.map(word => word.bbox.y1));

    return {
        x: Number((x0 / imageWidth).toFixed(4)),
        y: Number((y0 / imageHeight).toFixed(4)),
        width: Number(((x1 - x0) / imageWidth).toFixed(4)),
        height: Number(((y1 - y0) / imageHeight).toFixed(4)),
        is_expected_area: false
    };
}

function findFieldWords(words, fieldName) {
    if (!words || words.length === 0) {
        return [];
    }

    const normalizedWords = words.map(word => ({
        ...word,
        normalized: normalizeText(word.text).toLowerCase()
    }));

    // MRP
    if (fieldName === "mrp") {
        const index = normalizedWords.findIndex(
            word => word.normalized === "mrp:"
        );

        if (index === -1) {
            return [];
        }

        const fieldWords = [normalizedWords[index]];

        for (let i = index + 1; i < normalizedWords.length; i++) {
            const currentText = normalizedWords[i].normalized;

            if (
                /^(rs\.?|₹)$/i.test(currentText) ||
                /^\d+(\.\d+)?$/.test(currentText)
            ) {
                fieldWords.push(normalizedWords[i]);
            } else {
                break;
            }
        }

        return fieldWords;
    }

    // Net Quantity
    if (fieldName === "net_quantity") {
        const index = normalizedWords.findIndex(
            word => word.normalized === "net"
        );

        if (index === -1) {
            return [];
        }

        const fieldWords = [];

        for (let i = index; i < normalizedWords.length; i++) {
            fieldWords.push(normalizedWords[i]);

            if (
                /^(kg|g|mg|l|ml|pcs?|pieces?)$/i.test(
                    normalizedWords[i].normalized
                )
            ) {
                break;
            }
        }

        return fieldWords;
    }

    // Consumer Care
    if (fieldName === "consumer_care") {
        const index = normalizedWords.findIndex(
            word =>
                /^(consumer|customer|toll|contact)$/i.test(
                    word.normalized
                )
        );

        if (index === -1) {
            return [];
        }

        const fieldWords = [];

        for (let i = index; i < normalizedWords.length; i++) {
            const current = normalizedWords[i];

            // Stop when another declaration starts
            if (
                i !== index &&
                /^(mrp:|net|manufactured|packed|imported|mfg|expiry|expires|use|best)$/i.test(
                    current.normalized
                )
            ) {
                break;
            }

            fieldWords.push(current);

            // Stop after the word containing the contact number
            if (/\d/.test(current.text)) {
                break;
            }
        }

        return fieldWords;
    }

    // Manufacturer / Packer / Importer
    if (fieldName === "manufacturer") {
        const index = normalizedWords.findIndex(
            word =>
                /^(manufactured|packed|imported)$/i.test(
                    word.normalized
                )
        );

        if (index === -1) {
            return [];
        }

        const fieldWords = [];

        for (let i = index; i < normalizedWords.length; i++) {
            const current = normalizedWords[i];

            if (
                i !== index &&
                /^(consumer|customer|toll|contact|mrp:|net|mfg|expiry|expires|use|best)$/i.test(
                    current.normalized
                )
            ) {
                break;
            }

            fieldWords.push(current);
        }

        return fieldWords;
    }

    // Manufacturing Date
    if (fieldName === "manufacturing_date") {
        const index = normalizedWords.findIndex(
            word =>
                /^(mfg\.?|manufacturing)$/i.test(
                    word.normalized
                )
        );

        if (index === -1) {
            return [];
        }

        const fieldWords = [];

        for (let i = index; i < normalizedWords.length; i++) {
            const current = normalizedWords[i];

            fieldWords.push(current);

            if (
                /^\d{1,4}[\/-]\d{1,4}[\/-]\d{2,4}$/.test(
                    current.normalized
                ) ||
                /^\d{1,2}[\/-]\d{4}$/.test(
                    current.normalized
                )
            ) {
                break;
            }
        }

        return fieldWords;
    }

    // Expiry / Best Before Date
    if (fieldName === "expiry_date") {
        const index = normalizedWords.findIndex(
            word =>
                /^(expiry|expires|use|best)$/i.test(
                    word.normalized
                )
        );

        if (index === -1) {
            return [];
        }

        const fieldWords = [];

        for (let i = index; i < normalizedWords.length; i++) {
            const current = normalizedWords[i];

            fieldWords.push(current);

            if (
                /^\d{1,4}[\/-]\d{1,4}[\/-]\d{2,4}$/.test(
                    current.normalized
                ) ||
                /^\d{1,2}[\/-]\d{4}$/.test(
                    current.normalized
                )
            ) {
                break;
            }
        }

        return fieldWords;
    }

    return [];
}

function extractFields(ocrData) {
    const fields = {};

    if (!ocrData || !ocrData.text) {
        return fields;
    }

    const text = normalizeText(ocrData.text);
    const words = ocrData.words || [];

    // MRP
    const mrpMatch = text.match(
        /MRP\s*[:\-]?\s*(?:Rs\.?|₹)?\s*([0-9]+(?:\.[0-9]+)?)/i
    );

    if (mrpMatch) {
        const fieldWords = findFieldWords(words, "mrp");

        fields.mrp = {
            extracted_value: `₹${mrpMatch[1]}`,
            confidence: calculateFieldConfidence(fieldWords),
            bounding_box: createBoundingBox(
                fieldWords,
                ocrData.image_width,
                ocrData.image_height
            )
        };
    }

    // Net Quantity
    const quantityMatch = text.match(
        /Net\s*Quantity\s*[:\-]?\s*([0-9]+(?:\.[0-9]+)?)\s*(kg|g|mg|l|ml|pcs?|pieces?)/i
    );

    if (quantityMatch) {
        const fieldWords = findFieldWords(words, "net_quantity");

        fields.net_quantity = {
            extracted_value: `${quantityMatch[1]} ${quantityMatch[2]}`,
            confidence: calculateFieldConfidence(fieldWords),
            bounding_box: createBoundingBox(
                fieldWords,
                ocrData.image_width,
                ocrData.image_height
            )
        };
    }

    // Manufacturer / Packer / Importer
    const manufacturerMatch = text.match(
        /(Manufactured by|Packed by|Imported by)\s*:?\s*(.*?)(?=\s+(Consumer\s*Care|Customer\s*Care|Toll[-\s]*Free|Contact\s*Us|Mfg\.?|Manufacturing|Expiry|Expires|Best\s*Before)\b|$)/i
    );

    if (manufacturerMatch) {
        const manufacturerWords = findFieldWords(
            words,
            "manufacturer"
        );

        fields.manufacturer_packer_importer = {
            extracted_value: manufacturerMatch[0].trim(),
            confidence: calculateFieldConfidence(manufacturerWords),
            bounding_box: createBoundingBox(
                manufacturerWords,
                ocrData.image_width,
                ocrData.image_height
            )
        };
    }

    // Consumer Care
    const consumerCareMatch = text.match(
        /(Consumer\s*Care|Customer\s*Care|Toll[-\s]*Free|Contact\s*Us)\s*:?\s*([A-Za-z0-9+().\-\s]{5,80}?)(?=\s+(Mfg\.?|Manufacturing|Expiry|Expires|Best\s*Before|MRP|Net\s*Quantity)\b|$)/i
    );

    if (consumerCareMatch) {
        const consumerCareWords = findFieldWords(
            words,
            "consumer_care"
        );

        fields.consumer_care = {
            extracted_value: consumerCareMatch[0].trim(),
            confidence: calculateFieldConfidence(consumerCareWords),
            bounding_box: createBoundingBox(
                consumerCareWords,
                ocrData.image_width,
                ocrData.image_height
            )
        };
    }

    // Manufacturing Date
    const manufacturingDateMatch = text.match(
        /(Mfg\.?|Manufacturing)\s*(Date)?\s*:?\s*(\d{1,2}[\/-]\d{1,2}[\/-]\d{2,4}|\d{1,2}[\/-]\d{4}|\d{2,4}[\/-]\d{1,2}[\/-]\d{1,2})/i
    );

    if (manufacturingDateMatch) {
        const dateWords = findFieldWords(
            words,
            "manufacturing_date"
        );

        fields.manufacturing_date = {
            extracted_value: manufacturingDateMatch[0].trim(),
            confidence: calculateFieldConfidence(dateWords),
            bounding_box: createBoundingBox(
                dateWords,
                ocrData.image_width,
                ocrData.image_height
            )
        };
    }

    // Expiry / Best Before Date
    const expiryDateMatch = text.match(
        /(Expiry|Expires|Use\s*Before|Best\s*Before)\s*:?\s*(\d{1,2}[\/-]\d{1,2}[\/-]\d{2,4}|\d{1,2}[\/-]\d{4}|\d{2,4}[\/-]\d{1,2}[\/-]\d{1,2})/i
    );

    if (expiryDateMatch) {
        const expiryWords = findFieldWords(
            words,
            "expiry_date"
        );

        fields.expiry_date = {
            extracted_value: expiryDateMatch[0].trim(),
            confidence: calculateFieldConfidence(expiryWords),
            bounding_box: createBoundingBox(
                expiryWords,
                ocrData.image_width,
                ocrData.image_height
            )
        };
    }

    return fields;
}

module.exports = {
    extractFields,
    calculateFieldConfidence,
    createBoundingBox
};
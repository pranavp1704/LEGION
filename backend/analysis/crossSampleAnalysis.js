function normalizeValue(value) {
    if (value === null || value === undefined) {
        return null;
    }

    // Support actual extracted-field objects.
    if (typeof value === "object") {
        value = value.extracted_value;
    }

    if (value === null || value === undefined) {
        return null;
    }

    let normalized = String(value).trim().toLowerCase();

    normalized = normalized.replace(/₹/g, "");
    normalized = normalized.replace(/rs\.?/g, "");
    normalized = normalized.replace(/\s+/g, "");

    return normalized;
}

function compareField(samples, field) {
    const groups = {};

    for (const sample of samples) {
        const originalValue = sample[field];
        const normalizedValue = normalizeValue(originalValue);

        if (normalizedValue === null || normalizedValue === "") {
            if (!groups.MISSING) {
                groups.MISSING = [];
            }

            groups.MISSING.push(sample.sampleId);
            continue;
        }

        if (!groups[normalizedValue]) {
            groups[normalizedValue] = [];
        }

        groups[normalizedValue].push(sample.sampleId);
    }

    return groups;
}

function analyzeLot(samples, fields, lotId = null) {
    const results = [];

    for (const field of fields) {
        const groups = compareField(samples, field);

        const actualGroups = Object.entries(groups)
            .filter(([value]) => value !== "MISSING")
            .sort((a, b) => b[1].length - a[1].length);

        if (actualGroups.length <= 1) {
            continue;
        }

        const majorityGroup = actualGroups[0];

        const majorityValue = majorityGroup[0];
        const majoritySamples = majorityGroup[1];

        const outliers = [];

        for (let i = 1; i < actualGroups.length; i++) {
            const [value, sampleIds] = actualGroups[i];

            outliers.push({
                value,
                count: sampleIds.length,
                affected_sample_ids: sampleIds
            });
        }

        results.push({
            lot_id: lotId,
            field,
            majority_value: majorityValue,
            majority_count: majoritySamples.length,
            total_sample_count: samples.length,
            outliers
        });
    }

    return results;
}

module.exports = {
    normalizeValue,
    compareField,
    analyzeLot
};
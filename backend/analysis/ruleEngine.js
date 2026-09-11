const { getApplicableFields } = require("./categoryRules");

const REQUIRED_FIELDS = [
    {
        field_name: "mrp",
        description: "MRP declaration was not detected in the inspected images.",
        rule: "Applicable Legal Metrology requirement for declaration of Maximum Retail Price",
        severity: "MEDIUM"
    },
    {
        field_name: "net_quantity",
        description: "Net quantity declaration was not detected in the inspected images.",
        rule: "Applicable Legal Metrology requirement for declaration of net quantity",
        severity: "MEDIUM"
    },
    {
        field_name: "manufacturer_packer_importer",
        description: "Manufacturer, packer or importer declaration was not detected in the inspected images.",
        rule: "Applicable Legal Metrology requirement for manufacturer/packer/importer declaration",
        severity: "MEDIUM"
    },
    {
        field_name: "consumer_care",
        description: "Consumer-care contact information was not detected in the inspected images.",
        rule: "Applicable Legal Metrology requirement for consumer-care contact information",
        severity: "MEDIUM"
    },
    {
        field_name: "manufacturing_date",
        description: "Manufacturing or packing date declaration was not detected in the inspected images.",
        rule: "Applicable Legal Metrology requirement for declaration of manufacturing/packing date",
        severity: "MEDIUM"
    },
    {
        field_name: "expiry_date",
        description: "Expiry or best-before declaration was not detected in the inspected images.",
        rule: "Applicable Legal Metrology requirement for applicable date declaration",
        severity: "MEDIUM"
    }
];

function checkRequiredFields(
    extractedFields,
    evidenceImageId = null,
    category = null
) {
    const findings = [];

    const applicableFields = getApplicableFields(category);

    for (const requirement of REQUIRED_FIELDS) {

        // Skip fields that are not applicable to this category.
        if (!applicableFields.includes(requirement.field_name)) {
            continue;
        }

        const field = extractedFields?.[requirement.field_name];

        if (!field || !field.extracted_value) {
            findings.push({
                finding_type: "MISSING_DECLARATION",
                description: requirement.description,
                applicable_rule: requirement.rule,
                severity: requirement.severity,
                evidence_image_id: evidenceImageId,

                // No fabricated location.
                bounding_box: null,

                status: "POTENTIAL"
            });
        }
    }

    return findings;
}

function runRules(
    extractedFields,
    evidenceImageId = null,
    category = null
) {
    return checkRequiredFields(
        extractedFields,
        evidenceImageId,
        category
    );
}

module.exports = {
    REQUIRED_FIELDS,
    checkRequiredFields,
    runRules
};
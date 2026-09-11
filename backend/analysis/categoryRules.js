const CATEGORY_RULES = {
    packaged_food: [
        "mrp",
        "net_quantity",
        "manufacturer_packer_importer",
        "consumer_care",
        "manufacturing_date",
        "expiry_date"
    ],

    packaged_non_food: [
        "mrp",
        "net_quantity",
        "manufacturer_packer_importer",
        "consumer_care"
    ],

    imported_product: [
        "mrp",
        "net_quantity",
        "manufacturer_packer_importer",
        "consumer_care",
        "expiry_date"
    ],

    general_packaged_commodity: [
        "mrp",
        "net_quantity",
        "manufacturer_packer_importer",
        "consumer_care"
    ]
};

function getApplicableFields(category) {
    if (!category) {
        return CATEGORY_RULES.general_packaged_commodity;
    }

    const normalizedCategory = String(category)
        .trim()
        .toLowerCase()
        .replace(/\s+/g, "_");

    return (
        CATEGORY_RULES[normalizedCategory] ||
        CATEGORY_RULES.general_packaged_commodity
    );
}

module.exports = {
    CATEGORY_RULES,
    getApplicableFields
};
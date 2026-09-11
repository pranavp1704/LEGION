function searchInspections(inspections, filters = {}) {
    return inspections.filter((inspection) => {

        if (
            filters.manufacturer &&
            !inspection.manufacturer
                ?.toLowerCase()
                .includes(filters.manufacturer.toLowerCase())
        ) {
            return false;
        }

        if (
            filters.premises &&
            !inspection.premises
                ?.toLowerCase()
                .includes(filters.premises.toLowerCase())
        ) {
            return false;
        }

        if (
            filters.commodity &&
            !inspection.commodity
                ?.toLowerCase()
                .includes(filters.commodity.toLowerCase())
        ) {
            return false;
        }

        if (
            filters.officer &&
            !inspection.officer_name
                ?.toLowerCase()
                .includes(filters.officer.toLowerCase())
        ) {
            return false;
        }

        if (
            filters.product_category &&
            !inspection.product_category
                ?.toLowerCase()
                .includes(filters.product_category.toLowerCase())
        ) {
            return false;
        }

        if (
            filters.date &&
            inspection.date !== filters.date
        ) {
            return false;
        }

        return true;
    });
}

module.exports = {
    searchInspections
};
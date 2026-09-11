const { searchInspections } = require("./inspectionHistory");

const inspections = [
    {
        inspection_id: 1,
        officer_name: "Officer Arun",
        premises: "Sri Lakshmi Stores",
        manufacturer: "ABC Foods Pvt Ltd",
        commodity: "Packaged Snacks",
        product_category: "Food",
        date: "2026-09-10"
    },
    {
        inspection_id: 2,
        officer_name: "Officer Ravi",
        premises: "Fresh Mart",
        manufacturer: "XYZ Foods Ltd",
        commodity: "Biscuits",
        product_category: "Food",
        date: "2026-09-09"
    },
    {
        inspection_id: 3,
        officer_name: "Officer Arun",
        premises: "Metro Supermarket",
        manufacturer: "ABC Foods Pvt Ltd",
        commodity: "Packaged Snacks",
        product_category: "Food",
        date: "2026-09-08"
    }
];

const results = searchInspections(inspections, {
    manufacturer: "ABC Foods"
});

console.log("LEGION INSPECTION HISTORY SEARCH");
console.log("================================");
console.log(results);
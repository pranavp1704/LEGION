const { generateInspectionSummary } = require("./inspectionSummary");

const mockInspection = {
    samples: [
        {
            sample_id: 1,
            findings: [
                {
                    finding_type: "MRP",
                    status: "CONFIRMED",
                    field_name: "MRP",
                    field_value: "₹35"
                }
            ]
        },
        {
            sample_id: 2,
            findings: [
                {
                    finding_type: "MRP",
                    status: "CONFIRMED",
                    field_name: "MRP",
                    field_value: "₹35"
                }
            ]
        },
        {
            sample_id: 3,
            findings: [
                {
                    finding_type: "MRP",
                    status: "POTENTIAL",
                    field_name: "MRP",
                    field_value: "₹39"
                }
            ]
        }
    ]
};

const summary = generateInspectionSummary(mockInspection);

console.log("LEGION INSPECTION SUMMARY");
console.log("==========================");
console.log(JSON.stringify(summary, null, 2));
const { generatePDFReport } = require("./pdfReport");

const mockInspection = {
    officer_name: "Officer Demo",
    premises: "Demo Retail Store",
    manufacturer: "Demo Foods Pvt. Ltd.",
    commodity: "Packaged Snack",
    product_category: "Food",
    date: "11-09-2026",

    samples: [
        {
            sample_id: 1,
            findings: [
                {
                    finding_type: "MRP",
                    description: "MRP declaration requires verification",
                    applicable_rule: "Packaged Commodities Rules, 2011",
                    confidence_band: "High",
                    status: "CONFIRMED",
                    decision: "Confirm",
                    officer_name: "Officer Demo",
                    decided_at: "11-09-2026 15:30"
                }
            ]
        },
        {
            sample_id: 2,
            findings: [
                {
                    finding_type: "MRP",
                    description: "Potential MRP inconsistency",
                    applicable_rule: "Packaged Commodities Rules, 2011",
                    confidence_band: "Medium",
                    status: "REJECTED",
                    decision: "Reject",
                    officer_name: "Officer Demo",
                    decided_at: "11-09-2026 15:32"
                }
            ]
        },
        {
            sample_id: 3,
            findings: []
        }
    ]
};

generatePDFReport(
    mockInspection,
    "backend/reporting/test-inspection-report.pdf"
);

console.log("PDF generation started.");
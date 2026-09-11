const PDFDocument = require("pdfkit");
const fs = require("fs");

const {
    generateInspectionSummary
} = require("./inspectionSummary");

function generatePDFReport(inspection, outputPath) {
    const doc = new PDFDocument({
        margin: 50,
        size: "A4"
    });

    doc.pipe(fs.createWriteStream(outputPath));

    const summary = generateInspectionSummary(inspection);
    const samples = inspection.samples || [];

    // =========================
    // TITLE
    // =========================

    doc
        .fontSize(24)
        .font("Helvetica-Bold")
        .text("LEGION", {
            align: "center"
        });

    doc
        .fontSize(18)
        .font("Helvetica-Bold")
        .text("Inspection Report", {
            align: "center"
        });

    doc.moveDown(1);

    doc
        .fontSize(10)
        .font("Helvetica")
        .text(
            "AI-assisted field inspection report for officer review",
            {
                align: "center"
            }
        );

    doc.moveDown(1.5);

    // =========================
    // INSPECTION DETAILS
    // =========================

    doc
        .fontSize(15)
        .font("Helvetica-Bold")
        .text("1. Inspection Details");

    doc.moveDown(0.5);

    doc.fontSize(11).font("Helvetica");

    const details = [
        ["Officer", inspection.officer_name],
        ["Premises", inspection.premises],
        ["Manufacturer", inspection.manufacturer],
        ["Commodity", inspection.commodity],
        ["Product Category", inspection.product_category],
        ["Inspection Date", inspection.date]
    ];

    for (const [label, value] of details) {
        doc
            .font("Helvetica-Bold")
            .text(`${label}: `, {
                continued: true
            })
            .font("Helvetica")
            .text(value || "N/A");
    }

    doc.moveDown(1.2);

    // =========================
    // SUMMARY
    // =========================

    doc
        .fontSize(15)
        .font("Helvetica-Bold")
        .text("2. Inspection Summary");

    doc.moveDown(0.6);

    const summaryItems = [
        ["Samples examined", summary.samples_examined],
        ["Potential violations", summary.potential_violations],
        ["Confirmed violations", summary.confirmed_violations],
        ["Dismissed findings", summary.dismissed_findings],
        [
            "Needs manual verification",
            summary.needs_manual_verification
        ]
    ];

    doc.fontSize(11).font("Helvetica");

    for (const [label, value] of summaryItems) {
        doc
            .font("Helvetica-Bold")
            .text(`${label}: `, {
                continued: true
            })
            .font("Helvetica")
            .text(String(value));
    }

    // =========================
    // RECURRING ISSUES
    // =========================

    doc.moveDown(1);

    doc
        .fontSize(15)
        .font("Helvetica-Bold")
        .text("3. Recurring Issues");

    doc.moveDown(0.5);

    if (summary.recurring_issues.length === 0) {
        doc
            .fontSize(11)
            .font("Helvetica")
            .text("No recurring issues identified.");
    } else {
        for (const issue of summary.recurring_issues) {
            doc
                .fontSize(11)
                .font("Helvetica")
                .text(
                    `${issue.finding_type}: ${issue.occurrences} occurrence(s)`
                );
        }
    }

    // =========================
    // CROSS-SAMPLE INCONSISTENCIES
    // =========================

    doc.moveDown(1);

    doc
        .fontSize(15)
        .font("Helvetica-Bold")
        .text("4. Cross-Sample Inconsistencies");

    doc.moveDown(0.5);

    if (summary.cross_sample_inconsistencies.length === 0) {
        doc
            .fontSize(11)
            .font("Helvetica")
            .text("No cross-sample inconsistencies identified.");
    } else {
        for (const inconsistency of summary.cross_sample_inconsistencies) {

            doc
                .fontSize(11)
                .font("Helvetica-Bold")
                .text(`Field: ${inconsistency.field_name}`);

            for (const [value, count] of Object.entries(
                inconsistency.values
            )) {
                doc
                    .fontSize(10)
                    .font("Helvetica")
                    .text(
                        `   ${value} → ${count} sample(s)`
                    );
            }

            doc.moveDown(0.4);
        }
    }

    // =========================
    // FINDINGS
    // =========================

    doc.moveDown(1);

    doc
        .fontSize(15)
        .font("Helvetica-Bold")
        .text("5. Findings");

    doc.moveDown(0.6);

    if (samples.length === 0) {
        doc
            .fontSize(11)
            .font("Helvetica")
            .text("No samples recorded.");
    }

    for (const sample of samples) {

        doc
            .fontSize(12)
            .font("Helvetica-Bold")
            .text(`Sample ${sample.sample_id}`);

        doc.moveDown(0.3);

        const findings = sample.findings || [];

        if (findings.length === 0) {
            doc
                .fontSize(10)
                .font("Helvetica")
                .text("No findings recorded.");

            doc.moveDown(0.7);
            continue;
        }

        for (const finding of findings) {

            doc
                .fontSize(10)
                .font("Helvetica-Bold")
                .text(
                    `Finding Type: `,
                    { continued: true }
                )
                .font("Helvetica")
                .text(
                    finding.finding_type || "N/A"
                );

            doc
                .font("Helvetica-Bold")
                .text(
                    `Description: `,
                    { continued: true }
                )
                .font("Helvetica")
                .text(
                    finding.description || "N/A"
                );

            doc
                .font("Helvetica-Bold")
                .text(
                    `Rule Reference: `,
                    { continued: true }
                )
                .font("Helvetica")
                .text(
                    finding.applicable_rule || "N/A"
                );

            doc
                .font("Helvetica-Bold")
                .text(
                    `Confidence Band: `,
                    { continued: true }
                )
                .font("Helvetica")
                .text(
                    finding.confidence_band || "N/A"
                );

            doc
                .font("Helvetica-Bold")
                .text(
                    `Decision: `,
                    { continued: true }
                )
                .font("Helvetica")
                .text(
                    finding.decision || "N/A"
                );

            doc
                .font("Helvetica-Bold")
                .text(
                    `Officer: `,
                    { continued: true }
                )
                .font("Helvetica")
                .text(
                    finding.officer_name || "N/A"
                );

            doc
                .font("Helvetica-Bold")
                .text(
                    `Decision Time: `,
                    { continued: true }
                )
                .font("Helvetica")
                .text(
                    finding.decided_at || "N/A"
                );

            doc.moveDown(0.8);
        }
    }

    // =========================
    // FOOTER
    // =========================

    doc.moveDown(1);

    doc
        .fontSize(9)
        .font("Helvetica")
        .text(
            "Generated by LEGION — AI-assisted field inspection platform",
            {
                align: "center"
            }
        );

    doc.end();
}

module.exports = {
    generatePDFReport
};
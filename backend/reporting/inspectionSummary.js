function generateInspectionSummary(inspection) {
    const samples = inspection.samples || [];

    let confirmedViolations = 0;
    let dismissedFindings = 0;
    let manualVerification = 0;
    let potentialViolations = 0;

    const issueCounts = {};
    const fieldValues = {};

    for (const sample of samples) {
        const findings = sample.findings || [];

        // Count findings
        for (const finding of findings) {
            const status = finding.status;

            if (status === "CONFIRMED") {
                confirmedViolations++;
            } else if (status === "REJECTED") {
                dismissedFindings++;
            } else if (status === "NEEDS_MANUAL_VERIFICATION") {
                manualVerification++;
            } else if (status === "POTENTIAL") {
                potentialViolations++;
            }

            // Track recurring finding types
            const type = finding.finding_type;

            if (type) {
                issueCounts[type] = (issueCounts[type] || 0) + 1;
            }

            // Track values across samples
            if (finding.field_name && finding.field_value !== undefined) {
                const fieldName = finding.field_name;

                if (!fieldValues[fieldName]) {
                    fieldValues[fieldName] = {};
                }

                const value = String(finding.field_value);

                fieldValues[fieldName][value] =
                    (fieldValues[fieldName][value] || 0) + 1;
            }
        }
    }

    // Find recurring issues
    const recurringIssues = Object.entries(issueCounts)
        .filter(([type, count]) => count > 1)
        .map(([type, count]) => ({
            finding_type: type,
            occurrences: count
        }));

    // Find cross-sample inconsistencies
    const crossSampleInconsistencies = [];

    for (const [fieldName, values] of Object.entries(fieldValues)) {
        const uniqueValues = Object.keys(values);

        if (uniqueValues.length > 1) {
            crossSampleInconsistencies.push({
                field_name: fieldName,
                values: values
            });
        }
    }

    return {
        samples_examined: samples.length,
        potential_violations: potentialViolations,
        confirmed_violations: confirmedViolations,
        dismissed_findings: dismissedFindings,
        needs_manual_verification: manualVerification,
        recurring_issues: recurringIssues,
        cross_sample_inconsistencies: crossSampleInconsistencies
    };
}

module.exports = {
    generateInspectionSummary
};
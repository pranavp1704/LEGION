const VALID_DECISIONS = [
    "CONFIRMED",
    "REJECTED",
    "NEEDS_MANUAL_VERIFICATION"
];

function validateDecision(decision) {
    return VALID_DECISIONS.includes(decision);
}

function createOfficerDecision(
    findingId,
    officerName,
    decision,
    remarks = null
) {
    if (!findingId) {
        throw new Error("findingId is required");
    }

    if (!officerName) {
        throw new Error("officerName is required");
    }

    if (!validateDecision(decision)) {
        throw new Error("Invalid officer decision");
    }

    return {
        finding_id: findingId,
        officer_name: officerName,
        decision,
        remarks
    };
}

function getUpdatedFindingStatus(decision) {
    if (!validateDecision(decision)) {
        throw new Error("Invalid officer decision");
    }

    return decision;
}

module.exports = {
    VALID_DECISIONS,
    validateDecision,
    createOfficerDecision,
    getUpdatedFindingStatus
};
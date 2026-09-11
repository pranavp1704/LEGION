const { runOCR } = require("./ocr");
const { extractFields } = require("./fieldExtraction");
const { runRules } = require("./ruleEngine");
const { analyzeLot } = require("./crossSampleAnalysis");

async function testPipeline() {
    const imagePath = "./backend/analysis/ocr-test.png";

    console.log("STEP 1: Running OCR...");

    const ocrData = await runOCR(imagePath);

    console.log("OCR TEXT:");
    console.log(ocrData.text);

    console.log("\nSTEP 2: Extracting fields...");

    const extractedFields = extractFields(ocrData);

    console.log(JSON.stringify(extractedFields, null, 2));

    console.log("\nSTEP 3: Running category-aware rules...");

    const findings = runRules(
        extractedFields,
        1042,
        "packaged_food"
    );

    console.log("\nFINDINGS:");
    console.log(JSON.stringify(findings, null, 2));

    console.log("\nSTEP 4: Running cross-sample analysis...");

    const samples = [
        {
            sampleId: 1,
            mrp: extractedFields.mrp || null
        },
        {
            sampleId: 2,
            mrp: extractedFields.mrp || null
        },
        {
            sampleId: 3,
            mrp: {
                extracted_value: "₹125",
                confidence: 95,
                bounding_box: null
            }
        },
        {
            sampleId: 4,
            mrp: extractedFields.mrp || null
        }
    ];

    const crossSampleResults = analyzeLot(
        samples,
        ["mrp"],
        2408
    );

    console.log("\nCROSS-SAMPLE RESULTS:");
    console.log(JSON.stringify(crossSampleResults, null, 2));
}

testPipeline().catch(error => {
    console.error("Pipeline test failed:");
    console.error(error.message);
});
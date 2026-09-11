const analysis = require("./crossSampleAnalysis");
const samples = require("./sampleData");

const results = analysis.analyzeLot(samples, ["mrp", "netQuantity"]);

console.log("ROLE 3 CROSS-SAMPLE ANALYSIS");
console.log("============================");
console.log(JSON.stringify(results, null, 2));
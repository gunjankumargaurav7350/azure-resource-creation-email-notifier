const assert = require('assert');
const fs = require('fs');
const path = require('path');
const { extractCreatedResources } = require('../scripts/parse-tf-plan');

const sample = JSON.parse(fs.readFileSync(path.join(__dirname, 'sample-plan.json'), 'utf8'));
const res = extractCreatedResources(sample);
assert.strictEqual(res.length, 2, 'Expected 2 created resources');
assert.strictEqual(res[0].name, 'rg-payments-prod');
assert.strictEqual(res[1].resourceGroup, 'rg-payments-prod');
console.log('[PASS] parse-tf-plan unit tests succeeded.');

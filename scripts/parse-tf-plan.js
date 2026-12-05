#!/usr/bin/env node
const fs = require('fs');

function extractCreatedResources(planJson) {
  const changes = Array.isArray(planJson.resource_changes) ? planJson.resource_changes : [];
  return changes
    .filter((rc) => rc.change && Array.isArray(rc.change.actions) && rc.change.actions.includes('create'))
    .map((rc) => {
      const after = rc.change.after || {};
      return {
        address: rc.address,
        type: rc.type,
        name: after.name || rc.name || 'N/A',
        location: after.location || 'global',
        resourceGroup: after.resource_group_name || 'N/A',
        tags: after.tags || {}
      };
    });
}

if (require.main === module) {
  const file = process.argv[2];
  if (!file) {
    console.error('Usage: node parse-tf-plan.js <tfplan.json>');
    process.exit(1);
  }
  const data = JSON.parse(fs.readFileSync(file, 'utf8'));
  const created = extractCreatedResources(data);
  console.log(JSON.stringify({ count: created.length, created }, null, 2));
}

module.exports = { extractCreatedResources };

#!/usr/bin/env node
require('dotenv').config({
  path: require('path').join(__dirname, '..', '.env'),
  quiet: true,
});

const {
  GetBucketLifecycleConfigurationCommand,
  PutBucketLifecycleConfigurationCommand,
} = require('@aws-sdk/client-s3');
const { getR2Config, getR2Client, isR2Enabled } = require('../r2');

const RULE_ID = 'cleanboost-demo-retention';

async function main() {
  const config = getR2Config();
  if (!isR2Enabled(config)) {
    console.error('R2 is not configured. Set R2_ACCESS_KEY_ID, R2_SECRET_ACCESS_KEY, R2_BUCKET and R2_ACCOUNT_ID/R2_ENDPOINT.');
    process.exit(1);
  }

  const days = Number(process.argv[2] || process.env.R2_RETENTION_DAYS || 7);
  if (!Number.isFinite(days) || days < 1) {
    console.error('Retention days must be a positive number, e.g. `npm run r2:lifecycle -- 7`');
    process.exit(1);
  }

  const client = getR2Client(config);
  let existingRules = [];
  try {
    const current = await client.send(
      new GetBucketLifecycleConfigurationCommand({ Bucket: config.bucket }),
    );
    existingRules = Array.isArray(current.Rules) ? current.Rules : [];
  } catch (error) {
    const status = error && error.$metadata && error.$metadata.httpStatusCode;
    const name = error && error.name;
    if (name !== 'NoSuchLifecycleConfiguration' && name !== 'NoSuchKey' && status !== 404) {
      throw error;
    }
  }

  const rule = {
    ID: RULE_ID,
    Status: 'Enabled',
    Filter: { Prefix: `${config.prefix}/` },
    Expiration: { Days: Math.floor(days) },
  };
  const rules = existingRules.filter((item) => item.ID !== RULE_ID).concat(rule);

  await client.send(
    new PutBucketLifecycleConfigurationCommand({
      Bucket: config.bucket,
      LifecycleConfiguration: { Rules: rules },
    }),
  );

  console.log(`[r2] Lifecycle rule "${RULE_ID}" set: delete ${config.prefix}/ objects after ${Math.floor(days)} day(s) in bucket "${config.bucket}"`);
  console.log('[r2] Rule replaces the full lifecycle configuration; other existing rules were preserved.');
}

main().catch((error) => {
  console.error('[r2] Failed to configure lifecycle:', error);
  process.exit(1);
});

const { gzipSync, gunzipSync } = require('zlib');
const {
  getR2Config,
  isR2Enabled,
  makeStateKey,
  putR2Object,
  getR2ObjectBytes,
} = require('./r2');

// State thiết bị (SMS, danh bạ, GPS, lịch sử, URL media...) nằm trong RAM của
// Render free nên sẽ mất khi cold start/redeploy. Hàm này lưu toàn bộ state
// thành một object gzip trên R2 để lần khởi động sau khôi phục lại.
async function loadDevicesState(config = getR2Config()) {
  if (!isR2Enabled(config)) return null;
  const bytes = await getR2ObjectBytes({ key: makeStateKey(config), config });
  if (!bytes || bytes.length === 0) return null;

  const parsed = JSON.parse(gunzipSync(bytes).toString('utf8'));
  if (!parsed || !Array.isArray(parsed.devices)) {
    throw new Error('Invalid devices state payload');
  }
  return parsed;
}

async function saveDevicesState({ stateId, devices, config = getR2Config() }) {
  if (!isR2Enabled(config)) return false;
  const json = JSON.stringify({
    stateId,
    savedAt: new Date().toISOString(),
    devices,
  });
  const body = gzipSync(Buffer.from(json, 'utf8'));
  await putR2Object({
    key: makeStateKey(config),
    body,
    contentType: 'application/gzip',
    config,
  });
  return true;
}

module.exports = { loadDevicesState, saveDevicesState };

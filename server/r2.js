const {
  S3Client,
  PutObjectCommand,
  GetObjectCommand,
} = require('@aws-sdk/client-s3');
const { getSignedUrl } = require('@aws-sdk/s3-request-presigner');

const DEFAULT_MAX_VIDEO_BYTES = 200 * 1024 * 1024;

// Mọi loại media đều nằm trên R2 theo convention:
//   <R2_PREFIX>/<kind>/<deviceId>/<objectId><ext>
const MEDIA_KINDS = {
  videos: { ext: '.mp4', contentType: 'video/mp4' },
  thumbs: { ext: '.jpg', contentType: 'image/jpeg' },
  selfies: { ext: '.jpg', contentType: 'image/jpeg' },
  screens: { ext: '.png', contentType: 'image/png' },
};

function readEnv(name, fallback = '') {
  const raw = process.env[name];
  return typeof raw === 'string' && raw.trim() ? raw.trim() : fallback;
}

function toPositiveInt(value, fallback) {
  const parsed = Number(value);
  return Number.isFinite(parsed) && parsed > 0 ? Math.floor(parsed) : fallback;
}

function getR2Config() {
  const accountId = readEnv('R2_ACCOUNT_ID');
  const accessKeyId = readEnv('R2_ACCESS_KEY_ID');
  const secretAccessKey = readEnv('R2_SECRET_ACCESS_KEY');
  const bucket = readEnv('R2_BUCKET');
  const prefix = readEnv('R2_PREFIX', 'cleanboost').replace(/^\/+|\/+$/g, '') || 'cleanboost';

  return {
    accountId,
    accessKeyId,
    secretAccessKey,
    bucket,
    prefix,
    endpoint:
      readEnv('R2_ENDPOINT') ||
      (accountId ? `https://${accountId}.r2.cloudflarestorage.com` : ''),
    publicUrl: readEnv('R2_PUBLIC_URL').replace(/\/+$/g, ''),
    maxVideoBytes: toPositiveInt(
      readEnv('MAX_VIDEO_BYTES'),
      DEFAULT_MAX_VIDEO_BYTES,
    ),
    putTtlSeconds: Math.min(
      toPositiveInt(readEnv('R2_PUT_TTL_SECONDS'), 3600),
      604800,
    ),
    getTtlSeconds: Math.min(
      toPositiveInt(readEnv('R2_GET_TTL_SECONDS'), 3600),
      604800,
    ),
  };
}

function isR2Enabled(config = getR2Config()) {
  return Boolean(
    config.accessKeyId &&
      config.secretAccessKey &&
      config.bucket &&
      config.endpoint,
  );
}

let cachedClient = null;
let cachedClientSignature = '';

function getR2Client(config = getR2Config()) {
  if (!isR2Enabled(config)) {
    throw new Error('R2 is not configured');
  }

  const signature = [
    config.endpoint,
    config.accessKeyId,
    config.secretAccessKey,
  ].join('|');
  if (!cachedClient || cachedClientSignature !== signature) {
    cachedClient = new S3Client({
      region: 'auto',
      endpoint: config.endpoint,
      credentials: {
        accessKeyId: config.accessKeyId,
        secretAccessKey: config.secretAccessKey,
      },
      // Since @aws-sdk/client-s3 3.729 the SDK bakes a checksum of the empty
      // request body into presigned PUT URLs. That checksum never matches the
      // real upload, so only compute checksums when the operation requires it.
      requestChecksumCalculation: 'WHEN_REQUIRED',
      responseChecksumValidation: 'WHEN_REQUIRED',
    });
    // R2 rejects some SDK flexible-checksum headers that the SDK marks as
    // required (e.g. PutBucketLifecycleConfiguration). Strip them just before
    // signing so requests are R2-compatible.
    cachedClient.middlewareStack.addRelativeTo(
      (next) => async (args) => {
        const request = args && args.request;
        if (request && request.headers) {
          for (const name of Object.keys(request.headers)) {
            const lower = name.toLowerCase();
            if (
              lower === 'x-amz-sdk-checksum-algorithm' ||
              lower === 'x-amz-trailer' ||
              lower.startsWith('x-amz-checksum-')
            ) {
              delete request.headers[name];
            }
          }
        }
        return next(args);
      },
      {
        name: 'stripR2UnsupportedChecksumHeaders',
        relation: 'before',
        toMiddleware: 'httpSigningMiddleware',
      },
    );
    cachedClientSignature = signature;
  }

  return cachedClient;
}

function sanitizeSegment(value) {
  const cleaned = String(value == null ? '' : value)
    .replace(/[^a-zA-Z0-9._-]/g, '_')
    .replace(/\.{2,}/g, '.')
    .slice(0, 160);
  return cleaned || 'unknown';
}

function getMediaKind(kind) {
  if (!Object.prototype.hasOwnProperty.call(MEDIA_KINDS, kind)) {
    throw new Error(`Unknown media kind: ${kind}`);
  }
  return MEDIA_KINDS[kind];
}

function makeMediaKey(kind, deviceId, objectId, config = getR2Config()) {
  const spec = getMediaKind(kind);
  return `${config.prefix}/${kind}/${sanitizeSegment(deviceId)}/${sanitizeSegment(objectId)}${spec.ext}`;
}

function makeVideoKey(deviceId, assetId, config = getR2Config()) {
  return makeMediaKey('videos', deviceId, assetId, config);
}

function makeStateKey(config = getR2Config()) {
  return `${config.prefix}/state/devices.json.gz`;
}

function encodeKeyPath(key) {
  return key.split('/').map(encodeURIComponent).join('/');
}

function publicObjectUrl(key, config = getR2Config()) {
  if (!config.publicUrl) return '';
  return `${config.publicUrl}/${encodeKeyPath(key)}`;
}

function mediaUrlFor(kind, deviceId, objectId, config = getR2Config()) {
  const key = makeMediaKey(kind, deviceId, objectId, config);
  const publicUrl = publicObjectUrl(key, config);
  if (publicUrl) return publicUrl;
  return `/api/media/${kind}/${encodeURIComponent(deviceId)}/${encodeURIComponent(objectId)}`;
}

function assertVideoContentType(value) {
  const contentType = String(value || 'video/mp4').trim().toLowerCase();
  if (!contentType.startsWith('video/')) {
    return 'video/mp4';
  }
  return contentType;
}

async function presignVideoPut({
  deviceId,
  assetId,
  contentType = 'video/mp4',
  config = getR2Config(),
}) {
  const key = makeVideoKey(deviceId, assetId, config);
  const safeContentType = assertVideoContentType(contentType);
  const uploadUrl = await getSignedUrl(
    getR2Client(config),
    new PutObjectCommand({
      Bucket: config.bucket,
      Key: key,
      ContentType: safeContentType,
    }),
    {
      expiresIn: config.putTtlSeconds,
      // Some SDK versions only sign `host` by default. Sign content-type too
      // so the upload is restricted to the declared video type.
      signableHeaders: new Set(['content-type']),
    },
  );

  return {
    key,
    uploadUrl,
    expiresIn: config.putTtlSeconds,
    headers: { 'Content-Type': safeContentType },
  };
}

async function presignMediaGet(key, config = getR2Config()) {
  return getSignedUrl(
    getR2Client(config),
    new GetObjectCommand({
      Bucket: config.bucket,
      Key: key,
    }),
    { expiresIn: config.getTtlSeconds },
  );
}

// Upload base64 lên R2 và trả về object key.
// Dùng cho thumb ảnh, selfie, screen capture, và video legacy.
async function putMediaBase64({
  kind,
  deviceId,
  objectId,
  base64,
  contentType,
  config = getR2Config(),
}) {
  const spec = getMediaKind(kind);
  const body = Buffer.from(String(base64 || ''), 'base64');
  if (body.length === 0) {
    throw new Error('Empty media payload');
  }
  const key = makeMediaKey(kind, deviceId, objectId, config);
  await getR2Client(config).send(
    new PutObjectCommand({
      Bucket: config.bucket,
      Key: key,
      Body: body,
      ContentLength: body.length,
      ContentType: contentType || spec.contentType,
    }),
  );
  return key;
}

async function putR2Object({
  key,
  body,
  contentType = 'application/octet-stream',
  config = getR2Config(),
}) {
  if (!isR2Enabled(config)) {
    throw new Error('R2 is not configured');
  }
  await getR2Client(config).send(
    new PutObjectCommand({
      Bucket: config.bucket,
      Key: key,
      Body: body,
      ContentLength: body.length,
      ContentType: contentType,
    }),
  );
}

async function getR2ObjectBytes({ key, config = getR2Config() }) {
  if (!isR2Enabled(config)) {
    throw new Error('R2 is not configured');
  }
  try {
    const result = await getR2Client(config).send(
      new GetObjectCommand({
        Bucket: config.bucket,
        Key: key,
      }),
    );
    const body = result.Body;
    if (!body) return null;
    if (typeof body.transformToByteArray === 'function') {
      return Buffer.from(await body.transformToByteArray());
    }
    const chunks = [];
    for await (const chunk of body) {
      chunks.push(Buffer.from(chunk));
    }
    return Buffer.concat(chunks);
  } catch (error) {
    if (
      error &&
      (error.name === 'NoSuchKey' ||
        (error.$metadata && error.$metadata.httpStatusCode === 404))
    ) {
      return null;
    }
    throw error;
  }
}

module.exports = {
  DEFAULT_MAX_VIDEO_BYTES,
  MEDIA_KINDS,
  getR2Config,
  isR2Enabled,
  getR2Client,
  makeMediaKey,
  makeVideoKey,
  makeStateKey,
  publicObjectUrl,
  mediaUrlFor,
  presignVideoPut,
  presignMediaGet,
  putMediaBase64,
  putR2Object,
  getR2ObjectBytes,
};

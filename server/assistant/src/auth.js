import { createRemoteJWKSet, jwtVerify } from 'jose';

const keys = createRemoteJWKSet(new URL(
  'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com'
));

export async function verifyFirebase(request, projectId) {
  const token = request.headers.get('Authorization')?.match(/^Bearer ([^ ]+)$/i)?.[1];
  if (!token || token.length > 8192 || !projectId) throw Error('UNAUTHORIZED');
  const { payload } = await jwtVerify(token, keys, {
    algorithms: ['RS256'], issuer: 'https://securetoken.google.com/' + projectId,
    audience: projectId, requiredClaims: ['sub','iat','exp','auth_time'],
  });
  const now = Math.floor(Date.now()/1000);
  if (typeof payload.sub !== 'string' || !payload.sub || payload.sub.length > 128 ||
      typeof payload.iat !== 'number' || payload.iat > now + 30 ||
      typeof payload.auth_time !== 'number' || payload.auth_time > now + 30) throw Error('UNAUTHORIZED');
  return payload.sub;
}

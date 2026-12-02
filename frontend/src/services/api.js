const CONFIGURED_API_URL =
  typeof import.meta !== 'undefined' && import.meta.env && import.meta.env.VITE_API_URL
    ? String(import.meta.env.VITE_API_URL).replace(/\/+$/, '')
    : '';

function resolveApiBaseUrl() {
  if (CONFIGURED_API_URL) return CONFIGURED_API_URL;
  if (
    typeof window !== 'undefined' &&
    window.location &&
    (window.location.hostname === 'localhost' || window.location.hostname === '127.0.0.1')
  ) {
    return 'http://127.0.0.1:8000';
  }
  return '';
}

export async function apiRequest(endpoint, options = {}) {
  const baseUrl = resolveApiBaseUrl();
  if (!baseUrl) {
    throw new Error('API_OFFLINE');
  }

  const timeoutMs = CONFIGURED_API_URL ? 20000 : 2500;
  const controller = typeof AbortController !== 'undefined' ? new AbortController() : null;
  const timeoutId = controller ? setTimeout(() => controller.abort(), timeoutMs) : null;

  try {
    const response = await fetch(`${baseUrl}${endpoint}`, {
      credentials: 'include',
      signal: controller ? controller.signal : undefined,
      headers: {
        'Content-Type': 'application/json',
        ...(options.headers || {}),
      },
      ...options,
    });
    const payload = await response.json().catch(() => ({}));
    if (!response.ok) {
      const err = new Error(payload.message || `Erro HTTP ${response.status}`);
      err.status = response.status;
      err.code = payload.error || 'HTTP_ERROR';
      err.payload = payload;
      throw err;
    }
    return payload;
  } finally {
    if (timeoutId) clearTimeout(timeoutId);
  }
}

export async function loginInstitutionalApi({ email, password, expectedRole }) {
  return apiRequest('/api/v1/auth/login', {
    method: 'POST',
    body: JSON.stringify({
      email,
      password,
      expected_role: expectedRole === 'teacher' ? 'TEACHER' : 'STUDENT',
    }),
  });
}

export async function registerInstitutionalApi({ email, password, confirmPassword, role }) {
  return apiRequest('/api/v1/auth/institutional-register', {
    method: 'POST',
    body: JSON.stringify({
      email,
      password,
      confirm_password: confirmPassword,
      role: role === 'teacher' ? 'TEACHER' : 'STUDENT',
    }),
  });
}

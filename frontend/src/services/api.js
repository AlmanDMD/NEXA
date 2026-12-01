const API_BASE_URL =
  (typeof import.meta !== 'undefined' && import.meta.env && import.meta.env.VITE_API_URL) ||
  'http://127.0.0.1:8000';

export async function apiRequest(endpoint, options = {}) {
  const response = await fetch(`${API_BASE_URL}${endpoint}`, {
    credentials: 'include',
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

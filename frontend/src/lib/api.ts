interface HealthResponse {
  status: string
}

const baseUrl = import.meta.env.VITE_API_BASE_URL || '/api'

async function request<T>(path: string): Promise<T> {
  const response = await fetch(`${baseUrl}${path}`)
  if (!response.ok) {
    throw new Error(`API request failed with status ${response.status}`)
  }
  return response.json() as Promise<T>
}

export const api = {
  health: () => request<HealthResponse>('/health'),
  ready: () => request<HealthResponse>('/ready'),
  me: () => request<{ username: string }>('/auth/me'),
  login: (username: string, password: string) => mutate<{ status: string }>('/auth/login', 'POST', { username, password }),
  setup: (username: string, password: string) => mutate<{ status: string }>('/auth/setup', 'POST', { username, password }),
  logout: () => mutate<{ status: string }>('/auth/logout', 'POST', {}),
  lookup: (name: string) => request<{ items: Record<string, unknown>[] }>(`/master/${name}`),
  createLookup: (name: string, values: Record<string, unknown>) => mutate<{ id: string }>(`/master/${name}`, 'POST', values),
  updateLookup: (name: string, id: string, values: Record<string, unknown>) => mutate<{ id: string }>(`/master/${name}/${id}`, 'PUT', values),
  deleteLookup: (name: string, id: string) => mutate<void>(`/master/${name}/${id}`, 'DELETE', undefined),
}

async function mutate<T>(path: string, method: string, body?: Record<string, unknown>): Promise<T> {
  const response = await fetch(`${baseUrl}${path}`, {
    method,
    headers: body ? { 'Content-Type': 'application/json' } : undefined,
    body: body ? JSON.stringify(body) : undefined,
  })
  if (!response.ok) {
    let message = `Request failed with status ${response.status}`
    try {
      const error = await response.json() as { error?: string }
      if (error.error) message = error.error
    } catch {}
    throw new Error(message)
  }
  if (response.status === 204) return undefined as T
  return response.json() as Promise<T>
}

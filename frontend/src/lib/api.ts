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
}

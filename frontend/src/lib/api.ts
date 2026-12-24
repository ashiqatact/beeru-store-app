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
  dashboard: () => request<Record<string, unknown>>('/dashboard'),
  me: () => request<{ username: string; permissions: string[] }>('/auth/me'),
  login: (username: string, password: string) => mutate<{ status: string }>('/auth/login', 'POST', { username, password }),
  setup: (username: string, password: string) => mutate<{ status: string }>('/auth/setup', 'POST', { username, password }),
  logout: () => mutate<{ status: string }>('/auth/logout', 'POST', {}),
  lookup: (name: string) => request<{ items: Record<string, unknown>[] }>(`/master/${name}`),
  createLookup: (name: string, values: Record<string, unknown>) => mutate<{ id: string }>(`/master/${name}`, 'POST', values),
  updateLookup: (name: string, id: string, values: Record<string, unknown>) => mutate<{ id: string }>(`/master/${name}/${id}`, 'PUT', values),
  deleteLookup: (name: string, id: string) => mutate<void>(`/master/${name}/${id}`, 'DELETE', undefined),
  devices: () => request<{ items: Record<string, unknown>[] }>('/inventory/devices'),
  createDevice: (values: Record<string, unknown>) => mutate<{ id: string }>('/inventory/devices', 'POST', values),
  consumables: () => request<{ items: Record<string, unknown>[] }>('/inventory/consumables'),
  batches: (storeId = '') => request<{ items: Record<string, unknown>[] }>(`/inventory/batches${storeId ? `?store_id=${encodeURIComponent(storeId)}` : ''}`),
  openingStock: (values: Record<string, unknown>) => mutate<{ product_id: string }>('/inventory/consumables', 'POST', values),
  models: () => request<{ items: Record<string, unknown>[] }>('/inventory/models'),
  createModel: (values: Record<string, unknown>) => mutate<{ id: string }>('/inventory/models', 'POST', values),
  issue: (values: Record<string, unknown>) => mutate<{ transaction_id: string }>('/inventory/issues', 'POST', values),
  transfer: (values: Record<string, unknown>) => mutate<{ transaction_id: string }>('/inventory/transfers', 'POST', values),
  returnStock: (values: Record<string, unknown>) => mutate<{ transaction_id: string }>('/inventory/returns', 'POST', values),
  adjustStock: (values: Record<string, unknown>) => mutate<{ transaction_id: string }>('/inventory/adjustments', 'POST', values),
  moveDevices: (values: Record<string, unknown>) => mutate<{ transaction_id: string }>('/inventory/device-movements', 'POST', values),
  disposeDevice: (values: Record<string, unknown>) => mutate<{ transaction_id: string }>('/inventory/disposals', 'POST', values),
  verifications: () => request<{ items: Record<string, unknown>[] }>('/inventory/verifications'),
  startVerification: (values: Record<string, unknown>) => mutate<{ id: string }>('/inventory/verifications', 'POST', values),
  verificationLines: (id: string) => request<{ items: Record<string, unknown>[] }>(`/inventory/verifications/${id}/lines`),
  updateVerification: (id: string, lines: Record<string, unknown>[]) => mutate<{ status: string }>(`/inventory/verifications/${id}/lines`, 'PUT', { lines }),
  approveVerification: (id: string) => mutate<{ status: string }>(`/inventory/verifications/${id}/approve`, 'POST', {}),
  requests: () => request<{ items: Record<string, unknown>[] }>('/procurement/requests'),
  createRequest: (values: Record<string, unknown>) => mutate<{ id: string; request_number: string }>('/procurement/requests', 'POST', values),
  requestAction: (id: string, action: string) => mutate<{ status: string }>(`/procurement/requests/${id}/${action}`, 'POST', {}),
  orders: () => request<{ items: Record<string, unknown>[] }>('/procurement/orders'),
  createOrder: (values: Record<string, unknown>) => mutate<{ id: string; po_number: string }>('/procurement/orders', 'POST', values),
  orderItems: (id: string) => request<{ items: Record<string, unknown>[] }>(`/procurement/order-items?order_id=${encodeURIComponent(id)}`),
  receive: (values: Record<string, unknown>) => mutate<{ receipt_number: string }>('/procurement/receipts', 'POST', values),
  transactions: (query = '') => request<{ items: Record<string, unknown>[] }>(`/reports/transactions${query}`),
  stockReport: () => request<{ items: Record<string, unknown>[] }>('/reports/stock'),
  users: () => request<{ items: Record<string, unknown>[] }>('/admin/users'),
  createUser: (values: Record<string, unknown>) => mutate<{ id: string }>('/admin/users', 'POST', values),
  updateUser: (id: string, active: boolean) => mutate<{ active: boolean }>(`/admin/users/${id}`, 'PUT', { active }),
  roles: () => request<{ items: Record<string, unknown>[] }>('/admin/roles'),
  audit: () => request<{ items: Record<string, unknown>[] }>('/admin/audit'),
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

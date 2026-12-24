<script lang="ts">
  import { onMount } from 'svelte'
  import { api } from './lib/api'
  import DataTable from './lib/DataTable.svelte'

  type Row = Record<string, unknown>
  type FormValue = string | number | boolean
  type ProcurementLine = { item: string; quantity: string; unitPrice: string }
  type ReceiptLine = { quantity: string; serials: string }

  const modules = [
    { id: 'dashboard', label: 'Dashboard', icon: '◫' },
    { id: 'master', label: 'Master data', icon: '▦' },
    { id: 'inventory', label: 'Inventory', icon: '▣' },
    { id: 'transactions', label: 'Transactions', icon: '⇄' },
    { id: 'procurement', label: 'Procurement', icon: '▤' },
    { id: 'verification', label: 'Stock verification', icon: '✓' },
    { id: 'reports', label: 'Reports', icon: '▥' },
    { id: 'administration', label: 'Administration', icon: '⚙' },
  ]
  const lookups = [
    { key: 'buildings', label: 'Buildings' },
    { key: 'stores', label: 'Stores' },
    { key: 'departments', label: 'Departments' },
    { key: 'sections', label: 'Sections' },
    { key: 'categories', label: 'Categories' },
    { key: 'employees', label: 'Employees' },
    { key: 'vendors', label: 'Vendors' },
    { key: 'manufacturers', label: 'Manufacturers' },
    { key: 'device-types', label: 'Device types' },
    { key: 'conditions', label: 'Conditions' },
    { key: 'device-statuses', label: 'Device statuses' },
    { key: 'movement-types', label: 'Movement types' },
    { key: 'transaction-purposes', label: 'Transaction purposes' },
  ]
  const masterFields: Record<string, { key: string; label: string; type?: string }[]> = {
    buildings: [{ key: 'name_en', label: 'Name' }, { key: 'name_ar', label: 'Arabic name' }, { key: 'location', label: 'Location' }],
    stores: [{ key: 'name_en', label: 'Store name' }, { key: 'name_ar', label: 'Arabic name' }, { key: 'code', label: 'Code' }, { key: 'building_id', label: 'Building', type: 'building' }],
    departments: [{ key: 'name_en', label: 'Department name' }, { key: 'name_ar', label: 'Arabic name' }, { key: 'code', label: 'Code' }],
    sections: [{ key: 'name_en', label: 'Section name' }, { key: 'name_ar', label: 'Arabic name' }, { key: 'code', label: 'Code' }, { key: 'department_id', label: 'Department', type: 'department' }],
    categories: [{ key: 'name_en', label: 'Category name' }, { key: 'name_ar', label: 'Arabic name' }, { key: 'code', label: 'Code' }],
    employees: [
      { key: 'name_en', label: 'English name' }, { key: 'name_ar', label: 'Arabic name' },
      { key: 'job_number', label: 'Job number' }, { key: 'identification_number', label: 'ID number' },
      { key: 'job_title', label: 'Job title' }, { key: 'telephone', label: 'Telephone' },
      { key: 'mobile', label: 'Mobile' }, { key: 'email', label: 'Email' },
    ],
    vendors: [{ key: 'name_en', label: 'Vendor name' }, { key: 'name_ar', label: 'Arabic name' }, { key: 'contact_person', label: 'Contact person' }, { key: 'telephone', label: 'Telephone' }, { key: 'email', label: 'Email' }, { key: 'address', label: 'Address' }],
    manufacturers: [{ key: 'name', label: 'Manufacturer name' }, { key: 'name_ar', label: 'Arabic name' }],
    'device-types': [{ key: 'name_en', label: 'Type name' }, { key: 'name_ar', label: 'Arabic name' }, { key: 'code', label: 'Code' }, { key: 'is_consumable', label: 'Is consumable', type: 'boolean' }],
    conditions: [{ key: 'name_en', label: 'Condition' }, { key: 'name_ar', label: 'Arabic name' }, { key: 'code', label: 'Code' }],
    'device-statuses': [{ key: 'name_en', label: 'Status' }, { key: 'name_ar', label: 'Arabic name' }, { key: 'code', label: 'Code' }],
    'movement-types': [{ key: 'name_en', label: 'Movement type' }, { key: 'name_ar', label: 'Arabic name' }, { key: 'code', label: 'Code' }],
    'transaction-purposes': [{ key: 'name_en', label: 'Purpose' }, { key: 'name_ar', label: 'Arabic name' }, { key: 'code', label: 'Code' }, { key: 'description', label: 'Description' }],
  }

  let authenticated = $state(false)
  let username = $state('')
  let permissions = $state<string[]>([])
  let password = $state('')
  let setupMode = $state(false)
  let authMessage = $state('')
  let activeModule = $state('dashboard')
  let activeTab = $state('')
  let darkMode = $state(false)
  let busy = $state(false)
  let notice = $state('')
  let dashboard = $state<Row>({})
  const monthlyActivity = $derived((dashboard.monthly_activity as Row[] | undefined) ?? [])
  const maxActivity = $derived(Math.max(1, ...monthlyActivity.map((item) => Math.max(Number(item.issues ?? 0), Number(item.receipts ?? 0)))))
  let rows = $state<Row[]>([])
  let masterRows = $state<Row[]>([])
  let selectedLookup = $state('buildings')
  let editingMasterId = $state('')
  let formValues = $state<Record<string, FormValue>>({})
  let inventoryTab = $state('devices')
  let procurementTab = $state('requests')
  let transactionTab = $state('issue')
  let reportTab = $state('stock')
  let stores = $state<Row[]>([])
  let employees = $state<Row[]>([])
  let products = $state<Row[]>([])
  let models = $state<Row[]>([])
  let vendors = $state<Row[]>([])
  let referenceRows = $state<Record<string, Row[]>>({})
  let deviceOptions = $state<Row[]>([])
  let adminRoles = $state<Row[]>([])
  let batches = $state<Row[]>([])
  let orders = $state<Row[]>([])
  let approvedRequests = $state<Row[]>([])
  let orderItems = $state<Row[]>([])
  let receiptLines = $state<ReceiptLine[]>([])
  let verificationLines = $state<Row[]>([])
  let verificationId = $state('')
  let selectedStore = $state('')
  let selectedBatch = $state('')
  let selectedEmployee = $state('')
  let requestLines = $state<ProcurementLine[]>([{ item: '', quantity: '1', unitPrice: '0' }])
  let orderLines = $state<ProcurementLine[]>([{ item: '', quantity: '1', unitPrice: '0' }])
  let selectedVendor = $state('')
  let selectedRequestID = $state('')
  let selectedOrder = $state('')
  let quantity = $state('1')
  let themeReady = $state(false)
  const visibleModules = $derived(modules.filter((module) => canAccessModule(module.id)))

  onMount(async () => {
    darkMode = localStorage.getItem('bru-theme') === 'dark'
    applyTheme()
    themeReady = true
    try {
      const me = await api.me()
      authenticated = true
      username = me.username
      permissions = me.permissions
      await initializeWorkspace()
    } catch {
      authenticated = false
    }
  })

  function applyTheme() {
    document.documentElement.dataset.theme = darkMode ? 'dark' : 'light'
  }

  function toggleTheme() {
    darkMode = !darkMode
    localStorage.setItem('bru-theme', darkMode ? 'dark' : 'light')
    applyTheme()
  }

  async function login() {
    authMessage = ''
    try {
      if (setupMode) await api.setup(username, password)
      await api.login(username, password)
      const me = await api.me()
      authenticated = true
      permissions = me.permissions
      password = ''
      await initializeWorkspace()
    } catch (error) {
      authMessage = error instanceof Error ? error.message : 'Authentication failed'
    }
  }

  async function logout() {
    await api.logout()
    authenticated = false
    rows = []
  }

  function hasPermission(code: string): boolean {
    return permissions.includes(code)
  }

  function canAccessModule(module: string): boolean {
    if (module === 'dashboard' || module === 'inventory' || module === 'transactions' || module === 'reports' || module === 'verification') return hasPermission('inventory.read')
    if (module === 'master') return hasPermission('master.read')
    if (module === 'procurement') return hasPermission('procurement.read')
    if (module === 'administration') return hasPermission('users.manage') || hasPermission('audit.read')
    return false
  }

  async function initializeWorkspace() {
    if (hasPermission('master.read')) await loadSharedData()
    const firstModule = modules.find((module) => canAccessModule(module.id))
    if (firstModule) await showModule(firstModule.id)
  }

  async function loadSharedData() {
    const [storeResult, employeeResult, productResult, modelResult, vendorResult, ...lookupResults] = await Promise.all([
      api.lookup('stores'), api.lookup('employees'), api.consumables(), api.models(), api.lookup('vendors'),
      ...lookups.map((lookup) => api.lookup(lookup.key)),
    ])
    stores = storeResult.items
    employees = employeeResult.items
    products = productResult.items
    models = modelResult.items
    vendors = vendorResult.items
    referenceRows = Object.fromEntries(lookups.map((lookup, index) => [lookup.key, lookupResults[index].items]))
    if (!selectedStore && stores.length) selectedStore = String(stores[0].id)
  }

  async function showModule(module: string) {
    if (!canAccessModule(module)) {
      notice = 'Your account does not have access to this section.'
      return
    }
    activeModule = module
    activeTab = ''
    notice = ''
    rows = []
    if (module === 'dashboard') {
      try { dashboard = await api.dashboard() } catch (error) { showError(error) }
    } else if (module === 'master') {
      await loadMaster()
    } else if (module === 'inventory') {
      await loadInventory()
    } else if (module === 'procurement') {
      await loadProcurement()
    } else if (module === 'verification') {
      await loadVerifications()
    } else if (module === 'reports') {
      await loadReport()
    } else if (module === 'transactions') {
      await loadTransactions()
    } else if (module === 'administration') {
      if (hasPermission('users.manage')) await loadAdministration()
      else {
        activeTab = 'audit'
        await loadAudit()
      }
    }
  }

  async function loadAdministration() {
    try {
      adminRoles = (await api.roles()).items
      rows = (await api.users()).items
    } catch (error) { showError(error) }
  }

  async function createUser(event: SubmitEvent) {
    event.preventDefault()
    try {
      await api.createUser({
        username: String(formValues.username ?? ''),
        password: String(formValues.new_password ?? ''),
        employee_id: String(formValues.employee_id ?? '') || null,
        role_id: String(formValues.role_id ?? ''),
      })
      notice = 'User created'
      formValues = {}
      await loadAdministration()
    } catch (error) { showError(error) }
  }

  async function toggleUser(row: Row) {
    try {
      await api.updateUser(String(row.id), row.active !== true)
      await loadAdministration()
    } catch (error) { showError(error) }
  }

  function purchaseRequestActions(row: Row) {
    if (!hasPermission('procurement.manage')) return []
    if (row.status === 'draft') return [{ label: 'Submit', value: 'submit' }]
    if (row.status === 'submitted') return [
      { label: 'Approve', value: 'approve' },
      { label: 'Reject', value: 'reject', danger: true },
    ]
    return []
  }

  async function updatePurchaseRequest(row: Row, action: string) {
    try {
      await api.requestAction(String(row.id), action)
      notice = action === 'approve' ? 'Request approved' : action === 'reject' ? 'Request rejected' : 'Request submitted'
      await loadProcurement()
    } catch (error) { showError(error) }
  }

  async function loadAudit() {
    try { rows = (await api.audit()).items } catch (error) { showError(error) }
  }

  async function loadMaster() {
    try {
      masterRows = (await api.lookup(selectedLookup)).items
    } catch (error) { showError(error) }
  }

  async function changeLookup(event: Event) {
    selectedLookup = (event.target as HTMLSelectElement).value
    formValues = {}
    editingMasterId = ''
    await loadMaster()
  }

  async function createMaster(event: SubmitEvent) {
    event.preventDefault()
    const values: Record<string, unknown> = { ...formValues }
    for (const field of masterFields[selectedLookup] ?? []) {
      if (field.type === 'boolean') values[field.key] = Boolean(formValues[field.key])
      else if (field.type === 'building' || field.type === 'department') values[field.key] = formValues[field.key] || null
      else if (values[field.key] === '') values[field.key] = null
    }
    try {
      if (editingMasterId) await api.updateLookup(selectedLookup, editingMasterId, values)
      else await api.createLookup(selectedLookup, { ...values, active: true })
      formValues = {}
      editingMasterId = ''
      notice = 'Saved successfully'
      await loadMaster()
      await loadSharedData()
    } catch (error) { showError(error) }
  }

  function editMaster(row: Row) {
    editingMasterId = String(row.id)
    formValues = Object.fromEntries((masterFields[selectedLookup] ?? []).map((field) => [
      field.key,
      field.type === 'boolean' ? Boolean(row[field.key]) : String(row[field.key] ?? ''),
    ]))
  }

  function cancelMasterEdit() {
    editingMasterId = ''
    formValues = {}
  }

  async function deactivateMaster(id: unknown) {
    if (!confirm('Deactivate this record? It will be retained for historical references.')) return
    try {
      await api.deleteLookup(selectedLookup, String(id))
      notice = 'Record deactivated'
      await loadMaster()
    } catch (error) { showError(error) }
  }

  async function loadInventory() {
    try {
      if (inventoryTab === 'devices') {
        rows = (await api.devices()).items
        deviceOptions = rows
      }
      else if (inventoryTab === 'consumables') rows = (await api.consumables()).items
      else if (inventoryTab === 'models') rows = (await api.models()).items
      else if (inventoryTab === 'batches') {
        batches = (await api.batches()).items
        rows = batches
      }
    } catch (error) { showError(error) }
  }

  async function addDevice(event: SubmitEvent) {
    event.preventDefault()
    try {
      await api.createDevice({
        device_name: String(formValues.device_name ?? ''),
        device_code: formValues.device_code || null,
        model_id: formValues.model_id || null,
        serial_number: formValues.serial_number || null,
        asset_tag: formValues.asset_tag || null,
        store_id: formValues.store_id || null,
        status_id: formValues.status_id || null,
        condition_id: formValues.condition_id || null,
        warranty_expiry: formValues.warranty_expiry || null,
      })
      notice = 'Device saved'
      formValues = {}
      await loadInventory()
    } catch (error) { showError(error) }
  }

  async function addOpeningStock(event: SubmitEvent) {
    event.preventDefault()
    try {
      await api.openingStock({
        name: String(formValues.name ?? ''),
        unit_of_measure: String(formValues.unit_of_measure || 'each'),
        store_id: String(formValues.store_id || selectedStore),
        quantity: Number(formValues.quantity),
        batch_number: formValues.batch_number || null,
        reorder_level: Number(formValues.reorder_level || 0),
      })
      notice = 'Opening stock recorded in the ledger'
      formValues = {}
      await loadSharedData()
      await loadInventory()
    } catch (error) { showError(error) }
  }

  async function loadProcurement() {
    try {
      if (procurementTab === 'requests') rows = (await api.requests()).items
      else if (procurementTab === 'orders') {
        const [orderResult, requestResult] = await Promise.all([api.orders(), api.requests()])
        orders = orderResult.items
        approvedRequests = requestResult.items.filter((item) => item.status === 'approved')
        rows = orders
      } else if (procurementTab === 'receipts') rows = (await api.orders()).items
    } catch (error) { showError(error) }
  }

  async function createPurchaseRequest(event: SubmitEvent) {
    event.preventDefault()
    try {
      const lines = requestLines.map((line) => ({
        ...(line.item.startsWith('p:') ? { consumable_product_id: line.item.slice(2) } : { device_model_id: line.item.slice(2) }),
        quantity: Number(line.quantity), description: '',
      }))
      const result = await api.createRequest({ purpose: String(formValues.purpose ?? ''), notes: String(formValues.notes ?? ''), lines })
      notice = `Request ${result.request_number} created`
      requestLines = [{ item: '', quantity: '1', unitPrice: '0' }]
      await loadProcurement()
    } catch (error) { showError(error) }
  }

  async function createPurchaseOrder(event: SubmitEvent) {
    event.preventDefault()
    try {
      const result = await api.createOrder({
        request_id: selectedRequestID || null, vendor_id: selectedVendor, store_id: selectedStore,
        expected_delivery_date: formValues.expected_delivery_date || null,
        lines: orderLines.map((line) => ({
          ...(line.item.startsWith('p:') ? { consumable_product_id: line.item.slice(2) } : { device_model_id: line.item.slice(2) }),
          quantity: Number(line.quantity), unit_price: Number(line.unitPrice),
        })),
      })
      notice = `Purchase order ${result.po_number} created`
      orderLines = [{ item: '', quantity: '1', unitPrice: '0' }]
      selectedRequestID = ''
      await loadProcurement()
    } catch (error) { showError(error) }
  }

  async function pickOrder(event: Event) {
    selectedOrder = (event.target as HTMLSelectElement).value
    try {
      orderItems = (await api.orderItems(selectedOrder)).items.filter((item) => Number(item.outstanding_quantity) > 0)
      receiptLines = orderItems.map(() => ({ quantity: '', serials: '' }))
    } catch (error) { showError(error) }
  }

  async function receiveOrder(event: SubmitEvent) {
    event.preventDefault()
    try {
      const lines = orderItems.flatMap((item, index) => {
        const line = receiptLines[index]
        const received = Number(line?.quantity ?? 0)
        if (!received) return []
        return [{
          purchase_order_item_id: String(item.id),
          quantity: received,
          serial_numbers: (line.serials ?? '').split(',').map((serial) => serial.trim()).filter(Boolean),
        }]
      })
      if (lines.length === 0) throw new Error('Enter a received quantity for at least one order item.')
      await api.receive({
        purchase_order_id: selectedOrder,
        delivery_note: String(formValues.delivery_note ?? ''),
        lines,
      })
      notice = 'Goods receipt posted and stock updated'
      selectedOrder = ''
      orderItems = []
      receiptLines = []
      await loadProcurement()
      await loadSharedData()
    } catch (error) { showError(error) }
  }

  async function loadBatches() {
    try { batches = (await api.batches(selectedStore)).items } catch (error) { showError(error) }
    selectedBatch = String(batches[0]?.batch_id ?? '')
  }

  async function submitIssue(event: SubmitEvent) {
    event.preventDefault()
    try {
      await api.issue({
        store_id: selectedStore, employee_id: selectedEmployee,
        ticket_number: String(formValues.ticket_number ?? ''),
        reference_document: String(formValues.ticket_number ?? ''),
        remarks: String(formValues.remarks ?? ''),
        lines: [{ batch_id: selectedBatch, quantity: Number(quantity) }],
      })
      notice = 'Issue posted and stock balance updated'
      await loadBatches()
      await refreshAfterTransaction()
    } catch (error) { showError(error) }
  }

  async function submitTransfer(event: SubmitEvent) {
    event.preventDefault()
    try {
      await api.transfer({
        source_store_id: selectedStore, destination_store_id: String(formValues.destination_store_id ?? ''),
        remarks: String(formValues.remarks ?? ''), lines: [{ batch_id: selectedBatch, quantity: Number(quantity) }],
      })
      notice = 'Stock transfer posted'
      await loadBatches()
      await refreshAfterTransaction()
    } catch (error) { showError(error) }
  }

  async function submitAdjustment(event: SubmitEvent) {
    event.preventDefault()
    try {
      await api.adjustStock({
        store_id: selectedStore, batch_id: selectedBatch,
        delta: Number(formValues.delta), reason: String(formValues.reason ?? ''),
      })
      notice = 'Adjustment posted'
      await loadBatches()
      await refreshAfterTransaction()
    } catch (error) { showError(error) }
  }

  async function submitReturn(event: SubmitEvent) {
    event.preventDefault()
    try {
      await api.returnStock({
        store_id: selectedStore, employee_id: selectedEmployee || null,
        remarks: String(formValues.remarks ?? ''),
        lines: [{ batch_id: selectedBatch, quantity: Number(quantity) }],
      })
      notice = 'Return posted'
      await loadBatches()
      await refreshAfterTransaction()
    } catch (error) { showError(error) }
  }

  async function loadTransactions() {
    try { rows = (await api.transactions()).items } catch (error) { showError(error) }
  }

  async function refreshAfterTransaction() {
    await loadTransactions()
    if (activeModule === 'dashboard') dashboard = await api.dashboard()
  }

  async function loadVerifications() {
    try { rows = (await api.verifications()).items } catch (error) { showError(error) }
  }

  async function startVerification(event: SubmitEvent) {
    event.preventDefault()
    try {
      const result = await api.startVerification({ store_id: selectedStore, notes: String(formValues.notes ?? '') })
      verificationId = result.id
      verificationLines = (await api.verificationLines(result.id)).items
      notice = 'Count session started. Enter counts, then submit for approval.'
      await loadVerifications()
    } catch (error) { showError(error) }
  }

  function setCount(line: Row, value: string) {
    line.counted_quantity = Number(value)
  }

  async function saveVerification() {
    try {
      await api.updateVerification(verificationId, verificationLines.map((line) => ({
        id: line.id,
        counted_quantity: line.counted_quantity === null || line.counted_quantity === undefined ? null : Number(line.counted_quantity),
        notes: String(line.notes ?? ''),
      })))
      notice = 'Count saved for review'
      await loadVerifications()
    } catch (error) { showError(error) }
  }

  async function approveVerification() {
    try {
      await api.approveVerification(verificationId)
      notice = 'Approved discrepancies posted as stock adjustments'
      verificationLines = []
      verificationId = ''
      await loadVerifications()
    } catch (error) { showError(error) }
  }

  async function loadReport() {
    try {
      rows = reportTab === 'stock' ? (await api.stockReport()).items : (await api.transactions()).items
    } catch (error) { showError(error) }
  }

  function downloadCsv() {
    const endpoint = reportTab === 'stock' ? '/api/reports/stock?format=csv' : '/api/reports/transactions?format=csv'
    window.location.href = endpoint
  }

  async function changeTab(tab: string) {
    if (activeModule === 'inventory') inventoryTab = tab
    else if (activeModule === 'procurement') procurementTab = tab
    else if (activeModule === 'transactions') transactionTab = tab
    else if (activeModule === 'reports') reportTab = tab
    await showModule(activeModule)
  }

  function showError(error: unknown) {
    notice = error instanceof Error ? error.message : 'Operation failed'
  }

  function num(key: string) {
    return Number(dashboard[key] ?? 0).toLocaleString()
  }

  function inputValue(key: string) {
    return String(formValues[key] ?? '')
  }

  function masterRowsFor(key: string): Row[] {
    return referenceRows[key] ?? []
  }

  function awaitLookup(key: string): Row[] {
    return referenceRows[key] ?? []
  }

  function awaitDevices(): Row[] {
    return deviceOptions
  }
</script>

{#if !authenticated}
  <main class="login-screen">
    <form class="login-card" onsubmit={(event) => { event.preventDefault(); login() }}>
      <div class="brand-mark">B</div>
      <p class="eyebrow">BRU STORE MANAGEMENT</p>
      <h1>{setupMode ? 'Create your administrator account' : 'Welcome back'}</h1>
      <p class="muted">{setupMode ? 'Secure your workspace to get started.' : 'Sign in to manage inventory and procurement.'}</p>
      <label for="username">Username</label>
      <input id="username" bind:value={username} autocomplete="username" required />
      <label for="password">Password</label>
      <input id="password" type="password" bind:value={password} autocomplete={setupMode ? 'new-password' : 'current-password'} required />
      {#if authMessage}<div class="notice error">{authMessage}</div>{/if}
      <button class="button primary wide" type="submit">{setupMode ? 'Create administrator' : 'Sign in securely'}</button>
      <button class="text-button wide" type="button" onclick={() => setupMode = !setupMode}>
        {setupMode ? 'I already have an account' : 'First time? Set up administrator'}
      </button>
    </form>
    <div class="login-decoration"><span>Inventory clarity.</span><span>Operational confidence.</span></div>
  </main>
{:else}
  <div class="app-shell">
    <aside class="sidebar">
      <div class="brand"><div class="brand-mark small">B</div><div><strong>BRU Store</strong><small>Management</small></div></div>
      <div class="nav-label">WORKSPACE</div>
      <nav>
        {#each visibleModules as module}
          <button class={activeModule === module.id ? 'nav-item active' : 'nav-item'} onclick={() => showModule(module.id)}>
            <span class="nav-icon">{module.icon}</span>{module.label}
          </button>
        {/each}
      </nav>
      <div class="sidebar-bottom">
        <div class="connection-dot"></div><span>Systems operational</span>
        <div class="sidebar-version">BRU STORE · ADMIN</div>
      </div>
    </aside>

    <main class="main-content">
      <header class="topbar">
        <div>
          <div class="breadcrumb">Workspace <span>/</span> {modules.find((item) => item.id === activeModule)?.label}</div>
          <h1>{modules.find((item) => item.id === activeModule)?.label}</h1>
        </div>
        <div class="top-actions">
          <button class="icon-button theme-button" aria-label="Switch color theme" title="Switch theme" onclick={toggleTheme}>{darkMode ? '☼' : '☾'}</button>
          <div class="user-chip"><div class="avatar">{username.slice(0, 1).toUpperCase()}</div><span>{username}</span></div>
          <button class="button ghost" onclick={logout}>Sign out</button>
        </div>
      </header>

      <div class="content">
        {#if notice}<div class={notice.toLowerCase().includes('could not') || notice.toLowerCase().includes('failed') ? 'notice error' : 'notice'}>{notice}<button aria-label="Dismiss" onclick={() => notice = ''}>×</button></div>{/if}

        {#if activeModule === 'dashboard'}
          <section class="welcome-row">
            <div><p class="eyebrow">OVERVIEW</p><h2>Your stores, at a glance.</h2><p class="muted">Live operational summary from your inventory and transaction records.</p></div>
            <div class="today-pill"><span class="pulse"></span> Live data · {new Date().toLocaleDateString()}</div>
          </section>
          <section class="metric-grid">
            <article class="metric-card"><div class="metric-heading"><span class="metric-icon violet">▣</span><span class="metric-change">All assets</span></div><div class="metric-value">{num('devices')}</div><div class="metric-caption">Serialized devices</div></article>
            <article class="metric-card"><div class="metric-heading"><span class="metric-icon blue">▤</span><span class="metric-change">By quantity</span></div><div class="metric-value">{num('consumable_units')}</div><div class="metric-caption">Consumables in stock</div></article>
            <article class="metric-card"><div class="metric-heading"><span class="metric-icon green">⇄</span><span class="metric-change">Active</span></div><div class="metric-value">{num('assigned_devices')}</div><div class="metric-caption">Devices assigned</div></article>
            <article class="metric-card"><div class="metric-heading"><span class="metric-icon orange">⌂</span><span class="metric-change">Locations</span></div><div class="metric-value">{num('stores')}</div><div class="metric-caption">Active stores</div></article>
          </section>
          <section class="chart-grid">
            <article class="panel chart-panel">
              <div class="panel-heading"><div><h3>Inventory activity</h3><p>Issues, receipts, and transfers · last 6 months</p></div><span class="chart-legend"><i class="dot violet-bg"></i> Issues <i class="dot blue-bg"></i> Receipts</span></div>
              <div class="bar-chart">
                {#each monthlyActivity as month}
                  <div class="bar-group">
                    <div class="bars">
                      <div class="bar violet-bar" style={`height:${Math.max(3, Number(month.issues ?? 0) / maxActivity * 100)}%`} title={`${Number(month.issues ?? 0)} issues`}></div>
                      <div class="bar blue-bar" style={`height:${Math.max(3, Number(month.receipts ?? 0) / maxActivity * 100)}%`} title={`${Number(month.receipts ?? 0)} receipts`}></div>
                    </div>
                    <span>{String(month.month ?? '')}</span>
                  </div>
                {/each}
              </div>
              <div class="chart-baseline"></div>
            </article>
            <article class="panel summary-panel">
              <div class="panel-heading"><div><h3>Stock health</h3><p>Consumable availability</p></div><span class="panel-menu">···</span></div>
              <div class="health-score">
                <div class="donut" style={`--progress:${Number(dashboard.out_of_stock ?? 0) + Number(dashboard.low_stock ?? 0) ? 48 : 90}%`}>
                  <div><strong>{num('low_stock')}</strong><small>low stock</small></div>
                </div>
              </div>
              <div class="health-list"><div><i class="dot green-bg"></i><span>Available devices</span><strong>{num('available_devices')}</strong></div><div><i class="dot orange-bg"></i><span>Low-stock items</span><strong>{num('low_stock')}</strong></div><div><i class="dot red-bg"></i><span>Out of stock</span><strong>{num('out_of_stock')}</strong></div></div>
            </article>
          </section>
          <section class="bottom-grid">
            <article class="panel">
              <div class="panel-heading"><div><h3>Recent transactions</h3><p>Latest activity across your stores</p></div><button class="text-button" onclick={() => showModule('transactions')}>View all →</button></div>
              <div class="table-wrap"><table><thead><tr><th>REFERENCE</th><th>TYPE</th><th>DATE</th><th>STORE / EMPLOYEE</th></tr></thead><tbody>
                {#each (dashboard.recent_transactions as Row[] | undefined) ?? [] as item}
                  <tr><td class="strong-cell">{String(item.transaction_number ?? '')}</td><td><span class="status-tag">{String(item.transaction_type ?? '').replaceAll('_', ' ')}</span></td><td>{new Date(String(item.transaction_date)).toLocaleDateString()}</td><td>{String(item.employee_name || item.store_name || '—')}</td></tr>
                {/each}
                {#if !((dashboard.recent_transactions as Row[] | undefined)?.length)}<tr><td colspan="4" class="empty-state">No posted transactions yet</td></tr>{/if}
              </tbody></table></div>
            </article>
            <article class="panel procurement-card">
              <div class="panel-heading"><div><h3>Procurement pulse</h3><p>Open work requiring attention</p></div><span class="metric-icon orange">↗</span></div>
              <div class="procurement-stat"><div><span>Pending requests</span><strong>{num('pending_requests')}</strong></div><div><span>Open purchase orders</span><strong>{num('open_orders')}</strong></div></div>
              <div class="procurement-note"><span class="pulse"></span> Figures update as transactions are posted</div>
              <button class="button primary wide" onclick={() => showModule('procurement')}>Open procurement</button>
            </article>
          </section>
        {:else if activeModule === 'master'}
          <div class="page-intro"><div><p class="eyebrow">CONFIGURATION</p><h2>Reference data</h2><p class="muted">Maintain the organization and reusable values used throughout the system.</p></div></div>
          <div class="toolbar"><label for="lookup-select">Master table</label><select id="lookup-select" value={selectedLookup} onchange={changeLookup}>{#each lookups as item}<option value={item.key}>{item.label}</option>{/each}</select></div>
          {#if hasPermission('master.manage')}
          <form class="panel form-panel" onsubmit={createMaster}><div class="panel-heading"><div><h3>{editingMasterId ? 'Edit' : 'Add'} {lookups.find((item) => item.key === selectedLookup)?.label}</h3><p>New records are active by default.</p></div></div><div class="form-grid">
            {#each masterFields[selectedLookup] ?? [] as field}
              <label>{field.label}
                {#if field.type === 'boolean'}
                  <input type="checkbox" checked={Boolean(formValues[field.key])} onchange={(event) => formValues[field.key] = (event.target as HTMLInputElement).checked} />
                {:else if field.type === 'building'}
                  <select value={inputValue(field.key)} onchange={(event) => formValues[field.key] = (event.target as HTMLSelectElement).value}><option value="">Select building</option>{#each masterRowsFor('buildings') as item}<option value={String(item.id)}>{String(item.name_en)}</option>{/each}</select>
                {:else if field.type === 'department'}
                  <select value={inputValue(field.key)} onchange={(event) => formValues[field.key] = (event.target as HTMLSelectElement).value}><option value="">Select department</option>{#each masterRowsFor('departments') as item}<option value={String(item.id)}>{String(item.name_en)}</option>{/each}</select>
                {:else}
                  <input value={inputValue(field.key)} dir={field.key.endsWith('_ar') ? 'rtl' : 'auto'} oninput={(event) => formValues[field.key] = (event.target as HTMLInputElement).value} />
                {/if}
              </label>
            {/each}
          </div><div class="form-actions"><button class="button primary" type="submit">{editingMasterId ? 'Update record' : 'Save record'}</button>{#if editingMasterId}<button class="button ghost" type="button" onclick={cancelMasterEdit}>Cancel</button>{/if}</div></form>
          {/if}
          <DataTable rows={masterRows} onDeactivate={hasPermission('master.manage') ? deactivateMaster : undefined} onEdit={hasPermission('master.manage') ? editMaster : undefined} />
        {:else if activeModule === 'inventory'}
          <div class="tabs">{#each [{id:'devices',label:'Devices'},{id:'consumables',label:'Consumables'},{id:'batches',label:'Stock batches'},{id:'models',label:'Device models'}] as tab}<button class={inventoryTab===tab.id?'chosen':''} onclick={() => { inventoryTab=tab.id; loadInventory() }}>{tab.label}</button>{/each}</div>
          {#if inventoryTab === 'devices'}
            <form class="panel form-panel" hidden={!hasPermission('inventory.manage')} onsubmit={addDevice}><div class="panel-heading"><div><h3>Register serialized device</h3><p>Every device is tracked as an individual asset.</p></div></div><div class="form-grid">
              <label>Device name<input required value={inputValue('device_name')} oninput={(e)=>formValues.device_name=(e.target as HTMLInputElement).value} /></label>
              <label>Model<select value={inputValue('model_id')} onchange={(e)=>formValues.model_id=(e.target as HTMLSelectElement).value}><option value="">Select model</option>{#each models as m}<option value={String(m.id)}>{String(m.model_name)}</option>{/each}</select></label>
              <label>Asset tag<input value={inputValue('asset_tag')} oninput={(e)=>formValues.asset_tag=(e.target as HTMLInputElement).value} /></label>
              <label>Serial number<input value={inputValue('serial_number')} oninput={(e)=>formValues.serial_number=(e.target as HTMLInputElement).value} /></label>
              <label>Store<select value={inputValue('store_id') || selectedStore} onchange={(e)=>formValues.store_id=(e.target as HTMLSelectElement).value}><option value="">No store assigned</option>{#each stores as store}<option value={String(store.id)}>{String(store.name_en)}</option>{/each}</select></label>
              <label>Status<select value={inputValue('status_id')} onchange={(e)=>formValues.status_id=(e.target as HTMLSelectElement).value}><option value="">Select status</option>{#each awaitLookup('device-statuses') as status}<option value={String(status.id)}>{String(status.name_en)}</option>{/each}</select></label>
            </div><div class="form-actions"><button class="button primary" type="submit">Register device</button></div></form>
            <DataTable rows={rows} actions={purchaseRequestActions} onAction={updatePurchaseRequest} />
          {:else if inventoryTab === 'consumables'}
            <form class="panel form-panel" hidden={!hasPermission('inventory.manage')} onsubmit={addOpeningStock}><div class="panel-heading"><div><h3>Receive opening stock</h3><p>Creates a product, stock batch, balance, and opening ledger transaction atomically.</p></div></div><div class="form-grid">
              <label>Item name<input required value={inputValue('name')} oninput={(e)=>formValues.name=(e.target as HTMLInputElement).value} /></label>
              <label>Store<select value={inputValue('store_id') || selectedStore} onchange={(e)=>formValues.store_id=(e.target as HTMLSelectElement).value}>{#each stores as store}<option value={String(store.id)}>{String(store.name_en)}</option>{/each}</select></label>
              <label>Quantity<input type="number" min="0.0001" step="0.0001" required value={inputValue('quantity')} oninput={(e)=>formValues.quantity=(e.target as HTMLInputElement).value} /></label>
              <label>Unit of measure<input value={inputValue('unit_of_measure') || 'each'} oninput={(e)=>formValues.unit_of_measure=(e.target as HTMLInputElement).value} /></label>
              <label>Batch number<input value={inputValue('batch_number')} oninput={(e)=>formValues.batch_number=(e.target as HTMLInputElement).value} /></label>
              <label>Reorder level<input type="number" min="0" step="0.0001" value={inputValue('reorder_level') || '0'} oninput={(e)=>formValues.reorder_level=(e.target as HTMLInputElement).value} /></label>
            </div><div class="form-actions"><button class="button primary" type="submit">Record opening stock</button></div></form>
            <DataTable rows={rows} />
          {:else if inventoryTab === 'batches'}
            <DataTable rows={rows} />
          {:else}
            <form class="panel form-panel" hidden={!hasPermission('inventory.manage')} onsubmit={async (event)=>{event.preventDefault();try{await api.createModel({model_name:String(formValues.model_name??''),manufacturer_id:String(formValues.manufacturer_id??'')||null,device_type_id:String(formValues.device_type_id??'')||null,description:String(formValues.description??''),price:formValues.price?Number(formValues.price):null});notice='Model created';formValues={};await loadInventory()}catch(error){showError(error)}}}><div class="panel-heading"><div><h3>Add device model</h3><p>Connect a reusable model to its manufacturer and device type.</p></div></div><div class="form-grid">
              <label>Model name<input required value={inputValue('model_name')} oninput={(e)=>formValues.model_name=(e.target as HTMLInputElement).value} /></label>
              <label>Manufacturer<select value={inputValue('manufacturer_id')} onchange={(e)=>formValues.manufacturer_id=(e.target as HTMLSelectElement).value}><option value="">Select manufacturer</option>{#each awaitLookup('manufacturers') as m}<option value={String(m.id)}>{String(m.name)}</option>{/each}</select></label>
              <label>Device type<select value={inputValue('device_type_id')} onchange={(e)=>formValues.device_type_id=(e.target as HTMLSelectElement).value}><option value="">Select device type</option>{#each awaitLookup('device-types') as t}<option value={String(t.id)}>{String(t.name_en)}</option>{/each}</select></label>
              <label>Price<input type="number" min="0" step="0.0001" value={inputValue('price')} oninput={(e)=>formValues.price=(e.target as HTMLInputElement).value} /></label>
            </div><div class="form-actions"><button class="button primary">Save model</button></div></form><DataTable rows={rows} />
          {/if}
        {:else if activeModule === 'transactions'}
          {#if hasPermission('inventory.manage')}
          <div class="tabs">{#each [{id:'issue',label:'Issue stock'},{id:'transfer',label:'Transfer'},{id:'return',label:'Return'},{id:'adjustment',label:'Adjustment'},{id:'device-movement',label:'Device movement'},{id:'disposal',label:'Disposal'}] as tab}<button class={transactionTab===tab.id?'chosen':''} onclick={()=>{transactionTab=tab.id;loadBatches();loadTransactions()}}>{tab.label}</button>{/each}</div>
          {#if transactionTab === 'issue' || transactionTab === 'transfer' || transactionTab === 'return' || transactionTab === 'adjustment'}
            <form class="panel form-panel" onsubmit={transactionTab==='issue'?submitIssue:transactionTab==='transfer'?submitTransfer:transactionTab==='return'?submitReturn:submitAdjustment}>
              <div class="panel-heading"><div><h3>{transactionTab==='issue'?'Issue consumables':transactionTab==='transfer'?'Transfer between stores':transactionTab==='return'?'Return stock to store':'Adjust stock balance'}</h3><p>Posting updates the balance and appends an immutable stock ledger transaction.</p></div></div>
              <div class="form-grid">
                <label>Store<select value={selectedStore} onchange={(e)=>{selectedStore=(e.target as HTMLSelectElement).value;loadBatches()}}>{#each stores as store}<option value={String(store.id)}>{String(store.name_en)}</option>{/each}</select></label>
                {#if transactionTab==='transfer'}<label>Destination store<select value={inputValue('destination_store_id')} onchange={(e)=>formValues.destination_store_id=(e.target as HTMLSelectElement).value}><option value="">Select destination</option>{#each stores.filter((s)=>String(s.id)!==selectedStore) as store}<option value={String(store.id)}>{String(store.name_en)}</option>{/each}</select></label>{/if}
                {#if transactionTab==='issue'||transactionTab==='return'}<label>Employee<select value={selectedEmployee} onchange={(e)=>selectedEmployee=(e.target as HTMLSelectElement).value}><option value="">Select employee</option>{#each employees as employee}<option value={String(employee.id)}>{String(employee.name_en??employee.name_ar??employee.job_number)}</option>{/each}</select></label>{/if}
                {#if transactionTab!=='adjustment'}<label>Stock batch<select value={selectedBatch} onchange={(e)=>selectedBatch=(e.target as HTMLSelectElement).value}><option value="">Select available batch</option>{#each batches as batch}<option value={String(batch.batch_id)}>{String(batch.name)} · {String(batch.quantity)} {String(batch.unit_of_measure)}</option>{/each}</select></label>{/if}
                <label>{transactionTab==='adjustment'?'Quantity change (negative to reduce)':'Quantity'}<input type="number" step="0.0001" required value={transactionTab==='adjustment'?inputValue('delta'):quantity} oninput={(e)=>transactionTab==='adjustment'?formValues.delta=(e.target as HTMLInputElement).value:quantity=(e.target as HTMLInputElement).value} /></label>
                {#if transactionTab==='adjustment'}<label>Reason<input required value={inputValue('reason')} oninput={(e)=>formValues.reason=(e.target as HTMLInputElement).value} /></label>{:else}<label>Ticket / remarks<input value={inputValue('ticket_number')||inputValue('remarks')} oninput={(e)=>formValues.ticket_number=(e.target as HTMLInputElement).value} /></label>{/if}
              </div><div class="form-actions"><button class="button primary">Post {transactionTab.replace('-', ' ')}</button></div>
            </form>
          {:else if transactionTab==='device-movement'}
            <form class="panel form-panel" onsubmit={async(event)=>{event.preventDefault();try{await api.moveDevices({asset_ids:[String(formValues.asset_id??'')],destination_employee_id:String(formValues.destination_employee_id??'')||null,destination_store_id:String(formValues.destination_store_id??'')||null,destination_location:String(formValues.destination_location??''),ticket_number:String(formValues.ticket_number??''),remarks:String(formValues.remarks??''),return_to_store:Boolean(formValues.return_to_store)});notice='Device movement posted';await loadInventory()}catch(error){showError(error)}}}><div class="panel-heading"><div><h3>Move or assign a device</h3><p>Current custodian and location are updated with movement history.</p></div></div><div class="form-grid">
              <label>Asset<select value={inputValue('asset_id')} onchange={(e)=>formValues.asset_id=(e.target as HTMLSelectElement).value}><option value="">Select device</option>{#each awaitDevices() as asset}<option value={String(asset.id)}>{String(asset.device_name)} · {String(asset.asset_tag??asset.serial_number??'')}</option>{/each}</select></label>
              <label>Assign to employee<select value={inputValue('destination_employee_id')} onchange={(e)=>formValues.destination_employee_id=(e.target as HTMLSelectElement).value}><option value="">No employee</option>{#each employees as employee}<option value={String(employee.id)}>{String(employee.name_en??employee.name_ar)}</option>{/each}</select></label>
              <label>Move to store<select value={inputValue('destination_store_id')} onchange={(e)=>formValues.destination_store_id=(e.target as HTMLSelectElement).value}><option value="">No store change</option>{#each stores as store}<option value={String(store.id)}>{String(store.name_en)}</option>{/each}</select></label>
              <label>Location<input value={inputValue('destination_location')} oninput={(e)=>formValues.destination_location=(e.target as HTMLInputElement).value} /></label>
            </div><div class="form-actions"><button class="button primary">Record movement</button></div></form>
            <DataTable rows={rows} />
          {:else}
            <form class="panel form-panel" onsubmit={async(event)=>{event.preventDefault();try{await api.disposeDevice({asset_id:String(formValues.asset_id??''),reason:String(formValues.reason??'')});notice='Disposal recorded';await loadInventory()}catch(error){showError(error)}}}><div class="panel-heading"><div><h3>Dispose a serialized asset</h3><p>Disposal is recorded with an immutable transaction and reason.</p></div></div><div class="form-grid"><label>Asset<select value={inputValue('asset_id')} onchange={(e)=>formValues.asset_id=(e.target as HTMLSelectElement).value}><option value="">Select device</option>{#each awaitDevices() as asset}<option value={String(asset.id)}>{String(asset.device_name)} · {String(asset.asset_tag??asset.serial_number??'')}</option>{/each}</select></label><label>Disposal reason<input required value={inputValue('reason')} oninput={(e)=>formValues.reason=(e.target as HTMLInputElement).value} /></label></div><div class="form-actions"><button class="button danger">Record disposal</button></div></form>
          {/if}
          {:else}
            <div class="panel"><p>Read-only access: you can review posted transactions but cannot create or change stock.</p></div>
          {/if}
          <div class="panel"><div class="panel-heading"><div><h3>Stock transaction history</h3><p>Posted ledger operations</p></div></div><DataTable rows={rows} /></div>
        {:else if activeModule === 'procurement'}
          <div class="tabs">{#each [{id:'requests',label:'Purchase requests'},{id:'orders',label:'Purchase orders'},{id:'receipts',label:'Goods receipts'}] as tab}<button class={procurementTab===tab.id?'chosen':''} onclick={()=>{procurementTab=tab.id;loadProcurement()}}>{tab.label}</button>{/each}</div>
          {#if procurementTab==='requests'}
            <form class="panel form-panel" hidden={!hasPermission('procurement.manage')} onsubmit={createPurchaseRequest}><div class="panel-heading"><div><h3>New purchase request</h3><p>Add one or more consumable and device items to the request.</p></div></div>
              {#each requestLines as line,index}
                <div class="form-grid">
                  <label>Requested item<select required value={line.item} onchange={(e)=>requestLines[index].item=(e.target as HTMLSelectElement).value}><option value="">Select item</option><optgroup label="Consumables">{#each products as item}<option value={'p:'+String(item.product_id)}>{String(item.name)}</option>{/each}</optgroup><optgroup label="Devices">{#each models as item}<option value={'m:'+String(item.id)}>{String(item.model_name)}</option>{/each}</optgroup></select></label>
                  <label>Quantity<input type="number" min="0.0001" step="0.0001" required value={line.quantity} oninput={(e)=>requestLines[index].quantity=(e.target as HTMLInputElement).value} /></label>
                  {#if requestLines.length>1}<button class="button ghost" type="button" onclick={()=>requestLines=requestLines.filter((_,i)=>i!==index)}>Remove line</button>{/if}
                </div>
              {/each}
              <div class="form-grid"><label>Purpose<input value={inputValue('purpose')} oninput={(e)=>formValues.purpose=(e.target as HTMLInputElement).value} /></label><label>Notes<input value={inputValue('notes')} oninput={(e)=>formValues.notes=(e.target as HTMLInputElement).value} /></label></div>
              <div class="form-actions"><button class="button ghost" type="button" onclick={()=>requestLines=[...requestLines,{item:'',quantity:'1',unitPrice:'0'}]}>Add item</button><button class="button primary">Create draft request</button></div></form>
            <DataTable rows={rows} actions={purchaseRequestActions} onAction={updatePurchaseRequest} />
          {:else if procurementTab==='orders'}
            <form class="panel form-panel" hidden={!hasPermission('procurement.manage')} onsubmit={createPurchaseOrder}><div class="panel-heading"><div><h3>Create purchase order</h3><p>Create a purchase order with multiple item lines and an optional approved request.</p></div></div><div class="form-grid">
              <label>Approved request<select value={selectedRequestID} onchange={(e)=>selectedRequestID=(e.target as HTMLSelectElement).value}><option value="">Standalone order</option>{#each approvedRequests as request}<option value={String(request.id)}>{String(request.request_number)} · {String(request.purpose||'Request')}</option>{/each}</select></label>
              <label>Vendor<select value={selectedVendor} onchange={(e)=>selectedVendor=(e.target as HTMLSelectElement).value}><option value="">Select vendor</option>{#each vendors as vendor}<option value={String(vendor.id)}>{String(vendor.name_en)}</option>{/each}</select></label>
              <label>Destination store<select value={selectedStore} onchange={(e)=>selectedStore=(e.target as HTMLSelectElement).value}>{#each stores as store}<option value={String(store.id)}>{String(store.name_en)}</option>{/each}</select></label>
            </div>
              {#each orderLines as line,index}
                <div class="form-grid">
                  <label>Item<select required value={line.item} onchange={(e)=>orderLines[index].item=(e.target as HTMLSelectElement).value}><option value="">Select item</option><optgroup label="Consumables">{#each products as item}<option value={'p:'+String(item.product_id)}>{String(item.name)}</option>{/each}</optgroup><optgroup label="Devices">{#each models as item}<option value={'m:'+String(item.id)}>{String(item.model_name)}</option>{/each}</optgroup></select></label>
                  <label>Quantity<input type="number" min="0.0001" step="0.0001" required value={line.quantity} oninput={(e)=>orderLines[index].quantity=(e.target as HTMLInputElement).value} /></label>
                  <label>Unit price<input type="number" min="0" step="0.0001" required value={line.unitPrice} oninput={(e)=>orderLines[index].unitPrice=(e.target as HTMLInputElement).value} /></label>
                  {#if orderLines.length>1}<button class="button ghost" type="button" onclick={()=>orderLines=orderLines.filter((_,i)=>i!==index)}>Remove line</button>{/if}
                </div>
              {/each}
              <div class="form-actions"><button class="button ghost" type="button" onclick={()=>orderLines=[...orderLines,{item:'',quantity:'1',unitPrice:'0'}]}>Add item</button><button class="button primary">Create purchase order</button></div></form>
            <DataTable rows={rows} />
          {:else}
            <form class="panel form-panel" hidden={!hasPermission('procurement.manage')} onsubmit={receiveOrder}><div class="panel-heading"><div><h3>Receive goods</h3><p>Receive multiple order lines; device receipts require a serial number for each unit.</p></div></div><div class="form-grid">
              <label>Open order<select value={selectedOrder} onchange={pickOrder}><option value="">Select purchase order</option>{#each orders.filter((o)=>['issued','partially_received'].includes(String(o.status))) as order}<option value={String(order.id)}>{String(order.po_number)} · {String(order.vendor_name)}</option>{/each}</select></label>
              <label>Delivery note<input value={inputValue('delivery_note')} oninput={(e)=>formValues.delivery_note=(e.target as HTMLInputElement).value} /></label>
            </div>
              {#each orderItems as item,index}
                <div class="form-grid">
                  <label>Item / outstanding<input value={`${String(item.item_name)} · ${String(item.outstanding_quantity)} remaining`} readonly /></label>
                  <label>Received quantity<input type="number" min="0" max={Number(item.outstanding_quantity)} step={item.item_type==='device'?'1':'0.0001'} value={receiptLines[index]?.quantity ?? ''} oninput={(e)=>receiptLines[index].quantity=(e.target as HTMLInputElement).value} /></label>
                  {#if item.item_type==='device'}<label>Serial numbers (comma separated)<input value={receiptLines[index]?.serials ?? ''} oninput={(e)=>receiptLines[index].serials=(e.target as HTMLInputElement).value} /></label>{/if}
                </div>
              {/each}
              <div class="form-actions"><button class="button primary">Post goods receipt</button></div></form>
            <DataTable rows={rows} />
          {/if}
        {:else if activeModule === 'verification'}
          <form class="panel form-panel compact-form" hidden={!hasPermission('inventory.manage')} onsubmit={startVerification}><div class="panel-heading"><div><h3>Start physical verification</h3><p>Expected values are snapshotted; inventory is unchanged until approval.</p></div></div><div class="form-grid"><label>Store<select value={selectedStore} onchange={(e)=>selectedStore=(e.target as HTMLSelectElement).value}>{#each stores as store}<option value={String(store.id)}>{String(store.name_en)}</option>{/each}</select></label><label>Notes<input value={inputValue('notes')} oninput={(e)=>formValues.notes=(e.target as HTMLInputElement).value} /></label></div><div class="form-actions"><button class="button primary">Start session</button></div></form>
          {#if verificationId}
            <div class="panel"><div class="panel-heading"><div><h3>Physical count</h3><p>Enter the counted quantity for each item; leave blank to flag as not counted.</p></div></div><div class="table-wrap"><table><thead><tr><th>ITEM</th><th>TYPE</th><th>EXPECTED</th><th>COUNTED</th></tr></thead><tbody>{#each verificationLines as line}<tr><td>{String(line.item_name)}</td><td>{String(line.item_type)}</td><td>{String(line.expected_quantity)}</td><td><input type="number" min="0" step="0.0001" disabled={!hasPermission('inventory.manage')} value={line.counted_quantity == null?'':String(line.counted_quantity)} oninput={(e)=>setCount(line,(e.target as HTMLInputElement).value)} /></td></tr>{/each}</tbody></table></div>{#if hasPermission('inventory.manage')}<div class="form-actions"><button class="button primary" onclick={saveVerification}>Submit count for approval</button><button class="button success" onclick={approveVerification}>Approve & post adjustments</button></div>{/if}</div>
          {/if}
          <DataTable rows={rows} />
        {:else if activeModule === 'administration'}
          <div class="tabs">{#if hasPermission('users.manage')}<button class={activeTab!=='audit'?'chosen':''} onclick={()=>{activeTab='users';loadAdministration()}}>Users & access</button>{/if}{#if hasPermission('audit.read')}<button class={activeTab==='audit'?'chosen':''} onclick={()=>{activeTab='audit';loadAudit()}}>Audit trail</button>{/if}</div>
          {#if activeTab==='audit'}
            <div class="panel"><div class="panel-heading"><div><h3>Audit trail</h3><p>Recent posted business transactions and responsible actor.</p></div></div><DataTable rows={rows} /></div>
          {:else}
            <form class="panel form-panel" onsubmit={createUser}><div class="panel-heading"><div><h3>Create user account</h3><p>Passwords are bcrypt-hashed; assign the least-privilege role.</p></div></div><div class="form-grid">
              <label>Username<input required value={inputValue('username')} oninput={(e)=>formValues.username=(e.target as HTMLInputElement).value} /></label>
              <label>Temporary password<input type="password" minlength="8" required value={inputValue('new_password')} oninput={(e)=>formValues.new_password=(e.target as HTMLInputElement).value} /></label>
              <label>Linked employee<select value={inputValue('employee_id')} onchange={(e)=>formValues.employee_id=(e.target as HTMLSelectElement).value}><option value="">No linked employee</option>{#each employees as employee}<option value={String(employee.id)}>{String(employee.name_en??employee.name_ar??employee.job_number)}</option>{/each}</select></label>
              <label>Role<select required value={inputValue('role_id')} onchange={(e)=>formValues.role_id=(e.target as HTMLSelectElement).value}><option value="">Select role</option>{#each adminRoles as role}<option value={String(role.id)}>{String(role.name)}</option>{/each}</select></label>
            </div><div class="form-actions"><button class="button primary">Create account</button></div></form>
            <section class="panel table-panel"><div class="table-wrap"><table><thead><tr><th>USERNAME</th><th>EMPLOYEE</th><th>ROLE</th><th>LAST LOGIN</th><th>STATUS</th><th></th></tr></thead><tbody>
              {#each rows as user}<tr><td class="strong-cell">{String(user.username)}</td><td>{String(user.employee_name||'—')}</td><td>{String(user.roles||'—')}</td><td>{user.last_login_at?new Date(String(user.last_login_at)).toLocaleString():'Never'}</td><td>{user.active?'Active':'Inactive'}</td><td><button class="button ghost small" onclick={()=>toggleUser(user)}>{user.active?'Deactivate':'Activate'}</button></td></tr>{/each}
              {#if rows.length===0}<tr><td colspan="6" class="empty-state">No user accounts</td></tr>{/if}
            </tbody></table></div></section>
          {/if}
        {:else if activeModule === 'reports'}
          <div class="tabs">{#each [{id:'stock',label:'Current stock'},{id:'transactions',label:'Transaction history'}] as tab}<button class={reportTab===tab.id?'chosen':''} onclick={()=>{reportTab=tab.id;loadReport()}}>{tab.label}</button>{/each}<div class="tabs-spacer"></div><button class="button ghost" onclick={downloadCsv}>Export CSV</button><button class="button ghost" onclick={()=>window.print()}>Print / PDF</button></div>
          <div class="panel"><div class="panel-heading"><div><h3>{reportTab==='stock'?'Current stock by store':'Stock transaction history'}</h3><p>Server-side report data · maximum 1,000 rows</p></div></div><DataTable rows={rows} /></div>
        {/if}
      </div>
    </main>
  </div>
{/if}


<script lang="ts">
  import { onMount } from 'svelte'
  import { api } from './lib/api'

  const lookups = [
    { key: 'buildings', label: 'Buildings' },
    { key: 'stores', label: 'Stores' },
    { key: 'departments', label: 'Departments' },
    { key: 'sections', label: 'Sections' },
    { key: 'categories', label: 'Categories' },
    { key: 'employees', label: 'Employees' },
    { key: 'vendors', label: 'Vendors' },
    { key: 'manufacturers', label: 'Manufacturers' },
    { key: 'device-types', label: 'Device Types' },
    { key: 'conditions', label: 'Conditions' },
    { key: 'device-statuses', label: 'Device Statuses' },
    { key: 'movement-types', label: 'Movement Types' },
    { key: 'transaction-purposes', label: 'Transaction Purposes' },
  ]

  let authenticated = $state(false)
  let username = $state('')
  let password = $state('')
  let setupMode = $state(false)
  let authMessage = $state('')
  let selectedLookup = $state('buildings')
  let records = $state<Record<string, unknown>[]>([])
  let nameEn = $state('')
  let nameAr = $state('')
  let code = $state('')
  let location = $state('')
  let notice = $state('')

  onMount(async () => {
    try {
      const me = await api.me()
      authenticated = true
      username = me.username
      await loadRecords()
    } catch {
      authenticated = false
    }
  })

  async function login() {
    authMessage = ''
    try {
      if (setupMode) await api.setup(username, password)
      await api.login(username, password)
      authenticated = true
      password = ''
      await loadRecords()
    } catch (error) {
      authMessage = error instanceof Error ? error.message : 'Authentication failed'
    }
  }

  async function logout() {
    await api.logout()
    authenticated = false
  }

  async function loadRecords() {
    if (!authenticated) return
    try {
      const result = await api.lookup(selectedLookup)
      records = result.items
    } catch (error) {
      notice = error instanceof Error ? error.message : 'Could not load records'
    }
  }

  async function changeLookup(event: Event) {
    selectedLookup = (event.target as HTMLSelectElement).value
    nameEn = ''
    nameAr = ''
    code = ''
    location = ''
    await loadRecords()
  }

  async function createRecord(event: SubmitEvent) {
    event.preventDefault()
    const values: Record<string, unknown> = {
      name_en: nameEn.trim(),
      name_ar: nameAr.trim() || null,
      code: code.trim() || null,
      active: true,
    }
    if (selectedLookup === 'buildings') values.location = location.trim() || null
    if (!values.name_en) {
      if (selectedLookup === 'manufacturers') values.name = nameEn.trim()
      else {
        notice = 'Name is required'
        return
      }
    }
    try {
      await api.createLookup(selectedLookup, values)
      nameEn = ''
      nameAr = ''
      code = ''
      location = ''
      notice = 'Record created'
      await loadRecords()
    } catch (error) {
      notice = error instanceof Error ? error.message : 'Could not create record'
    }
  }

  async function removeRecord(id: unknown) {
    if (!confirm('Deactivate this master record?')) return
    try {
      await api.deleteLookup(selectedLookup, String(id))
      notice = 'Record deactivated'
      await loadRecords()
    } catch (error) {
      notice = error instanceof Error ? error.message : 'Could not deactivate record'
    }
  }
</script>

{#if !authenticated}
  <main class="login-page d-flex align-items-center justify-content-center">
    <form class="card login-card" onsubmit={(event) => { event.preventDefault(); login() }}>
      <div class="card-body p-4">
        <h1 class="h4 mb-3">BRU Store Management</h1>
        <p class="text-secondary">
          {setupMode ? 'Create the initial administrator account.' : 'Sign in to continue.'}
        </p>
        <label class="form-label" for="username">Username</label>
        <input id="username" class="form-control mb-3" bind:value={username} autocomplete="username" required />
        <label class="form-label" for="password">Password</label>
        <input id="password" type="password" class="form-control mb-3" bind:value={password} autocomplete={setupMode ? 'new-password' : 'current-password'} required />
        {#if authMessage}<div class="alert alert-danger py-2">{authMessage}</div>{/if}
        <button class="btn btn-primary w-100" type="submit">{setupMode ? 'Create administrator' : 'Sign in'}</button>
        <button class="btn btn-link w-100 mt-2" type="button" onclick={() => setupMode = !setupMode}>
          {setupMode ? 'Use existing account' : 'Initial setup'}
        </button>
      </div>
    </form>
  </main>
{:else}
  <div class="app-shell">
    <aside class="sidebar bg-dark text-white">
      <div class="p-3 border-bottom border-secondary"><strong>BRU Store</strong></div>
      <nav class="nav flex-column p-2">
        <a class="nav-link text-white-50" href="/">Dashboard</a>
        <a class="nav-link text-white active" href="/master-data">Master Data</a>
        <a class="nav-link text-white-50" href="/inventory">Inventory</a>
        <a class="nav-link text-white-50" href="/procurement">Procurement</a>
        <a class="nav-link text-white-50" href="/reports">Reports</a>
      </nav>
    </aside>
    <main class="main-content">
      <header class="topbar border-bottom px-4 py-3 d-flex justify-content-between align-items-center">
        <h1 class="h4 mb-0">Master Data</h1>
        <div><span class="me-3 text-secondary">{username}</span><button class="btn btn-sm btn-outline-secondary" onclick={logout}>Sign out</button></div>
      </header>
      <div class="container-fluid p-4">
        <div class="row g-3">
          <div class="col-lg-3">
            <label class="form-label" for="lookup">Lookup table</label>
            <select id="lookup" class="form-control" value={selectedLookup} onchange={changeLookup}>
              {#each lookups as lookup}<option value={lookup.key}>{lookup.label}</option>{/each}
            </select>
          </div>
        </div>

        <form class="card mt-4" onsubmit={createRecord}>
          <div class="card-body">
            <h2 class="h5">Add record</h2>
            {#if notice}<div class="alert alert-info py-2">{notice}</div>{/if}
            <div class="row g-3">
              <div class="col-md-4">
                <label class="form-label" for="name-en">Name / English name</label>
                <input id="name-en" class="form-control" bind:value={nameEn} required />
              </div>
              <div class="col-md-3">
                <label class="form-label" for="name-ar">Arabic name</label>
                <input id="name-ar" class="form-control" bind:value={nameAr} dir="rtl" />
              </div>
              <div class="col-md-2">
                <label class="form-label" for="code">Code</label>
                <input id="code" class="form-control" bind:value={code} />
              </div>
              {#if selectedLookup === 'buildings'}
                <div class="col-md-3">
                  <label class="form-label" for="location">Location</label>
                  <input id="location" class="form-control" bind:value={location} />
                </div>
              {/if}
              <div class="col-md-12">
                <button class="btn btn-primary" type="submit">Add</button>
              </div>
            </div>
          </div>
        </form>

        <div class="card mt-4">
          <div class="table-responsive">
            <table class="table table-hover mb-0">
              <thead><tr><th>Name</th><th>Arabic name</th><th>Code</th><th>Active</th><th></th></tr></thead>
              <tbody>
                {#each records as record}
                  <tr>
                    <td>{String(record.name_en ?? record.name ?? '')}</td>
                    <td dir="rtl">{String(record.name_ar ?? '')}</td>
                    <td>{String(record.code ?? '')}</td>
                    <td>{record.active === false ? 'No' : 'Yes'}</td>
                    <td class="text-end"><button class="btn btn-sm btn-outline-danger" onclick={() => removeRecord(record.id)}>Deactivate</button></td>
                  </tr>
                {/each}
                {#if records.length === 0}<tr><td colspan="5" class="text-center text-secondary py-4">No records</td></tr>{/if}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </main>
  </div>
{/if}

<script lang="ts">
  import { onMount } from 'svelte'
  import { api } from './lib/api'

  let apiStatus = $state('Checking...')

  onMount(async () => {
    try {
      const response = await api.health()
      apiStatus = response.status
    } catch {
      apiStatus = 'Unavailable'
    }
  })
</script>

<div class="app-shell">
  <aside class="sidebar bg-dark text-white">
    <div class="p-3 border-bottom border-secondary">
      <strong>BRU Store</strong>
    </div>
    <nav class="nav flex-column p-2">
      <a class="nav-link text-white active" href="/">Dashboard</a>
      <a class="nav-link text-white-50" href="/inventory">Inventory</a>
      <a class="nav-link text-white-50" href="/transactions">Transactions</a>
      <a class="nav-link text-white-50" href="/procurement">Procurement</a>
      <a class="nav-link text-white-50" href="/reports">Reports</a>
      <a class="nav-link text-white-50" href="/administration">Administration</a>
    </nav>
  </aside>

  <main class="main-content">
    <header class="topbar border-bottom px-4 py-3 d-flex justify-content-between align-items-center">
      <h1 class="h4 mb-0">Dashboard</h1>
      <span class="badge text-bg-light">API: {apiStatus}</span>
    </header>
    <div class="container-fluid p-4">
      <div class="row g-3">
        <div class="col-md-3"><div class="card"><div class="card-body"><span class="text-secondary">Devices</span><h2 class="h3 mb-0">-</h2></div></div></div>
        <div class="col-md-3"><div class="card"><div class="card-body"><span class="text-secondary">Consumables</span><h2 class="h3 mb-0">-</h2></div></div></div>
        <div class="col-md-3"><div class="card"><div class="card-body"><span class="text-secondary">Stores</span><h2 class="h3 mb-0">-</h2></div></div></div>
        <div class="col-md-3"><div class="card"><div class="card-body"><span class="text-secondary">Employees</span><h2 class="h3 mb-0">-</h2></div></div></div>
      </div>
      <div class="card mt-4">
        <div class="card-body">
          <h2 class="h5">Foundation ready</h2>
          <p class="text-secondary mb-0">Phase 2 establishes the application shell and infrastructure. Business modules will be added after the foundation is verified.</p>
        </div>
      </div>
    </div>
  </main>
</div>

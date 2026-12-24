<script lang="ts">
  type Row = Record<string, unknown>
  type RowAction = { label: string; value: string; danger?: boolean }
  let { rows, onDeactivate, onEdit, actions, onAction }: {
    rows: Row[]
    onDeactivate?: (id: unknown) => void
    onEdit?: (row: Row) => void
    actions?: (row: Row) => RowAction[]
    onAction?: (row: Row, action: string) => void
  } = $props()

  function display(key: string, value: unknown): string {
    if (value === null || value === undefined || value === '') return '—'
    if (key.endsWith('_at') || key.endsWith('_date')) return new Date(String(value)).toLocaleString()
    if (typeof value === 'object') return JSON.stringify(value)
    return String(value)
  }
</script>

<section class="panel table-panel"><div class="table-wrap"><table><thead><tr>
  {#if rows.length}{#each Object.keys(rows[0]) as key}<th>{key.replaceAll('_', ' ').toUpperCase()}</th>{/each}{/if}
  {#if onDeactivate || onEdit || actions}<th></th>{/if}
</tr></thead><tbody>
  {#each rows as row}
    <tr>
      {#each Object.keys(rows[0] ?? {}) as key}<td>{display(key, row[key])}</td>{/each}
      {#if onDeactivate || onEdit || actions}<td class="text-right">
        {#if onEdit}<button class="button ghost small" onclick={() => onEdit?.(row)}>Edit</button>{/if}
        {#if actions}{#each actions(row) as action}<button class={action.danger ? 'button danger small' : 'button ghost small'} onclick={() => onAction?.(row, action.value)}>{action.label}</button>{/each}{/if}
        {#if onDeactivate}<button class="button danger small" onclick={() => onDeactivate?.(row.id)}>Deactivate</button>{/if}
      </td>{/if}
    </tr>
  {/each}
  {#if rows.length === 0}<tr><td colspan="8" class="empty-state">No records to display</td></tr>{/if}
</tbody></table></div></section>

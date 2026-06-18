const app = document.getElementById('app')
const itemsEl = document.getElementById('items')
const orderBtn = document.getElementById('order')
const closeBtn = document.getElementById('close')
const totalEl = document.getElementById('total')
const categoriesEl = document.getElementById('categories')
const basketEl = document.getElementById('basket')
const ordersApp = document.getElementById('ordersApp')
const ordersListEl = document.getElementById('ordersList')
const ordersCloseBtn = document.getElementById('ordersClose')
const ticketApp = document.getElementById('ticketApp')
const ticketItemsEl = document.getElementById('ticketItems')

const DEFAULT_UI = {
  Transform: { x: 0, y: 0, scale: 1.0 },
  Panel: { width: 362, height: 688, padTop: 60, padX: 16, padBottom: 100 }
}
let uiState = JSON.parse(JSON.stringify(DEFAULT_UI))

function clamp(n, min, max) { return Math.max(min, Math.min(max, n)) }

function applyCss() {
  const r = document.documentElement
  r.style.setProperty('--ui-x', `${uiState.Transform.x}px`)
  r.style.setProperty('--ui-y', `${uiState.Transform.y}px`)
  r.style.setProperty('--zoom-level', String(uiState.Transform.scale))
  r.style.setProperty('--panel-w', `${uiState.Panel.width}px`)
  r.style.setProperty('--panel-h', `${uiState.Panel.height}px`)
  r.style.setProperty('--panel-pad-top', `${uiState.Panel.padTop}px`)
  r.style.setProperty('--panel-pad-x', `${uiState.Panel.padX}px`)
  r.style.setProperty('--panel-pad-bottom', `${uiState.Panel.padBottom}px`)
}

function setUiFromPayload(payload) {
  const inUi = (payload && payload.ui) ? payload.ui : payload
  if (!inUi) return

  const t = inUi.Transform || inUi.transform || {}
  const p = inUi.Panel || inUi.panel || {}

  uiState.Transform.x = Number(t.x ?? uiState.Transform.x) || 0
  uiState.Transform.y = Number(t.y ?? uiState.Transform.y) || 0
  uiState.Transform.scale = clamp(Number(t.scale ?? uiState.Transform.scale) || 1.0, 0.1, 5.0)

  uiState.Panel.width = clamp(Number(p.width ?? uiState.Panel.width) || 362, 100, 2000)
  uiState.Panel.height = clamp(Number(p.height ?? uiState.Panel.height) || 688, 100, 2500)
  uiState.Panel.padTop = clamp(Number(p.padTop ?? uiState.Panel.padTop) || 0, 0, 2000)
  uiState.Panel.padX = clamp(Number(p.padX ?? uiState.Panel.padX) || 0, 0, 2000)
  uiState.Panel.padBottom = clamp(Number(p.padBottom ?? uiState.Panel.padBottom) || 0, 0, 2000)

  const panelEl = document.getElementById('appPanel')
  if (panelEl) {
    if (inUi.ShowKioskBackground === false) {
      panelEl.classList.add('no-bg')
    } else {
      panelEl.classList.remove('no-bg')
    }
  }

  applyCss()
}

document.addEventListener('DOMContentLoaded', () => {
  try { app.classList.add('hidden') } catch(_){ }
  try { ordersApp.classList.add('hidden') } catch(_){ }
  applyCss()
})

let state = { categories: [], active: 0, basket: [] }
let lastOrders = []
const ordersFilters = { status: 'all', search: '', compact: false }

function updateTotal() {
  const total = state.basket.reduce((s, it) => s + (it.qty || 0) * (it.price || 0), 0)
  totalEl.textContent = `${total.toFixed(2)}$`
}

function renderCategories() {
  categoriesEl.innerHTML = ''
  state.categories.forEach((c, i) => {
    const li = document.createElement('li')
    li.textContent = c.label || c.name || `Cat gorie ${i+1}`
    if (i === state.active) li.classList.add('active')
    li.onclick = () => { state.active = i; renderCategories(); renderItems() }
    categoriesEl.appendChild(li)
  })
}

function renderItems() {
  itemsEl.innerHTML = ''
  const cat = state.categories[state.active] || { items: [] }
  ;(cat.items || []).forEach((it) => {
    const row = document.createElement('div')
    row.className = 'item-row'

    const img = document.createElement('img')
    img.className = 'thumb'
    img.src = it.image || getImage(it)
    img.onerror = () => { img.style.display = 'none' }

    const label = document.createElement('div')
    label.className = 'label'
    label.textContent = it.label

    const price = document.createElement('div')
    price.className = 'price'
    price.textContent = `${it.price}$`

    const add = document.createElement('button')
    add.className = 'add'
    add.textContent = 'Ajouter'
    add.onclick = () => {
      const idx = state.basket.findIndex(b => b.name === it.name)
      if (idx >= 0) state.basket[idx].qty += 1
      else state.basket.push({ name: it.name, label: it.label, price: it.price, qty: 1 })
      renderBasket()
    }

    row.appendChild(img)
    row.appendChild(label)
    row.appendChild(price)
    row.appendChild(add)
    itemsEl.appendChild(row)
  })
  updateTotal()
}

function renderBasket() {
  basketEl.innerHTML = ''
  state.basket.forEach((it, idx) => {
    const row = document.createElement('div')
    row.className = 'basket-row'

    const name = document.createElement('div')
    name.textContent = `${it.label} x${it.qty}`

    const controls = document.createElement('div')
    controls.className = 'basket-controls'

    const minus = document.createElement('button')
    minus.className = 'basket-btn'
    minus.textContent = '-'
    minus.onclick = () => { it.qty = Math.max(0, it.qty - 1); if (it.qty === 0) state.basket.splice(idx,1); renderBasket() }

    const plus = document.createElement('button')
    plus.className = 'basket-btn'
    plus.textContent = '+'
    plus.onclick = () => { it.qty += 1; renderBasket() }

    controls.appendChild(minus)
    controls.appendChild(plus)
    row.appendChild(name)
    row.appendChild(controls)
    basketEl.appendChild(row)
  })
  updateTotal()
}

window.addEventListener('message', (e) => {
  const data = e.data
  if (data.action === 'open') {
    setUiFromPayload(data.ui)
    const menu = Array.isArray(data.menu) ? data.menu : [{ label: 'Produits', items: (data.items || []) }]
    state = { categories: menu, active: 0, basket: [] }
    app.classList.remove('hidden')
    app.style.display = 'flex'
    renderCategories()
    renderItems()
    renderBasket()
  }
  if (data.action === 'openOrders') {
    ordersApp.classList.remove('hidden')
    ordersApp.style.display = 'flex'
    lastOrders = (data.orders || [])
    renderOrders(lastOrders)
  }
  if (data.action === 'updateOrders') {
    lastOrders = (data.orders || [])
    renderOrders(lastOrders)
  }
  if (data.action === 'close') {
    app.classList.add('hidden')
    ordersApp.classList.add('hidden')
    app.style.display = 'none'
    ordersApp.style.display = 'none'
  }
  if (data.action === 'openTicket') {
    const t = data.ticket || {}
    ticketApp.classList.remove('hidden')
    ticketApp.style.display = 'flex'
    
    // Récupération des données (support nouveau format plat et ancien format nested)
    const id = t.ticketId || t.id || '?'
    const methodRaw = t.paymentMethod || t.method || 'cash'
    const date = t.orderDate || t.date || new Date().toLocaleString()
    const items = t.orderItems || t.items || []
    const totalRaw = t.orderTotal || t.total || 0

    // Header
    const method = (methodRaw === 'cash' ? 'ESPECES' : 'CB')
    document.getElementById('ticketMethod').textContent = `${method} ${id}`
    document.getElementById('ticketNum').textContent = `CMD #${id}`
    document.getElementById('ticketDate').textContent = date
    
    // Items
    ticketItemsEl.innerHTML = ''
    items.forEach(it => {
        const row = document.createElement('div')
        row.className = 'ticket-item-row'
        
        const q = document.createElement('span')
        q.textContent = it.qty
        
        const n = document.createElement('span')
        n.textContent = it.label
        
        const p = document.createElement('span')
        p.textContent = (it.price * it.qty).toFixed(2)
        
        row.appendChild(q)
        row.appendChild(n)
        row.appendChild(p)
        ticketItemsEl.appendChild(row)
    })
    
    // Totals
    const total = parseFloat(totalRaw).toFixed(2) + '$'
    document.getElementById('ticketTotal').textContent = total
    document.getElementById('ticketTotal2').textContent = total
    document.getElementById('ticketPaymentType').textContent = method
  }
})

orderBtn.onclick = () => {
  const selected = state.basket.filter(i => (i.qty || 0) > 0)
  fetch(`https://${GetParentResourceName()}/submitOrder`, { method: 'POST', body: JSON.stringify({ items: selected }) })
}

closeBtn.onclick = () => { fetch(`https://${GetParentResourceName()}/close`, { method: 'POST', body: '{}' }) }
ordersCloseBtn.onclick = () => { fetch(`https://${GetParentResourceName()}/closeOrders`, { method: 'POST', body: '{}' }) }
const ordersRefreshBtn = document.getElementById('ordersRefresh')
const ordersSearchInput = document.getElementById('ordersSearch')
const filterButtons = document.querySelectorAll('.ordf')

if (ordersRefreshBtn) {
  ordersRefreshBtn.onclick = () => { fetch(`https://${GetParentResourceName()}/refreshOrders`, { method: 'POST', body: '{}' }) }
}
if (ticketApp) {
    ticketApp.onclick = (e) => {
        if (e.target === ticketApp) {
            ticketApp.classList.add('hidden')
            ticketApp.style.display = 'none'
            fetch(`https://${GetParentResourceName()}/closeTicket`, { method: 'POST', body: '{}' })
        }
    }
}
if (ordersSearchInput) {
  ordersSearchInput.oninput = (e) => { ordersFilters.search = e.target.value || ''; renderOrders(lastOrders) }
}
if (filterButtons && filterButtons.forEach) {
  filterButtons.forEach(btn => {
    btn.onclick = () => {
      document.querySelectorAll('.ordf').forEach(b => b.classList.remove('active'))
      btn.classList.add('active')
      ordersFilters.status = btn.dataset.filter || 'all'
      renderOrders(lastOrders)
    }
  })
}

window.addEventListener('keydown', (e) => { 
  if (e.key === 'Escape') { 
    try { closeBtn.click() } catch(_){} 
    try { ordersCloseBtn.click() } catch(_){}
    // Fermer aussi le ticket avec Echap si ouvert
    if (ticketApp && !ticketApp.classList.contains('hidden')) {
      ticketApp.classList.add('hidden')
      ticketApp.style.display = 'none'
      fetch(`https://${GetParentResourceName()}/closeTicket`, { method: 'POST', body: '{}' })
    }
  }
  // Fermer le ticket avec Retour Arrière (Backspace)
  if (e.key === 'Backspace') {
    if (ticketApp && !ticketApp.classList.contains('hidden')) {
      ticketApp.classList.add('hidden')
      ticketApp.style.display = 'none'
      fetch(`https://${GetParentResourceName()}/closeTicket`, { method: 'POST', body: '{}' })
    }
  }
})

function slugify(name) { return String(name || '').toLowerCase().replace(/[^a-z0-9]+/g,'_').replace(/^_|_$/g,'') }
function getImage(it) { return `img/${slugify(it.name)}.png` }

function renderOrders(list) {
  ordersListEl.innerHTML = ''
  const search = (ordersFilters.search || '').toLowerCase()
  const statusFilter = ordersFilters.status || 'all'
  const filtered = (list || []).filter(o => {
    const itemsText = (o.items || []).map(i => `${i.label} x${i.qty}`).join(', ').toLowerCase()
    const hay = `#${o.id} ${itemsText} ${(o.status || '')}`.toLowerCase()
    const matchSearch = search === '' || hay.includes(search)
    const matchStatus = statusFilter === 'all' || (o.status || 'en_attente') === statusFilter
    return matchSearch && matchStatus
  })
  filtered.forEach(o => {
    const row = document.createElement('div')
    row.className = 'order-row'

    const id = document.createElement('div')
    id.className = 'order-id'
    id.textContent = `#${o.id}`


    const actions = document.createElement('div')
    actions.className = 'order-actions'

    if (o.status === 'en_attente') {
      const acc = document.createElement('button')
      acc.className = 'order-btn take'
      acc.textContent = 'Prendre'
      acc.onclick = () => { fetch(`https://${GetParentResourceName()}/acceptOrder`, { method: 'POST', body: JSON.stringify({ id: o.id }) }) }
      actions.appendChild(acc)
    } else if (o.status === 'en_cours') {
      const ready = document.createElement('button')
      ready.className = 'order-btn ready'
      ready.textContent = 'Prête'
      ready.onclick = () => { fetch(`https://${GetParentResourceName()}/readyOrder`, { method: 'POST', body: JSON.stringify({ id: o.id }) }) }
      actions.appendChild(ready)
    }

    const del = document.createElement('button')
    del.className = 'order-btn delete'
    del.textContent = (o.status === 'prete') ? 'Terminer' : 'Annuler'
    del.onclick = () => { fetch(`https://${GetParentResourceName()}/deleteOrder`, { method: 'POST', body: JSON.stringify({ id: o.id }) }) }
    actions.appendChild(del)

    if (o.status === 'prete') {
      const chip = document.createElement('div')
    chip.className = 'status-chip prete'
    chip.textContent = 'PRÊTE'
    actions.appendChild(chip)
  }

  const info = document.createElement('div')
    info.className = 'order-info'
    const itemsEl = document.createElement('div')
    itemsEl.className = 'order-items'
    ;(o.items || []).forEach(i => {
      const chipEl = document.createElement('div')
      chipEl.className = 'order-item-chip'
      const img = document.createElement('img')
      img.className = 'chip-thumb'
      img.src = (i.image || getImage({ name: i.name }))
      img.onerror = () => { img.style.display = 'none' }
      const label = document.createElement('span')
      label.textContent = `${i.label} x${i.qty}`
      chipEl.appendChild(img)
      chipEl.appendChild(label)
      itemsEl.appendChild(chipEl)
    })
    const timeEl = document.createElement('div')
    timeEl.className = 'order-time'
    timeEl.textContent = new Date((o.createdAt || 0) * 1000).toLocaleTimeString('fr-FR')
    info.appendChild(itemsEl)
    info.appendChild(timeEl)

    row.appendChild(id)
    row.appendChild(info)
    row.appendChild(actions)
    ordersListEl.appendChild(row)
  })
}

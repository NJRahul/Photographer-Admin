// ─── Config ───────────────────────────────────────────────────────────────────
const API = 'https://photographer-backend-hfvm.onrender.com/api';

const NAV = [
  { id: 'dashboard',     label: 'Dashboard',          icon: 'dashboard' },
  { id: 'bookings',      label: 'Bookings',            icon: 'calendar_today' },
  { id: 'customers',     label: 'Customer Management', icon: 'people' },
  { id: 'providers',     label: 'Providers',           icon: 'photo_camera' },
  { id: 'categories',    label: 'Categories',          icon: 'category' },
  { id: 'subcategories', label: 'Sub Categories',      icon: 'account_tree' },
  { id: 'services',      label: 'Service & Addons',    icon: 'room_service' },
  { id: 'banners',       label: 'Banner Management',   icon: 'image' },
  { id: 'coupons',       label: 'Coupon Management',   icon: 'local_offer' },
  { id: 'payments',      label: 'Payment Management',  icon: 'payments' },
];

// ─── State ────────────────────────────────────────────────────────────────────
let sidebarCollapsed = false;
window.__exportRows = [];   // set by each page before export

// ─── API ──────────────────────────────────────────────────────────────────────
async function req(path, opts = {}) {
  const res = await fetch(API + path, {
    headers: { 'Content-Type': 'application/json' },
    ...opts,
    body: opts.body !== undefined ? JSON.stringify(opts.body) : undefined,
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.error || 'Request failed');
  return data;
}
const get   = p        => req(p);
const post  = (p, b)   => req(p, { method: 'POST',   body: b });
const patch = (p, b)   => req(p, { method: 'PATCH',  body: b });
const del   = p        => req(p, { method: 'DELETE' });

// ─── Helpers ──────────────────────────────────────────────────────────────────
function fmtDate(ts) {
  if (!ts) return '—';
  return new Date(ts).toLocaleDateString('en-IN', { day: '2-digit', month: 'short', year: 'numeric' });
}
function fmtCur(n)  { return '₹' + Number(n || 0).toLocaleString('en-IN'); }
function fv(id)     { return (document.getElementById(id)?.value ?? '').trim(); }
function fc(id)     { return document.getElementById(id)?.checked ?? false; }

function badge(status) {
  return `<span class="badge badge-${status}">${status}</span>`;
}
function activeBadge(active) {
  return `<span class="badge badge-${active ? 'active' : 'inactive'}">${active ? 'Active' : 'Inactive'}</span>`;
}

// ─── Sidebar toggle ───────────────────────────────────────────────────────────
function toggleSidebar() {
  sidebarCollapsed = !sidebarCollapsed;
  document.getElementById('sidebar').classList.toggle('collapsed', sidebarCollapsed);
  document.getElementById('sidebar-toggle-icon').textContent =
    sidebarCollapsed ? 'menu' : 'menu_open';
}

// ─── Toast ────────────────────────────────────────────────────────────────────
function toast(msg, type = 'success') {
  const t = document.createElement('div');
  t.className = `toast toast-${type}`;
  t.textContent = msg;
  document.getElementById('toast-container').appendChild(t);
  requestAnimationFrame(() => t.classList.add('show'));
  setTimeout(() => { t.classList.remove('show'); setTimeout(() => t.remove(), 300); }, 2800);
}

// ─── Modal ────────────────────────────────────────────────────────────────────
function openModal(title, bodyHtml, onSave, saveLabel = 'Save') {
  document.getElementById('modal-title').textContent = title;
  document.getElementById('modal-body').innerHTML = bodyHtml;
  document.getElementById('modal-save').textContent = saveLabel;
  document.getElementById('modal-save').onclick = onSave;
  document.getElementById('modal').classList.add('open');
  document.getElementById('modal-overlay').classList.add('open');
}
function closeModal() {
  document.getElementById('modal').classList.remove('open');
  document.getElementById('modal-overlay').classList.remove('open');
}

// ─── Export ───────────────────────────────────────────────────────────────────
function toggleExport(btn) {
  const wrap = btn.closest('.export-wrap');
  const isOpen = wrap.classList.contains('open');
  document.querySelectorAll('.export-wrap.open').forEach(w => w.classList.remove('open'));
  if (!isOpen) {
    wrap.classList.add('open');
    document.addEventListener('click', function close(e) {
      if (!wrap.contains(e.target)) { wrap.classList.remove('open'); document.removeEventListener('click', close); }
    });
  }
}

function dlBlob(content, filename, type) {
  const a = document.createElement('a');
  a.href = URL.createObjectURL(new Blob([content], { type }));
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  URL.revokeObjectURL(a.href);
}

function exportCSV(name) {
  const rows = window.__exportRows;
  if (!rows?.length) { toast('No data to export', 'error'); return; }
  const keys = Object.keys(rows[0]);
  const csv = [
    keys.join(','),
    ...rows.map(r => keys.map(k => `"${String(r[k] ?? '').replace(/"/g, '""')}"`).join(','))
  ].join('\n');
  dlBlob('﻿' + csv, `${name}.csv`, 'text/csv;charset=utf-8');
  toast('Exported as CSV');
}

function exportXLS(name) {
  const rows = window.__exportRows;
  if (!rows?.length) { toast('No data to export', 'error'); return; }
  const keys = Object.keys(rows[0]);
  const thr = keys.map(k => `<th>${k}</th>`).join('');
  const tbd = rows.map(r => '<tr>' + keys.map(k => `<td>${r[k] ?? ''}</td>`).join('') + '</tr>').join('');
  const html = `<html xmlns:o="urn:schemas-microsoft-com:office:office" xmlns:x="urn:schemas-microsoft-com:office:excel"><head><meta charset="UTF-8"></head><body><table><thead><tr>${thr}</tr></thead><tbody>${tbd}</tbody></table></body></html>`;
  dlBlob(html, `${name}.xls`, 'application/vnd.ms-excel');
  toast('Exported as XLS');
}

function exportPDF(name) {
  const rows = window.__exportRows;
  if (!rows?.length) { toast('No data to export', 'error'); return; }
  const keys = Object.keys(rows[0]);
  const thr = keys.map(k => `<th>${k}</th>`).join('');
  const tbd = rows.map(r => '<tr>' + keys.map(k => `<td>${r[k] ?? ''}</td>`).join('') + '</tr>').join('');
  const win = window.open('', '_blank');
  win.document.write(`<!DOCTYPE html><html><head><title>${name}</title>
    <style>
      body { font-family: Arial, sans-serif; padding: 24px; }
      h2   { color: #2C2C2C; margin-bottom: 16px; font-size: 16px; }
      table { border-collapse: collapse; width: 100%; font-size: 12px; }
      th { background: #3E93E8; color: #fff; padding: 8px 10px; text-align: left; }
      td { padding: 7px 10px; border-bottom: 1px solid #eee; }
      tr:nth-child(even) td { background: #F8F9FB; }
    </style></head><body>
    <h2>${name}</h2>
    <table><thead><tr>${thr}</tr></thead><tbody>${tbd}</tbody></table>
    <script>window.onload=()=>{ window.print(); }<\/script>
  </body></html>`);
  win.document.close();
  toast('PDF print dialog opened');
}

// ─── Toolbar builder (consistent layout for every page) ───────────────────────
function toolbar({ pills = [], searchId = '', addHtml = '', exportName = '' }) {
  const pillsHtml = pills.length
    ? `<div class="pill-filters" id="pill-group">${pills.map(p =>
        `<button class="pill ${p.active ? 'active' : ''}" data-val="${p.val}" onclick="__pillClick(this)">${p.label}</button>`
      ).join('')}</div>`
    : '';

  const searchHtml = searchId
    ? `<div class="search-box">
        <span class="material-icons">search</span>
        <input id="${searchId}" placeholder="Search…" oninput="__tableSearch()" />
       </div>`
    : '';

  const exportHtml = exportName
    ? `<div class="export-wrap">
        <button class="btn btn-outline btn-sm" onclick="toggleExport(this)">
          <span class="material-icons">download</span> Export
        </button>
        <div class="export-menu">
          <div class="export-item csv" onclick="exportCSV('${exportName}')">
            <span class="material-icons">description</span> Export CSV
          </div>
          <div class="export-item xls" onclick="exportXLS('${exportName}')">
            <span class="material-icons">grid_on</span> Export XLS
          </div>
          <div class="export-item pdf" onclick="exportPDF('${exportName}')">
            <span class="material-icons">picture_as_pdf</span> Export PDF
          </div>
        </div>
       </div>`
    : '';

  return `
    <div class="page-toolbar">
      <div class="toolbar-left">${pillsHtml}</div>
      <div class="toolbar-right">${searchHtml}${addHtml}${exportHtml}</div>
    </div>`;
}

// Pill click — each page overrides window.__onPillChange
window.__onPillChange = () => {};
function __pillClick(el) {
  document.querySelectorAll('#pill-group .pill').forEach(p => p.classList.remove('active'));
  el.classList.add('active');
  window.__onPillChange(el.dataset.val);
}

// Search — each page overrides window.__onSearch
window.__onSearch = () => {};
function __tableSearch() {
  const q = document.querySelector('.search-box input')?.value.toLowerCase() || '';
  window.__onSearch(q);
}

// ─── Router ───────────────────────────────────────────────────────────────────
function navigate(page) {
  document.getElementById('page-title').textContent =
    NAV.find(n => n.id === page)?.label || page;
  document.querySelectorAll('.nav-item').forEach(el =>
    el.classList.toggle('active', el.dataset.page === page)
  );
  const content = document.getElementById('content');
  content.innerHTML = `<div class="loading-state"><span class="material-icons spin">sync</span><p>Loading…</p></div>`;
  PAGES[page]?.().catch(e => {
    content.innerHTML = `<div class="loading-state"><span class="material-icons" style="color:var(--red)">error_outline</span><p>${e.message}</p></div>`;
  });
}

// ════════════════════════════════════════════════════════════════════════════════
// DASHBOARD
// ════════════════════════════════════════════════════════════════════════════════
async function pageDashboard() {
  const [stats, bookings] = await Promise.all([get('/stats'), get('/bookings')]);
  document.getElementById('content').innerHTML = `
    <div class="stat-grid">
      <div class="stat-card">
        <div class="stat-icon" style="background:#E3F2FD"><span class="material-icons" style="color:#1565C0">calendar_today</span></div>
        <div><div class="stat-value">${stats.totalBookings}</div><div class="stat-label">Total Bookings</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background:#E8F5E9"><span class="material-icons" style="color:#2E7D32">payments</span></div>
        <div><div class="stat-value">${fmtCur(stats.totalRevenue)}</div><div class="stat-label">Total Revenue</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background:#FFF3E0"><span class="material-icons" style="color:#E65100">people</span></div>
        <div><div class="stat-value">${stats.totalCustomers}</div><div class="stat-label">Customers</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background:#F3E5F5"><span class="material-icons" style="color:#7B1FA2">photo_camera</span></div>
        <div><div class="stat-value">${stats.totalPhotographers}</div><div class="stat-label">Providers</div></div>
      </div>
    </div>
    <div class="status-row">
      <div class="mini-stat"><div class="mini-val" style="color:#E65100">${stats.requested}</div><div class="mini-label">Requested</div></div>
      <div class="mini-stat"><div class="mini-val" style="color:#1565C0">${stats.confirmed}</div><div class="mini-label">Confirmed</div></div>
      <div class="mini-stat"><div class="mini-val" style="color:#2E7D32">${stats.completed}</div><div class="mini-label">Completed</div></div>
      <div class="mini-stat"><div class="mini-val" style="color:#B71C1C">${stats.cancelled}</div><div class="mini-label">Cancelled</div></div>
      <div class="mini-stat"><div class="mini-val" style="color:#616161">${stats.rejected}</div><div class="mini-label">Rejected</div></div>
    </div>
    <div class="card">
      <div class="card-header">
        <h3>Recent Bookings</h3>
        <button class="btn-link" onclick="navigate('bookings')">View All →</button>
      </div>
      <div class="table-wrap">
        <table>
          <thead><tr><th>ID</th><th>Customer</th><th>Photographer</th><th>Category</th><th>Shoot Date</th><th>Amount</th><th>Status</th></tr></thead>
          <tbody>
            ${bookings.slice(0, 6).map(b => `<tr>
              <td><code>${b.id}</code></td><td>${b.customerName || '—'}</td>
              <td>${b.photographerName || '—'}</td><td>${b.category || '—'}</td>
              <td>${b.shootDate || fmtDate(b.createdAt)}</td>
              <td class="fw-600">${fmtCur(b.total)}</td><td>${badge(b.status)}</td>
            </tr>`).join('') || '<tr class="empty-row"><td colspan="7">No bookings yet</td></tr>'}
          </tbody>
        </table>
      </div>
    </div>`;
}

// ════════════════════════════════════════════════════════════════════════════════
// BOOKINGS  (full CRUD)
// ════════════════════════════════════════════════════════════════════════════════
async function pageBookings() {
  let [bookings, customers, photographers, categories] = await Promise.all([
    get('/bookings'), get('/customers'), get('/photographers'), get('/categories'),
  ]);
  let filterStatus = 'all';
  let searchQ = '';

  function filtered() {
    return bookings
      .filter(b => filterStatus === 'all' || b.status === filterStatus)
      .filter(b => !searchQ || (b.id + b.customerName + b.photographerName + b.category + b.status).toLowerCase().includes(searchQ));
  }

  const PRICE_VISIBLE = ['confirmed', 'completed'];

  function syncExport() {
    window.__exportRows = filtered().map(b => ({
      ID: b.id, Customer: b.customerName || '', Photographer: b.photographerName || '',
      Category: b.category || '', 'Shoot Date': b.shootDate || '', Location: b.location || '',
      Amount: PRICE_VISIBLE.includes(b.status) ? (b.total || 0) : '—', Status: b.status, Created: fmtDate(b.createdAt),
    }));
  }

  function bookingForm(b = {}) {
    const custOpts = customers.map(c => `<option value="${c.id}" ${b.customerId === c.id ? 'selected' : ''}>${c.name}</option>`).join('');
    const photOpts = `<option value="">— Unassigned —</option>` + photographers.map(p => `<option value="${p.id}" ${b.photographerId === p.id ? 'selected' : ''}>${p.name}</option>`).join('');
    const catOpts  = categories.map(c => `<option value="${c.name}" ${b.category === c.name ? 'selected' : ''}>${c.name}</option>`).join('');
    const statOpts = ['requested','confirmed','completed','cancelled','rejected']
      .map(s => `<option value="${s}" ${b.status === s ? 'selected' : ''}>${s.charAt(0).toUpperCase()+s.slice(1)}</option>`).join('');
    return `
      <div class="form-row">
        <div class="form-group"><label>Customer</label><select class="form-control" id="f-cust">${custOpts}</select></div>
        <div class="form-group"><label>Photographer</label><select class="form-control" id="f-phot">${photOpts}</select></div>
      </div>
      <div class="form-row">
        <div class="form-group"><label>Category</label><select class="form-control" id="f-cat">${catOpts}</select></div>
        <div class="form-group"><label>Status</label><select class="form-control" id="f-status">${statOpts}</select></div>
      </div>
      <div class="form-row">
        <div class="form-group"><label>Shoot Date</label><input class="form-control" type="date" id="f-date" value="${b.shootDate || ''}" /></div>
        <div class="form-group"><label>Total (₹)</label><input class="form-control" type="number" id="f-total" value="${b.total || ''}" /></div>
      </div>
      <div class="form-group"><label>Location</label><input class="form-control" id="f-loc" value="${b.location || ''}" placeholder="City / Venue" /></div>`;
  }

  function render() {
    const rows = filtered();
    syncExport();
    document.getElementById('bk-body').innerHTML = rows.map(b => `<tr>
      <td><code>${b.id}</code></td>
      <td>${b.customerName || '—'}</td>
      <td>${b.photographerName || '—'}</td>
      <td>${b.category || '—'}</td>
      <td>${b.shootDate || '—'}</td>
      <td>${b.location || '—'}</td>
      <td class="fw-600">${PRICE_VISIBLE.includes(b.status) ? fmtCur(b.total) : '—'}</td>
      <td>${badge(b.status)}</td>
      <td>${fmtDate(b.createdAt)}</td>
      <td>
        <div class="actions">
          <button class="btn-icon" title="Edit" onclick="editBooking('${b.id}')"><span class="material-icons">edit</span></button>
          <button class="btn-icon" title="Delete" onclick="deleteBooking('${b.id}')"><span class="material-icons" style="color:var(--red)">delete_outline</span></button>
        </div>
      </td>
    </tr>`).join('') || '<tr class="empty-row"><td colspan="10">No bookings found</td></tr>';
  }

  const statuses = ['all','requested','confirmed','completed','cancelled','rejected'];
  document.getElementById('content').innerHTML = `
    <div class="card">
      ${toolbar({
        pills: statuses.map(s => ({ val: s, label: s.charAt(0).toUpperCase()+s.slice(1), active: s === 'all' })),
        searchId: 'bk-search',
        addHtml: `<button class="btn btn-primary btn-sm" onclick="addBooking()"><span class="material-icons">add</span> Add Booking</button>`,
        exportName: 'bookings',
      })}
      <div class="table-wrap">
        <table>
          <thead><tr><th>ID</th><th>Customer</th><th>Photographer</th><th>Category</th><th>Shoot Date</th><th>Location</th><th>Amount</th><th>Status</th><th>Created</th><th>Actions</th></tr></thead>
          <tbody id="bk-body"></tbody>
        </table>
      </div>
    </div>`;

  window.__onPillChange = (val) => { filterStatus = val; render(); };
  window.__onSearch     = (q)   => { searchQ = q; render(); };

  window.addBooking = () => {
    openModal('Add Booking', bookingForm(), async () => {
      const custId = fv('f-cust');
      const photId = fv('f-phot');
      const cust = customers.find(c => c.id === custId);
      const phot = photographers.find(p => p.id === photId);
      await post('/bookings', {
        customerId: custId, customerName: cust?.name || '',
        photographerId: photId || null, photographerName: phot?.name || null,
        category: fv('f-cat'), shootDate: fv('f-date'),
        location: fv('f-loc'), total: +fv('f-total'),
        status: fv('f-status') || 'requested',
      });
      bookings = await get('/bookings'); toast('Booking created'); closeModal(); render();
    });
  };

  window.editBooking = (id) => {
    const b = bookings.find(b => b.id === id);
    openModal('Edit Booking', bookingForm(b), async () => {
      const custId = fv('f-cust');
      const photId = fv('f-phot');
      const cust = customers.find(c => c.id === custId);
      const phot = photographers.find(p => p.id === photId);
      await patch(`/bookings/${id}`, {
        customerId: custId, customerName: cust?.name || '',
        photographerId: photId || null, photographerName: phot?.name || null,
        category: fv('f-cat'), shootDate: fv('f-date'),
        location: fv('f-loc'), total: +fv('f-total'), status: fv('f-status'),
      });
      bookings = await get('/bookings'); toast('Booking updated'); closeModal(); render();
    });
  };

  window.deleteBooking = async (id) => {
    if (!confirm('Delete this booking permanently?')) return;
    await del(`/bookings/${id}`);
    bookings = await get('/bookings'); toast('Booking deleted'); render();
  };

  render();
}

// ════════════════════════════════════════════════════════════════════════════════
// CUSTOMERS  (full CRUD)
// ════════════════════════════════════════════════════════════════════════════════
async function pageCustomers() {
  let [customers, bookings] = await Promise.all([get('/customers'), get('/bookings')]);
  let searchQ = '';

  function bkCount(id) { return bookings.filter(b => b.customerId === id).length; }
  function totalSales(id) { return bookings.filter(b => b.customerId === id && b.status === 'completed').reduce((s, b) => s + (b.total || 0), 0); }

  function filtered() {
    return customers.filter(c =>
      !searchQ || (c.name + c.email + (c.phone || '')).toLowerCase().includes(searchQ)
    );
  }

  function syncExport() {
    window.__exportRows = filtered().map(c => ({
      Name: c.name, Email: c.email, Phone: c.phone || '',
      Bookings: bkCount(c.id), 'Total Sales': fmtCur(totalSales(c.id)), Joined: fmtDate(c.joinedAt),
    }));
  }

  function custForm(c = {}) {
    return `
      <div class="form-row">
        <div class="form-group"><label>Full Name</label><input class="form-control" id="f-name" value="${c.name || ''}" placeholder="Full name" /></div>
        <div class="form-group"><label>Phone</label><input class="form-control" id="f-phone" value="${c.phone || ''}" placeholder="10-digit number" /></div>
      </div>
      <div class="form-group"><label>Email</label><input class="form-control" id="f-email" type="email" value="${c.email || ''}" placeholder="email@example.com" ${c.id ? 'readonly style="opacity:0.6"' : ''} /></div>
      ${!c.id ? `<div class="form-group"><label>Password</label><input class="form-control" id="f-pass" type="password" placeholder="Set password" /></div>` : ''}`;
  }

  function render() {
    const rows = filtered();
    syncExport();
    document.getElementById('cust-body').innerHTML = rows.map((c, i) => `<tr>
      <td>${i + 1}</td>
      <td class="fw-600">${c.name}</td>
      <td>${c.email}</td>
      <td>${c.phone || '—'}</td>
      <td>${bkCount(c.id)}</td>
      <td class="fw-600">${fmtCur(totalSales(c.id))}</td>
      <td>${fmtDate(c.joinedAt)}</td>
      <td>${c.banned ? '<span class="badge badge-banned">Banned</span>' : activeBadge(true)}</td>
      <td>
        <div class="actions">
          <button class="btn-icon" title="Edit" onclick="editCustomer('${c.id}')"><span class="material-icons">edit</span></button>
          ${c.banned
            ? `<button class="btn-icon" title="Unban" onclick="unbanUser('customer','${c.id}','${c.name.replace(/'/g,"\\'")}')"><span class="material-icons" style="color:var(--green)">lock_open</span></button>`
            : `<button class="btn-icon" title="Ban" onclick="banCust('${c.id}','${c.name.replace(/'/g,"\\'")}')"><span class="material-icons" style="color:var(--red)">block</span></button>`}
          <button class="btn-icon" title="Delete" onclick="deleteCustomer('${c.id}')"><span class="material-icons" style="color:var(--red)">delete_outline</span></button>
        </div>
      </td>
    </tr>`).join('') || '<tr class="empty-row"><td colspan="9">No customers found</td></tr>';
  }

  document.getElementById('content').innerHTML = `
    <div class="card">
      ${toolbar({
        searchId: 'cust-search',
        addHtml: `<button class="btn btn-primary btn-sm" onclick="addCustomer()"><span class="material-icons">add</span> Add Customer</button>`,
        exportName: 'customers',
      })}
      <div class="table-wrap">
        <table>
          <thead><tr><th>#</th><th>Name</th><th>Email</th><th>Phone</th><th>Bookings</th><th>Total Sales</th><th>Joined</th><th>Status</th><th>Actions</th></tr></thead>
          <tbody id="cust-body"></tbody>
        </table>
      </div>
    </div>`;

  window.__onSearch = (q) => { searchQ = q; render(); };

  window.addCustomer = () => {
    openModal('Add Customer', custForm(), async () => {
      await post('/auth/signup', { name: fv('f-name'), email: fv('f-email'), password: fv('f-pass'), phone: fv('f-phone') });
      customers = await get('/customers'); toast('Customer added'); closeModal(); render();
    });
  };

  window.editCustomer = (id) => {
    const c = customers.find(c => c.id === id);
    openModal('Edit Customer', custForm(c), async () => {
      await patch(`/customers/${id}`, { name: fv('f-name'), phone: fv('f-phone') });
      customers = await get('/customers'); toast('Customer updated'); closeModal(); render();
    });
  };

  window.deleteCustomer = async (id) => {
    if (!confirm('Delete this customer?')) return;
    await del(`/customers/${id}`);
    customers = await get('/customers'); toast('Customer deleted'); render();
  };

  window.banCust = (id, name) => banUser('customer', id, name);

  render();
}

// ════════════════════════════════════════════════════════════════════════════════
// PROVIDERS  (full CRUD with stepper)
// ════════════════════════════════════════════════════════════════════════════════
async function pageProviders() {
  let [providers, bookings] = await Promise.all([get('/photographers'), get('/bookings')]);
  let filterStatus = 'all';
  let searchQ = '';

  function filtered() {
    return providers
      .filter(p => {
        if (filterStatus === 'all') return true;
        if (filterStatus === 'banned') return p.banned === true;
        if (filterStatus === 'active') return p.banned !== true && p.active !== false;
        if (filterStatus === 'inactive') return p.banned !== true && p.active === false;
        return true;
      })
      .filter(p => !searchQ || (p.name + p.email + (p.contactPerson||'') + (p.specializations||[]).join()).toLowerCase().includes(searchQ));
  }

  function syncExport() {
    window.__exportRows = filtered().map(p => ({
      Name: p.name, 'Contact Person': p.contactPerson||'', Email: p.email, Phone: p.phone||'',
      Categories: (p.categories||[]).join(', '),
      Services: (p.services||[]).length,
      Rating: p.rating||0, Bookings: p.totalBookings||0,
      Status: p.banned ? 'Banned' : p.active!==false ? 'Active' : 'Inactive',
    }));
  }

  function statusBadge(p) {
    if (p.banned) return `<span class="badge badge-banned">Banned</span>`;
    return activeBadge(p.active !== false);
  }

  function render() {
    const rows = filtered();
    syncExport();
    document.getElementById('prov-body').innerHTML = rows.map((p, i) => `<tr>
      <td>${i + 1}</td>
      <td>
        <div style="display:flex;align-items:center;gap:8px">
          ${p.imageUrl ? `<img src="${p.imageUrl}" style="width:32px;height:32px;border-radius:50%;object-fit:cover" />` : `<div style="width:32px;height:32px;border-radius:50%;background:var(--blue-light);color:var(--blue);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:13px">${(p.name||'?')[0]}</div>`}
          <span class="fw-600">${p.name}</span>
        </div>
      </td>
      <td>${p.contactPerson||'—'}</td>
      <td>${p.email}</td>
      <td>${(p.categories||[]).map(c=>`<span class="spec-tag">${c}</span>`).join('')||'—'}</td>
      <td style="font-size:12px">${(p.services||[]).length} svc / ${(p.addons||[]).length} addon</td>
      <td>${statusBadge(p)}</td>
      <td>
        <div class="actions">
          <button class="btn-icon" title="View" onclick="viewProvider('${p.id}')"><span class="material-icons">visibility</span></button>
          <button class="btn-icon" title="Edit" onclick="openProviderStepper(${JSON.stringify(p).replace(/"/g,'&quot;')})"><span class="material-icons">edit</span></button>
          ${p.banned
            ? `<button class="btn-icon" title="Unban" onclick="unbanUser('photographer','${p.id}','${p.name.replace(/'/g,"\\'")}')"><span class="material-icons" style="color:var(--green)">lock_open</span></button>`
            : `<button class="btn-icon" title="Ban" onclick="banUser('photographer','${p.id}','${p.name.replace(/'/g,"\\'")}')"><span class="material-icons" style="color:var(--red)">block</span></button>`}
          <button class="btn-icon" title="Delete" onclick="deleteProvider('${p.id}')"><span class="material-icons" style="color:var(--red)">delete_outline</span></button>
        </div>
      </td>
    </tr>`).join('') || '<tr class="empty-row"><td colspan="8">No providers found</td></tr>';
  }

  document.getElementById('content').innerHTML = `
    <div class="card">
      ${toolbar({
        pills: [
          { val: 'all',      label: 'All',      active: true },
          { val: 'active',   label: 'Active',   active: false },
          { val: 'inactive', label: 'Inactive', active: false },
          { val: 'banned',   label: 'Banned',   active: false },
        ],
        searchId: 'prov-search',
        addHtml: `<button class="btn btn-primary btn-sm" onclick="openProviderStepper()"><span class="material-icons">add</span> Add Provider</button>`,
        exportName: 'providers',
      })}
      <div class="table-wrap">
        <table>
          <thead><tr><th>#</th><th>Studio</th><th>Contact Person</th><th>Email</th><th>Categories</th><th>Services</th><th>Status</th><th>Actions</th></tr></thead>
          <tbody id="prov-body"></tbody>
        </table>
      </div>
    </div>`;

  window.__onPillChange = (val) => { filterStatus = val; render(); };
  window.__onSearch     = (q)   => { searchQ = q; render(); };

  window.deleteProvider = async (id) => {
    if (!confirm('Delete this provider?')) return;
    await del(`/photographers/${id}`);
    providers = await get('/photographers'); toast('Provider deleted'); render();
  };

  render();
}

// ─── Provider Stepper ─────────────────────────────────────────────────────────
let _sp = {}; // stepper state

const STEP_LABELS = ['Basic Info', 'Services', 'Addons', 'Photos', 'Videos'];

function openProviderStepper(existing = null) {
  _sp = {
    step: 1,
    editId: existing?.id || null,
    data: existing ? { ...existing } : {
      name: '', contactPerson: '', email: '', phone: '',
      categories: [], about: '', imageUrl: null,
      services: [], addons: [],
      portfolioPhotos: [], portfolioVideos: [],
      active: true, passwordSet: false,
    },
    _cats: [], _svcs: [], _addons: [],
  };
  document.getElementById('prov-stepper-title').textContent = existing ? 'Edit Provider' : 'Add Provider';
  document.getElementById('prov-stepper-overlay').classList.add('open');
  Promise.all([get('/categories'), get('/services'), get('/addons')]).then(([cats, svcs, addons]) => {
    _sp._cats = cats.filter(c => c.active !== false);
    _sp._svcs = svcs.filter(s => s.active !== false);
    _sp._addons = addons.filter(a => a.active !== false);
    _renderStep();
  });
}

function closeProviderStepper() {
  document.getElementById('prov-stepper-overlay').classList.remove('open');
}

function _renderStepIndicators() {
  const el = document.getElementById('step-indicators');
  el.innerHTML = STEP_LABELS.map((lbl, i) => {
    const n = i + 1;
    const cls = n < _sp.step ? 'done' : n === _sp.step ? 'active' : '';
    return `<div class="step-ind ${cls}">
      <div class="step-circle">${n < _sp.step ? '' : n}</div>
      <div class="step-label">${lbl}</div>
    </div>`;
  }).join('');
  document.getElementById('step-count').textContent = `Step ${_sp.step} of 5`;
  document.getElementById('step-back-btn').style.visibility = _sp.step === 1 ? 'hidden' : '';
  document.getElementById('step-next-btn').textContent = _sp.step === 5 ? '✓ Save Provider' : 'Next →';
}

function _collectStep() {
  switch (_sp.step) {
    case 1:
      _sp.data.name          = fv('sp-name');
      _sp.data.contactPerson = fv('sp-contact');
      _sp.data.email         = fv('sp-email');
      _sp.data.phone         = fv('sp-phone');
      _sp.data.about         = fv('sp-about');
      // categories collected via _sp.data.categories (mutated by click handlers)
      // imageUrl collected via upload handlers
      break;
    case 2:
      // services prices collected via input handlers into _sp.data.services
      break;
    case 3:
      // addons prices collected via input handlers into _sp.data.addons
      break;
    case 4: case 5: break; // photos/videos collected on upload
  }
}

async function stepNext() {
  _collectStep();
  if (_sp.step === 1 && !_sp.data.name.trim()) { toast('Studio name is required', 'error'); return; }
  if (_sp.step === 1 && !_sp.editId && !_sp.data.email.trim()) { toast('Email is required', 'error'); return; }
  if (_sp.step === 5) { await _saveProvider(); return; }
  _sp.step++;
  _renderStep();
}

function stepBack() {
  _collectStep();
  if (_sp.step > 1) { _sp.step--; _renderStep(); }
}

function _renderStep() {
  _renderStepIndicators();
  const body = document.getElementById('prov-step-body');
  switch (_sp.step) {
    case 1: body.innerHTML = _step1Html(); _attachStep1(); break;
    case 2: body.innerHTML = _step2Html(); _attachStep2(); break;
    case 3: body.innerHTML = _step3Html(); _attachStep3(); break;
    case 4: body.innerHTML = _step4Html(); _attachStep4(); break;
    case 5: body.innerHTML = _step5Html(); _attachStep5(); break;
  }
}

function _step1Html() {
  const d = _sp.data;
  const catTags = _sp._cats.map(c =>
    `<div class="ms-option ${(d.categories||[]).includes(c.name) ? 'selected' : ''}" data-cat="${c.name}" onclick="_toggleCat(this)">${c.name}</div>`
  ).join('');
  const imgPreview = d.imageUrl
    ? `<img src="${d.imageUrl}" style="width:80px;height:80px;object-fit:cover;border-radius:8px;margin-bottom:8px;display:block" />`
    : '';
  return `
    <div class="form-row">
      <div class="form-group"><label>Studio Name *</label><input class="form-control" id="sp-name" value="${d.name||''}" placeholder="e.g. Rudimax Studio" /></div>
      <div class="form-group"><label>Contact Person</label><input class="form-control" id="sp-contact" value="${d.contactPerson||''}" placeholder="Full name" /></div>
    </div>
    <div class="form-row">
      <div class="form-group"><label>Email *</label><input class="form-control" id="sp-email" type="email" value="${d.email||''}" ${d.id?'readonly style="opacity:0.6"':''} placeholder="studio@example.com" /></div>
      <div class="form-group"><label>Phone</label><input class="form-control" id="sp-phone" value="${d.phone||''}" placeholder="10-digit number" /></div>
    </div>
    <div class="form-group">
      <label>Categories Offered</label>
      <div class="ms-options" id="cat-ms">${catTags}</div>
    </div>
    <div class="form-group"><label>About Company</label><textarea class="form-control" id="sp-about" rows="3" placeholder="Brief description of the studio…">${d.about||d.bio||''}</textarea></div>
    <div class="form-group">
      <label>Provider Image</label>
      ${imgPreview}
      <input type="file" id="sp-img-file" accept="image/png,image/jpeg" class="form-control" style="padding:6px" />
    </div>`;
}

function _attachStep1() {
  const inp = document.getElementById('sp-img-file');
  if (!inp) return;
  inp.onchange = async (e) => {
    const file = e.target.files[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = async (ev) => {
      try {
        const up = await post('/upload', { data: ev.target.result });
        _sp.data.imageUrl = up.url;
        toast('Image uploaded');
      } catch(err) { toast(err.message || 'Upload failed', 'error'); }
    };
    reader.readAsDataURL(file);
  };
}

function _toggleCat(el) {
  el.classList.toggle('selected');
  const cat = el.dataset.cat;
  if (!_sp.data.categories) _sp.data.categories = [];
  const idx = _sp.data.categories.indexOf(cat);
  if (idx >= 0) _sp.data.categories.splice(idx, 1);
  else _sp.data.categories.push(cat);
}

function _step2Html() {
  const provSvcs = _sp.data.services || [];
  return `
    <p style="font-size:13px;color:var(--muted);margin-bottom:16px">Select the services you offer and set your price per hour for each.</p>
    ${_sp._svcs.map(s => {
      const existing = provSvcs.find(ps => ps.id === s.id);
      const selected = !!existing;
      return `<div class="cb-option ${selected ? 'selected' : ''}" id="svc-row-${s.id}" onclick="_toggleSvc('${s.id}','${s.name}',this)">
        <input type="checkbox" ${selected ? 'checked' : ''} onclick="event.stopPropagation()" onchange="_toggleSvc('${s.id}','${s.name}',this.closest('.cb-option'))" />
        <span>${s.name}</span>
        ${selected ? `<div style="display:flex;align-items:center;gap:6px;margin-left:auto">
          <span style="font-size:12px;color:var(--muted)">₹/hr</span>
          <input type="number" class="svc-price-inp" id="svc-price-${s.id}" value="${existing?.pricePerHour||''}" placeholder="0" style="width:90px;padding:5px 8px;border:1.5px solid var(--border);border-radius:6px;font-size:13px" onclick="event.stopPropagation()" />
        </div>` : ''}
      </div>`;
    }).join('')}`;
}

function _attachStep2() {
  // price inputs update _sp.data.services in real time
  document.querySelectorAll('.svc-price-inp').forEach(inp => {
    inp.oninput = () => {
      const id = inp.id.replace('svc-price-', '');
      const svc = _sp.data.services.find(s => s.id === id);
      if (svc) svc.pricePerHour = parseFloat(inp.value) || 0;
    };
  });
}

function _toggleSvc(id, name, el) {
  el.classList.toggle('selected');
  const selected = el.classList.contains('selected');
  if (!_sp.data.services) _sp.data.services = [];
  if (selected) {
    if (!_sp.data.services.find(s => s.id === id)) {
      _sp.data.services.push({ id, name, pricePerHour: 0 });
    }
    el.innerHTML = `<input type="checkbox" checked onclick="event.stopPropagation()" onchange="_toggleSvc('${id}','${name}',this.closest('.cb-option'))" />
      <span>${name}</span>
      <div style="display:flex;align-items:center;gap:6px;margin-left:auto">
        <span style="font-size:12px;color:var(--muted)">₹/hr</span>
        <input type="number" class="svc-price-inp" id="svc-price-${id}" value="" placeholder="0" style="width:90px;padding:5px 8px;border:1.5px solid var(--border);border-radius:6px;font-size:13px" onclick="event.stopPropagation()" />
      </div>`;
    document.getElementById(`svc-price-${id}`).oninput = function() {
      const svc = _sp.data.services.find(s => s.id === id);
      if (svc) svc.pricePerHour = parseFloat(this.value) || 0;
    };
  } else {
    _sp.data.services = _sp.data.services.filter(s => s.id !== id);
    el.innerHTML = `<input type="checkbox" onclick="event.stopPropagation()" onchange="_toggleSvc('${id}','${name}',this.closest('.cb-option'))" /><span>${name}</span>`;
  }
}

function _step3Html() {
  const provAddons = _sp.data.addons || [];
  return `
    <p style="font-size:13px;color:var(--muted);margin-bottom:16px">Select the add-ons you offer and set your price for each.</p>
    ${_sp._addons.map(a => {
      const existing = provAddons.find(pa => pa.id === a.id);
      const selected = !!existing;
      return `<div class="cb-option ${selected ? 'selected' : ''}" id="addon-row-${a.id}" onclick="_toggleAddon('${a.id}','${a.name}',this)">
        <input type="checkbox" ${selected ? 'checked' : ''} onclick="event.stopPropagation()" onchange="_toggleAddon('${a.id}','${a.name}',this.closest('.cb-option'))" />
        <span>${a.name}</span>
        ${selected ? `<div style="display:flex;align-items:center;gap:6px;margin-left:auto">
          <span style="font-size:12px;color:var(--muted)">₹</span>
          <input type="number" class="addon-price-inp" id="addon-price-${a.id}" value="${existing?.price||''}" placeholder="0" style="width:90px;padding:5px 8px;border:1.5px solid var(--border);border-radius:6px;font-size:13px" onclick="event.stopPropagation()" />
        </div>` : ''}
      </div>`;
    }).join('')}`;
}

function _attachStep3() {
  document.querySelectorAll('.addon-price-inp').forEach(inp => {
    inp.oninput = () => {
      const id = inp.id.replace('addon-price-', '');
      const addon = _sp.data.addons.find(a => a.id === id);
      if (addon) addon.price = parseFloat(inp.value) || 0;
    };
  });
}

function _toggleAddon(id, name, el) {
  el.classList.toggle('selected');
  const selected = el.classList.contains('selected');
  if (!_sp.data.addons) _sp.data.addons = [];
  if (selected) {
    if (!_sp.data.addons.find(a => a.id === id)) {
      _sp.data.addons.push({ id, name, price: 0 });
    }
    el.innerHTML = `<input type="checkbox" checked onclick="event.stopPropagation()" onchange="_toggleAddon('${id}','${name}',this.closest('.cb-option'))" />
      <span>${name}</span>
      <div style="display:flex;align-items:center;gap:6px;margin-left:auto">
        <span style="font-size:12px;color:var(--muted)">₹</span>
        <input type="number" class="addon-price-inp" id="addon-price-${id}" value="" placeholder="0" style="width:90px;padding:5px 8px;border:1.5px solid var(--border);border-radius:6px;font-size:13px" onclick="event.stopPropagation()" />
      </div>`;
    document.getElementById(`addon-price-${id}`).oninput = function() {
      const addon = _sp.data.addons.find(a => a.id === id);
      if (addon) addon.price = parseFloat(this.value) || 0;
    };
  } else {
    _sp.data.addons = _sp.data.addons.filter(a => a.id !== id);
    el.innerHTML = `<input type="checkbox" onclick="event.stopPropagation()" onchange="_toggleAddon('${id}','${name}',this.closest('.cb-option'))" /><span>${name}</span>`;
  }
}

function _step4Html() {
  const photos = _sp.data.portfolioPhotos || [];
  return `
    <p style="font-size:13px;color:var(--muted);margin-bottom:16px">Upload portfolio photos that will be shown to customers.</p>
    <div class="portfolio-grid" id="photo-grid">
      ${photos.map((url, i) => `
        <div class="portfolio-thumb">
          <img src="${url}" />
          <button class="remove-btn" onclick="_removePhoto(${i})">✕</button>
        </div>`).join('')}
      <label class="upload-add-btn" for="photo-upload">
        <span class="material-icons">add_photo_alternate</span>
        <span>Add Photo</span>
      </label>
    </div>
    <input type="file" id="photo-upload" accept="image/png,image/jpeg" multiple style="display:none" />`;
}

function _attachStep4() {
  document.getElementById('photo-upload').onchange = async (e) => {
    for (const file of e.target.files) {
      const reader = new FileReader();
      await new Promise(resolve => {
        reader.onload = async (ev) => {
          try {
            const up = await post('/upload', { data: ev.target.result });
            if (!_sp.data.portfolioPhotos) _sp.data.portfolioPhotos = [];
            _sp.data.portfolioPhotos.push(up.url);
          } catch(_) {}
          resolve();
        };
        reader.readAsDataURL(file);
      });
    }
    document.getElementById('prov-step-body').innerHTML = _step4Html();
    _attachStep4();
  };
}

window._removePhoto = (i) => {
  _sp.data.portfolioPhotos.splice(i, 1);
  document.getElementById('prov-step-body').innerHTML = _step4Html();
  _attachStep4();
};

function _step5Html() {
  const videos = _sp.data.portfolioVideos || [];
  return `
    <p style="font-size:13px;color:var(--muted);margin-bottom:16px">Upload portfolio videos that will be shown to customers.</p>
    <div class="portfolio-grid" id="video-grid">
      ${videos.map((url, i) => `
        <div class="portfolio-thumb">
          <video src="${url}" muted></video>
          <button class="remove-btn" onclick="_removeVideo(${i})">✕</button>
        </div>`).join('')}
      <label class="upload-add-btn" for="video-upload">
        <span class="material-icons">video_call</span>
        <span>Add Video</span>
      </label>
    </div>
    <input type="file" id="video-upload" accept="video/mp4,video/webm,video/quicktime" multiple style="display:none" />`;
}

function _attachStep5() {
  document.getElementById('video-upload').onchange = async (e) => {
    for (const file of e.target.files) {
      if (file.size > 50 * 1024 * 1024) { toast('Video too large (max 50 MB)', 'error'); continue; }
      const reader = new FileReader();
      await new Promise(resolve => {
        reader.onload = async (ev) => {
          try {
            const up = await post('/upload', { data: ev.target.result });
            if (!_sp.data.portfolioVideos) _sp.data.portfolioVideos = [];
            _sp.data.portfolioVideos.push(up.url);
          } catch(_) {}
          resolve();
        };
        reader.readAsDataURL(file);
      });
    }
    document.getElementById('prov-step-body').innerHTML = _step5Html();
    _attachStep5();
  };
}

window._removeVideo = (i) => {
  _sp.data.portfolioVideos.splice(i, 1);
  document.getElementById('prov-step-body').innerHTML = _step5Html();
  _attachStep5();
};

async function _saveProvider() {
  const btn = document.getElementById('step-next-btn');
  btn.disabled = true; btn.textContent = 'Saving…';
  try {
    const payload = { ...(_sp.data) };
    if (_sp.editId) {
      await patch(`/photographers/${_sp.editId}`, payload);
      toast('Provider updated');
    } else {
      await post('/photographers', payload);
      toast('Provider created');
    }
    closeProviderStepper();
    navigate('providers'); // refresh
  } catch (e) {
    toast(e.message || 'Save failed', 'error');
    btn.disabled = false; btn.textContent = '✓ Save Provider';
  }
}

// ─── View Provider ────────────────────────────────────────────────────────────
async function viewProvider(id) {
  const p = await get(`/photographers/${id}`);
  const photoGrid = (p.portfolioPhotos||[]).length
    ? `<div class="portfolio-grid">${(p.portfolioPhotos).map(u => `<div class="portfolio-thumb"><img src="${u}" /></div>`).join('')}</div>`
    : '<p style="font-size:12px;color:var(--muted)">No photos uploaded</p>';
  const videoGrid = (p.portfolioVideos||[]).length
    ? `<div class="portfolio-grid">${(p.portfolioVideos).map(u => `<div class="portfolio-thumb"><video src="${u}" controls style="width:100%;height:100%;object-fit:cover"></video></div>`).join('')}</div>`
    : '<p style="font-size:12px;color:var(--muted)">No videos uploaded</p>';
  const svcRows = (p.services||[]).length
    ? (p.services).map(s => `<div class="service-pricing-row"><span>${s.name}</span><span class="fw-600">₹${s.pricePerHour}/hr</span></div>`).join('')
    : '<p style="font-size:12px;color:var(--muted)">No services configured</p>';
  const addonRows = (p.addons||[]).length
    ? (p.addons).map(a => `<div class="service-pricing-row"><span>${a.name}</span><span class="fw-600">₹${a.price}</span></div>`).join('')
    : '<p style="font-size:12px;color:var(--muted)">No addons configured</p>';

  openModal(`Provider — ${p.name}`, `
    <div style="display:flex;gap:16px;align-items:flex-start;margin-bottom:20px">
      ${p.imageUrl ? `<img src="${p.imageUrl}" class="prov-avatar-lg" />` : `<div class="prov-avatar-lg" style="background:var(--blue-light);display:flex;align-items:center;justify-content:center;font-size:28px;font-weight:700;color:var(--blue)">${(p.name||'?')[0]}</div>`}
      <div style="flex:1">
        <div style="font-size:16px;font-weight:700">${p.name}</div>
        <div style="font-size:12px;color:var(--muted)">${p.email}</div>
        ${p.banned ? `<span class="badge badge-banned" style="margin-top:4px;display:inline-block">Banned</span>` : ''}
      </div>
    </div>
    <div class="prov-view-section">
      <h4>Basic Info</h4>
      <div class="prov-view-row"><span class="prov-view-label">Contact Person</span><span class="prov-view-val">${p.contactPerson||'—'}</span></div>
      <div class="prov-view-row"><span class="prov-view-label">Phone</span><span class="prov-view-val">${p.phone||'—'}</span></div>
      <div class="prov-view-row"><span class="prov-view-label">About</span><span class="prov-view-val" style="white-space:pre-wrap">${p.about||p.bio||'—'}</span></div>
      <div class="prov-view-row"><span class="prov-view-label">Categories</span><span class="prov-view-val">${(p.categories||[]).map(c=>`<span class="spec-tag">${c}</span>`).join('')||'—'}</span></div>
      <div class="prov-view-row"><span class="prov-view-label">Rating</span><span class="prov-view-val">★ ${p.rating||'—'}</span></div>
      <div class="prov-view-row"><span class="prov-view-label">Joined</span><span class="prov-view-val">${fmtDate(p.joinedAt)}</span></div>
    </div>
    <div class="prov-view-section">
      <h4>Services & Pricing</h4>
      ${svcRows}
    </div>
    <div class="prov-view-section">
      <h4>Add-Ons & Pricing</h4>
      ${addonRows}
    </div>
    <div class="prov-view-section">
      <h4>Portfolio Photos</h4>
      ${photoGrid}
    </div>
    <div class="prov-view-section">
      <h4>Portfolio Videos</h4>
      ${videoGrid}
    </div>
  `, null, 'Close');
  document.getElementById('modal-save').style.display = 'none';
}

// ─── Ban / Unban ──────────────────────────────────────────────────────────────
const BAN_REASONS = [
  'Fraudulent Activity',
  'Abusive Behavior',
  'Policy Violation',
  'Repeated No-Show',
  'Fake Information',
];

function banUser(type, id, name) {
  openModal(`Ban ${type === 'photographer' ? 'Provider' : 'Customer'}: ${name}`, `
    <p style="font-size:13px;color:var(--muted);margin-bottom:14px">Select a reason for banning this account. The user will not be able to login.</p>
    <div class="ban-reason-list">
      ${BAN_REASONS.map((r, i) => `
        <div class="ban-reason-item" id="ban-r-${i}" onclick="__selectBanReason(${i}, this)">
          <input type="radio" name="ban-reason" value="${r}" id="ban-rb-${i}" />
          <span>${r}</span>
        </div>`).join('')}
      <div class="ban-reason-item" id="ban-r-other" onclick="__selectBanReason('other', this)">
        <input type="radio" name="ban-reason" value="other" id="ban-rb-other" />
        <span>Other</span>
      </div>
    </div>
    <div id="other-reason-wrap" style="display:none">
      <textarea class="form-control" id="ban-other-text" rows="2" placeholder="Describe the reason…"></textarea>
    </div>`,
  async () => {
    const checked = document.querySelector('input[name="ban-reason"]:checked');
    if (!checked) { toast('Please select a reason', 'error'); return; }
    let reason = checked.value === 'other' ? fv('ban-other-text') : checked.value;
    if (!reason.trim()) { toast('Please specify a reason', 'error'); return; }
    await patch(`/${type === 'photographer' ? 'photographers' : 'customers'}/${id}/ban`, { reason });
    toast(`Account banned`);
    closeModal();
    navigate(type === 'photographer' ? 'providers' : 'customers');
  }, 'Ban Account');
}

window.__selectBanReason = (i, el) => {
  document.querySelectorAll('.ban-reason-item').forEach(e => e.classList.remove('selected'));
  el.classList.add('selected');
  const rb = el.querySelector('input[type=radio]');
  if (rb) rb.checked = true;
  document.getElementById('other-reason-wrap').style.display = i === 'other' ? 'block' : 'none';
};

async function unbanUser(type, id, name) {
  if (!confirm(`Unban "${name}"? They will be able to login again.`)) return;
  await patch(`/${type === 'photographer' ? 'photographers' : 'customers'}/${id}/unban`, {});
  toast('Account unbanned');
  navigate(type === 'photographer' ? 'providers' : 'customers');
}

// ════════════════════════════════════════════════════════════════════════════════
// CATEGORIES
// ════════════════════════════════════════════════════════════════════════════════
async function pageCategories() {
  let categories = await get('/categories');
  let searchQ = '';

  function filtered() {
    return categories.filter(c => !searchQ || c.name.toLowerCase().includes(searchQ));
  }

  function syncExport() {
    window.__exportRows = filtered().map(c => ({
      Name: c.name,
      'Image URL': c.imageUrl || '',
      'Sub Categories': c.subCount || 0,
      Status: c.active !== false ? 'Active' : 'Inactive',
    }));
  }

  function catForm(c = {}) {
    const currentImg = c.imageUrl
      ? `<div style="margin-bottom:10px">
           <img src="${c.imageUrl}" style="width:102px;height:102px;object-fit:cover;border-radius:8px;display:block" alt="Current image" />
           <div style="font-size:11px;color:var(--muted);margin-top:4px">Current image</div>
         </div>`
      : '';
    return `
      <div class="form-group">
        <label>Category Name</label>
        <input class="form-control" id="f-name" value="${c.name || ''}" placeholder="e.g. Wedding" />
      </div>
      <div class="form-group">
        <label>Category Image <span style="color:var(--muted);font-size:11px">(PNG or JPEG · min 102 × 102 px)</span></label>
        ${currentImg}
        <input class="form-control" id="f-img" type="file" accept="image/png,image/jpeg" style="padding:6px" />
        <img id="img-preview" alt="Preview" style="display:none;width:102px;height:102px;object-fit:cover;border-radius:8px;margin-top:8px;border:2px solid var(--blue)" />
      </div>
      <div class="form-group">
        <label class="form-check"><input type="checkbox" id="f-active" ${c.active !== false ? 'checked' : ''}><span>Active</span></label>
      </div>`;
  }

  function attachImgHandler(onPick) {
    const input = document.getElementById('f-img');
    if (!input) return;
    input.onchange = (e) => {
      const file = e.target.files[0];
      if (!file) { onPick(null); return; }
      if (!['image/png', 'image/jpeg'].includes(file.type)) {
        toast('Only PNG and JPEG images are allowed', 'error');
        e.target.value = '';
        return;
      }
      const reader = new FileReader();
      reader.onload = (ev) => {
        const img = new Image();
        img.onload = () => {
          if (img.width < 102 || img.height < 102) {
            toast(`Image must be at least 102 × 102 px (uploaded: ${img.width} × ${img.height})`, 'error');
            e.target.value = '';
            document.getElementById('img-preview').style.display = 'none';
            onPick(null);
            return;
          }
          const preview = document.getElementById('img-preview');
          preview.src = ev.target.result;
          preview.style.display = 'block';
          onPick(ev.target.result);
        };
        img.src = ev.target.result;
      };
      reader.readAsDataURL(file);
    };
  }

  function render() {
    syncExport();
    document.getElementById('cat-body').innerHTML = filtered().map((c, i) => `<tr>
      <td>${i + 1}</td>
      <td style="display:flex;align-items:center;gap:10px;padding:10px 12px">
        ${c.imageUrl
          ? `<img src="${c.imageUrl}" style="width:44px;height:44px;object-fit:cover;border-radius:6px;flex-shrink:0" />`
          : `<div style="width:44px;height:44px;border-radius:6px;background:var(--bg);display:flex;align-items:center;justify-content:center;flex-shrink:0"><span class="material-icons" style="color:var(--muted);font-size:20px">image_not_supported</span></div>`}
        <span class="fw-600">${c.name}</span>
      </td>
      <td>${c.subCount || 0}</td>
      <td>${activeBadge(c.active !== false)}</td>
      <td>${fmtDate(c.createdAt)}</td>
      <td><div class="actions">
        <button class="btn-icon" onclick="editCat('${c.id}')"><span class="material-icons">edit</span></button>
        <button class="btn-icon" onclick="deleteCat('${c.id}')"><span class="material-icons" style="color:var(--red)">delete_outline</span></button>
      </div></td>
    </tr>`).join('') || '<tr class="empty-row"><td colspan="6">No categories</td></tr>';
  }

  document.getElementById('content').innerHTML = `
    <div class="card">
      ${toolbar({
        searchId: 'cat-search',
        addHtml: `<button class="btn btn-primary btn-sm" onclick="addCat()"><span class="material-icons">add</span> Add Category</button>`,
        exportName: 'categories',
      })}
      <div class="table-wrap">
        <table>
          <thead><tr><th>#</th><th>Name</th><th>Sub Categories</th><th>Status</th><th>Created</th><th>Actions</th></tr></thead>
          <tbody id="cat-body"></tbody>
        </table>
      </div>
    </div>`;

  window.__onSearch = (q) => { searchQ = q; render(); };

  window.addCat = () => {
    let pendingDataUrl = null;
    openModal('Add Category', catForm(), async () => {
      let imageUrl = null;
      if (pendingDataUrl) {
        const up = await post('/upload', { data: pendingDataUrl });
        imageUrl = up.url;
      }
      await post('/categories', { name: fv('f-name'), imageUrl, active: fc('f-active') });
      categories = await get('/categories');
      toast('Category added');
      closeModal();
      render();
    });
    attachImgHandler((url) => { pendingDataUrl = url; });
  };

  window.editCat = (id) => {
    const c = categories.find(c => c.id === id);
    let pendingDataUrl = null;
    openModal('Edit Category', catForm(c), async () => {
      let imageUrl = c.imageUrl || null;
      if (pendingDataUrl) {
        const up = await post('/upload', { data: pendingDataUrl });
        imageUrl = up.url;
      }
      await patch(`/categories/${id}`, { name: fv('f-name'), imageUrl, active: fc('f-active') });
      categories = await get('/categories');
      toast('Updated');
      closeModal();
      render();
    });
    attachImgHandler((url) => { pendingDataUrl = url; });
  };

  window.deleteCat = async (id) => {
    if (!confirm('Delete category?')) return;
    await del(`/categories/${id}`);
    categories = await get('/categories');
    toast('Deleted');
    render();
  };

  render();
}

// ════════════════════════════════════════════════════════════════════════════════
// SUBCATEGORIES
// ════════════════════════════════════════════════════════════════════════════════
async function pageSubcategories() {
  let [subs, cats] = await Promise.all([get('/subcategories'), get('/categories')]);
  let filterCat = 'all';
  let searchQ = '';

  function filtered() {
    return subs
      .filter(s => filterCat === 'all' || s.categoryId === filterCat)
      .filter(s => !searchQ || (s.name + s.categoryName).toLowerCase().includes(searchQ));
  }
  function syncExport() {
    window.__exportRows = filtered().map(s => ({ Name: s.name, Category: s.categoryName || '', Status: s.active !== false ? 'Active' : 'Inactive' }));
  }
  function subForm(s = {}) {
    return `
      <div class="form-group"><label>Name</label><input class="form-control" id="f-name" value="${s.name || ''}" /></div>
      <div class="form-group"><label>Category</label>
        <select class="form-control" id="f-catid">
          ${cats.map(c => `<option value="${c.id}" ${s.categoryId === c.id ? 'selected' : ''}>${c.name}</option>`).join('')}
        </select>
      </div>
      <div class="form-group"><label class="form-check"><input type="checkbox" id="f-active" ${s.active !== false ? 'checked' : ''}><span>Active</span></label></div>`;
  }
  function render() {
    syncExport();
    document.getElementById('sub-body').innerHTML = filtered().map((s, i) => `<tr>
      <td>${i + 1}</td><td class="fw-600">${s.name}</td><td>${s.categoryName || '—'}</td>
      <td>${activeBadge(s.active !== false)}</td>
      <td><div class="actions">
        <button class="btn-icon" onclick="editSub('${s.id}')"><span class="material-icons">edit</span></button>
        <button class="btn-icon" onclick="deleteSub('${s.id}')"><span class="material-icons" style="color:var(--red)">delete_outline</span></button>
      </div></td>
    </tr>`).join('') || '<tr class="empty-row"><td colspan="5">No sub categories</td></tr>';
  }

  const pillList = [{ val: 'all', label: 'All', active: true }, ...cats.map(c => ({ val: c.id, label: c.name, active: false }))];
  document.getElementById('content').innerHTML = `
    <div class="card">
      ${toolbar({
        pills: pillList,
        searchId: 'sub-search',
        addHtml: `<button class="btn btn-primary btn-sm" onclick="addSub()"><span class="material-icons">add</span> Add Sub Category</button>`,
        exportName: 'subcategories',
      })}
      <div class="table-wrap">
        <table>
          <thead><tr><th>#</th><th>Name</th><th>Category</th><th>Status</th><th>Actions</th></tr></thead>
          <tbody id="sub-body"></tbody>
        </table>
      </div>
    </div>`;

  window.__onPillChange = (val) => { filterCat = val; render(); };
  window.__onSearch     = (q)   => { searchQ = q; render(); };
  window.addSub = () => openModal('Add Sub Category', subForm(), async () => {
    await post('/subcategories', { name: fv('f-name'), categoryId: fv('f-catid'), active: fc('f-active') });
    subs = await get('/subcategories'); toast('Added'); closeModal(); render();
  });
  window.editSub = (id) => {
    const s = subs.find(s => s.id === id);
    openModal('Edit Sub Category', subForm(s), async () => {
      await patch(`/subcategories/${id}`, { name: fv('f-name'), categoryId: fv('f-catid'), active: fc('f-active') });
      subs = await get('/subcategories'); toast('Updated'); closeModal(); render();
    });
  };
  window.deleteSub = async (id) => {
    if (!confirm('Delete?')) return;
    await del(`/subcategories/${id}`); subs = await get('/subcategories'); toast('Deleted'); render();
  };
  render();
}

// ════════════════════════════════════════════════════════════════════════════════
// SERVICE & ADDONS
// ════════════════════════════════════════════════════════════════════════════════
async function pageServices() {
  let [services, addons] = await Promise.all([get('/services'), get('/addons')]);
  let activeTab = 'services';

  function svcForm(s = {}) {
    return `
      <div class="form-group">
        <label>Service Name</label>
        <input class="form-control" id="f-name" value="${s.name || ''}" placeholder="e.g. Photography" />
      </div>
      <div class="form-group">
        <label class="form-check"><input type="checkbox" id="f-active" ${s.active !== false ? 'checked' : ''}><span>Active</span></label>
      </div>`;
  }

  function addnForm(a = {}) {
    return `
      <div class="form-group">
        <label>Addon Name</label>
        <input class="form-control" id="f-name" value="${a.name || ''}" placeholder="e.g. Drone Shot" />
      </div>
      <div class="form-group">
        <label class="form-check"><input type="checkbox" id="f-active" ${a.active !== false ? 'checked' : ''}><span>Active</span></label>
      </div>`;
  }

  function render() {
    if (activeTab === 'services') {
      window.__exportRows = services.map(s => ({ Name: s.name, Status: s.active !== false ? 'Active' : 'Inactive' }));
      document.getElementById('tab-body').innerHTML = `
        <div class="table-wrap"><table>
          <thead><tr><th>#</th><th>Service Name</th><th>Status</th><th>Actions</th></tr></thead>
          <tbody>${services.map((s, i) => `<tr>
            <td>${i + 1}</td>
            <td class="fw-600">${s.name}</td>
            <td>${activeBadge(s.active !== false)}</td>
            <td><div class="actions">
              <button class="btn-icon" onclick="editSvc('${s.id}')"><span class="material-icons">edit</span></button>
              <button class="btn-icon" onclick="deleteSvc('${s.id}')"><span class="material-icons" style="color:var(--red)">delete_outline</span></button>
            </div></td>
          </tr>`).join('') || '<tr class="empty-row"><td colspan="4">No services</td></tr>'}</tbody>
        </table></div>`;
    } else {
      window.__exportRows = addons.map(a => ({ Name: a.name, Status: a.active !== false ? 'Active' : 'Inactive' }));
      document.getElementById('tab-body').innerHTML = `
        <div class="table-wrap"><table>
          <thead><tr><th>#</th><th>Addon Name</th><th>Status</th><th>Actions</th></tr></thead>
          <tbody>${addons.map((a, i) => `<tr>
            <td>${i + 1}</td>
            <td class="fw-600">${a.name}</td>
            <td>${activeBadge(a.active !== false)}</td>
            <td><div class="actions">
              <button class="btn-icon" onclick="editAddon('${a.id}')"><span class="material-icons">edit</span></button>
              <button class="btn-icon" onclick="deleteAddon('${a.id}')"><span class="material-icons" style="color:var(--red)">delete_outline</span></button>
            </div></td>
          </tr>`).join('') || '<tr class="empty-row"><td colspan="4">No addons</td></tr>'}</tbody>
        </table></div>`;
    }
  }

  const addBtn = () => activeTab === 'services'
    ? `<button class="btn btn-primary btn-sm" onclick="addSvc()"><span class="material-icons">add</span> Add Service</button>`
    : `<button class="btn btn-primary btn-sm" onclick="addAddon()"><span class="material-icons">add</span> Add Addon</button>`;

  document.getElementById('content').innerHTML = `
    <div class="card">
      ${toolbar({
        pills: [{ val: 'services', label: 'Services', active: true }, { val: 'addons', label: 'Add-Ons', active: false }],
        addHtml: `<span id="svc-add-btn">${addBtn()}</span>`,
        exportName: activeTab,
      })}
      <div id="tab-body"></div>
    </div>`;

  window.__onPillChange = (val) => {
    activeTab = val;
    document.getElementById('svc-add-btn').innerHTML = addBtn();
    render();
  };

  window.addSvc = () => openModal('Add Service', svcForm(), async () => {
    await post('/services', { name: fv('f-name'), active: fc('f-active') });
    services = await get('/services'); toast('Service added'); closeModal(); render();
  });
  window.editSvc = (id) => {
    const s = services.find(s => s.id === id);
    openModal('Edit Service', svcForm(s), async () => {
      await patch(`/services/${id}`, { name: fv('f-name'), active: fc('f-active') });
      services = await get('/services'); toast('Updated'); closeModal(); render();
    });
  };
  window.deleteSvc = async (id) => {
    if (!confirm('Delete service?')) return;
    await del(`/services/${id}`); services = await get('/services'); toast('Deleted'); render();
  };
  window.addAddon = () => openModal('Add Addon', addnForm(), async () => {
    await post('/addons', { name: fv('f-name'), active: fc('f-active') });
    addons = await get('/addons'); toast('Addon added'); closeModal(); render();
  });
  window.editAddon = (id) => {
    const a = addons.find(a => a.id === id);
    openModal('Edit Addon', addnForm(a), async () => {
      await patch(`/addons/${id}`, { name: fv('f-name'), active: fc('f-active') });
      addons = await get('/addons'); toast('Updated'); closeModal(); render();
    });
  };
  window.deleteAddon = async (id) => {
    if (!confirm('Delete addon?')) return;
    await del(`/addons/${id}`); addons = await get('/addons'); toast('Deleted'); render();
  };
  render();
}

// ════════════════════════════════════════════════════════════════════════════════
// BANNERS
// ════════════════════════════════════════════════════════════════════════════════
async function pageBanners() {
  let banners = await get('/banners');

  function bannerForm(b = {}) {
    const currentImg = b.imageUrl
      ? `<div style="margin-bottom:10px">
           <img src="${b.imageUrl}" style="width:100%;max-height:150px;object-fit:cover;border-radius:8px;display:block" alt="Current banner" />
           <div style="font-size:11px;color:var(--muted);margin-top:4px">Current image</div>
         </div>`
      : '';
    return `
      <div class="form-group"><label>Title <span style="color:var(--muted);font-size:11px">(optional overlay text)</span></label><input class="form-control" id="f-title" value="${b.title || ''}" placeholder="e.g. Wedding Season Offer" /></div>
      <div class="form-group">
        <label>Banner Image <span style="color:var(--muted);font-size:11px">(328 × 150 px recommended)</span></label>
        ${currentImg}
        <input class="form-control" id="f-img" type="file" accept="image/png,image/jpeg" style="padding:6px" />
        <img id="img-preview" alt="Preview" style="display:none;width:100%;max-height:150px;object-fit:cover;border-radius:8px;margin-top:8px;border:2px solid var(--blue)" />
      </div>
      <div class="form-group"><label class="form-check"><input type="checkbox" id="f-active" ${b.active !== false ? 'checked' : ''}><span>Active</span></label></div>`;
  }

  function attachImgHandler(onPick) {
    const input = document.getElementById('f-img');
    if (!input) return;
    input.onchange = (e) => {
      const file = e.target.files[0];
      if (!file) { onPick(null); return; }
      const reader = new FileReader();
      reader.onload = (ev) => {
        const preview = document.getElementById('img-preview');
        preview.src = ev.target.result;
        preview.style.display = 'block';
        onPick(ev.target.result);
      };
      reader.readAsDataURL(file);
    };
  }

  function render() {
    window.__exportRows = banners.map(b => ({ Title: b.title || '', 'Image URL': b.imageUrl || '', Status: b.active !== false ? 'Active' : 'Inactive' }));
    document.getElementById('banner-grid').innerHTML = banners.map(b => `
      <div class="banner-card">
        <div class="banner-visual" style="background:#1e1e2e;overflow:hidden;position:relative;min-height:100px">
          ${b.imageUrl
            ? `<img src="${b.imageUrl}" style="width:100%;height:100%;object-fit:cover;display:block" />`
            : `<div style="display:flex;align-items:center;justify-content:center;height:100%;min-height:100px;color:#666"><span class="material-icons" style="font-size:36px">image_not_supported</span></div>`}
          ${b.title ? `<div style="position:absolute;bottom:0;left:0;right:0;background:linear-gradient(transparent,rgba(0,0,0,0.6));padding:8px 12px;color:#fff;font-size:13px;font-weight:600">${b.title}</div>` : ''}
        </div>
        <div class="banner-actions">
          ${activeBadge(b.active !== false)}
          <div class="actions">
            <button class="btn-icon" onclick="editBanner('${b.id}')"><span class="material-icons">edit</span></button>
            <button class="btn-icon" onclick="deleteBanner('${b.id}')"><span class="material-icons" style="color:var(--red)">delete_outline</span></button>
          </div>
        </div>
      </div>`).join('') || '<p class="text-muted" style="padding:24px">No banners yet. Add a banner image to show in the customer app carousel.</p>';
  }

  document.getElementById('content').innerHTML = `
    <div class="page-header">
      <h2>Banner Management</h2>
      <div style="display:flex;gap:8px">
        <button class="btn btn-primary btn-sm" onclick="addBanner()"><span class="material-icons">add</span> Add Banner</button>
        <div class="export-wrap">
          <button class="btn btn-outline btn-sm" onclick="toggleExport(this)"><span class="material-icons">download</span> Export</button>
          <div class="export-menu">
            <div class="export-item csv" onclick="exportCSV('banners')"><span class="material-icons">description</span> CSV</div>
            <div class="export-item pdf" onclick="exportPDF('banners')"><span class="material-icons">picture_as_pdf</span> PDF</div>
          </div>
        </div>
      </div>
    </div>
    <div class="banner-grid" id="banner-grid"></div>`;

  window.addBanner = () => {
    let pendingDataUrl = null;
    openModal('Add Banner', bannerForm(), async () => {
      let imageUrl = null;
      if (pendingDataUrl) {
        const up = await post('/upload', { data: pendingDataUrl });
        imageUrl = up.url;
      }
      await post('/banners', { title: fv('f-title'), imageUrl, active: fc('f-active') });
      banners = await get('/banners'); toast('Banner added'); closeModal(); render();
    });
    attachImgHandler((url) => { pendingDataUrl = url; });
  };
  window.editBanner = (id) => {
    const b = banners.find(b => b.id === id);
    let pendingDataUrl = null;
    openModal('Edit Banner', bannerForm(b), async () => {
      let imageUrl = b.imageUrl || null;
      if (pendingDataUrl) {
        const up = await post('/upload', { data: pendingDataUrl });
        imageUrl = up.url;
      }
      await patch(`/banners/${id}`, { title: fv('f-title'), imageUrl, active: fc('f-active') });
      banners = await get('/banners'); toast('Updated'); closeModal(); render();
    });
    attachImgHandler((url) => { pendingDataUrl = url; });
  };
  window.deleteBanner = async (id) => {
    if (!confirm('Delete?')) return;
    await del(`/banners/${id}`); banners = await get('/banners'); toast('Deleted'); render();
  };
  render();
}

// ════════════════════════════════════════════════════════════════════════════════
// COUPONS
// ════════════════════════════════════════════════════════════════════════════════
async function pageCoupons() {
  let [coupons, categories] = await Promise.all([get('/coupons'), get('/categories')]);
  let filterStatus = 'all';
  let searchQ = '';

  function catName(id) {
    if (id === 'all') return 'All';
    return (categories.find(c => c.id === id) || {}).name || id;
  }
  function catChips(cats) {
    const list = (cats && cats.length) ? cats : ['all'];
    return list.map(id => `<span class="badge" style="background:${id==='all'?'#E8F5E9':'#EDE7F6'};color:${id==='all'?'#2E7D32':'#7B1FA2'};margin:2px 2px 0 0">${catName(id)}</span>`).join('');
  }
  function getSelectedCats() {
    const allPill = document.getElementById('cat-opt-all');
    if (!allPill || allPill.classList.contains('selected')) return ['all'];
    const sel = Array.from(document.querySelectorAll('[data-cat-id].selected')).map(el => el.dataset.catId);
    return sel.length ? sel : ['all'];
  }

  function filtered() {
    return coupons
      .filter(c => filterStatus === 'all' || (filterStatus === 'active' ? c.active !== false : c.active === false))
      .filter(c => !searchQ || c.code.toLowerCase().includes(searchQ));
  }
  function syncExport() {
    window.__exportRows = filtered().map(c => ({ Code: c.code, Discount: c.type === 'percent' ? `${c.discount}%` : `₹${c.discount}`, Categories: ((c.categories||['all']).map(catName)).join(', '), 'Min Order': c.minOrder, 'Max Uses': c.maxUses, Used: c.usedCount || 0, Expiry: c.expiry, Status: c.active !== false ? 'Active' : 'Inactive' }));
  }

  function couponForm(c = {}) {
    const existingCats = (c.categories && c.categories.length) ? c.categories : ['all'];
    const isAll = existingCats.includes('all');
    const allSel  = isAll ? 'selected' : '';
    const catPills = categories.map(cat => {
      const sel = (!isAll && existingCats.includes(cat.id)) ? 'selected' : '';
      return `<span class="ms-option ${sel}" data-cat-id="${cat.id}" onclick="onCatPillClick(this,'${cat.id}')">${cat.name}</span>`;
    }).join('');
    return `
      <div class="form-row">
        <div class="form-group"><label>Coupon Code</label><input class="form-control" id="f-code" value="${c.code || ''}" placeholder="e.g. SAVE20" style="text-transform:uppercase" ${c.id ? 'readonly style="opacity:0.6;text-transform:uppercase"' : ''} /></div>
        <div class="form-group"><label>Type</label>
          <select class="form-control" id="f-type">
            <option value="percent" ${c.type==='percent'?'selected':''}>Percentage (%)</option>
            <option value="flat"    ${c.type==='flat'?'selected':''}>Flat Amount (₹)</option>
          </select>
        </div>
      </div>
      <div class="form-row">
        <div class="form-group"><label>Discount Value</label><input class="form-control" id="f-discount" type="number" value="${c.discount || ''}" /></div>
        <div class="form-group"><label>Min Order (₹)</label><input class="form-control" id="f-minorder" type="number" value="${c.minOrder || ''}" /></div>
      </div>
      <div class="form-row">
        <div class="form-group"><label>Max Uses</label><input class="form-control" id="f-maxuses" type="number" value="${c.maxUses || ''}" /></div>
        <div class="form-group"><label>Expiry Date</label><input class="form-control" id="f-expiry" type="date" value="${c.expiry || ''}" /></div>
      </div>
      <div class="form-group">
        <label>Applicable Categories</label>
        <div class="ms-options" style="margin-top:8px">
          <span class="ms-option ${allSel}" id="cat-opt-all" onclick="onCatPillClick(this,'all')"
            style="${allSel ? 'background:#4CAF50;border-color:#4CAF50;' : ''}">
            <span class="material-icons" style="font-size:13px;vertical-align:-2px;margin-right:3px">all_inclusive</span>All
          </span>
          ${catPills}
        </div>
        <div style="font-size:11px;color:var(--muted);margin-top:6px">Select <strong>All</strong> to apply to every category, or pick specific ones.</div>
      </div>
      <div class="form-group"><label class="form-check"><input type="checkbox" id="f-active" ${c.active !== false ? 'checked' : ''}><span>Active</span></label></div>`;
  }

  function render() {
    syncExport();
    document.getElementById('cp-body').innerHTML = filtered().map((c, i) => `<tr>
      <td>${i+1}</td><td><code>${c.code}</code></td>
      <td>${c.type === 'percent' ? `<span class="badge badge-percent">${c.discount}%</span>` : `<span class="badge badge-flat">₹${c.discount}</span>`}</td>
      <td>${catChips(c.categories)}</td>
      <td>${fmtCur(c.minOrder)}</td><td>${c.maxUses}</td><td>${c.usedCount || 0}</td><td>${c.expiry}</td>
      <td>${activeBadge(c.active !== false)}</td>
      <td><div class="actions">
        <button class="btn-icon" onclick="editCoupon('${c.id}')"><span class="material-icons">edit</span></button>
        <button class="btn-icon" onclick="deleteCoupon('${c.id}')"><span class="material-icons" style="color:var(--red)">delete_outline</span></button>
      </div></td>
    </tr>`).join('') || '<tr class="empty-row"><td colspan="10">No coupons</td></tr>';
  }

  document.getElementById('content').innerHTML = `
    <div class="card">
      ${toolbar({
        pills: [{ val:'all', label:'All', active:true }, { val:'active', label:'Active', active:false }, { val:'inactive', label:'Inactive', active:false }],
        searchId: 'cp-search',
        addHtml: `<button class="btn btn-primary btn-sm" onclick="addCoupon()"><span class="material-icons">add</span> Add Coupon</button>`,
        exportName: 'coupons',
      })}
      <div class="table-wrap"><table>
        <thead><tr><th>#</th><th>Code</th><th>Discount</th><th>Categories</th><th>Min Order</th><th>Max Uses</th><th>Used</th><th>Expiry</th><th>Status</th><th>Actions</th></tr></thead>
        <tbody id="cp-body"></tbody>
      </table></div>
    </div>`;

  window.__onPillChange = (val) => { filterStatus = val; render(); };
  window.__onSearch     = (q)   => { searchQ = q; render(); };
  window.onCatPillClick = (el, id) => {
    const allPill = document.getElementById('cat-opt-all');
    const catPills = document.querySelectorAll('[data-cat-id]');
    if (id === 'all') {
      allPill.classList.add('selected');
      allPill.style.background = '#4CAF50';
      allPill.style.borderColor = '#4CAF50';
      catPills.forEach(p => p.classList.remove('selected'));
    } else {
      allPill.classList.remove('selected');
      allPill.style.background = '';
      allPill.style.borderColor = '';
      el.classList.toggle('selected');
      const anySelected = Array.from(catPills).some(p => p.classList.contains('selected'));
      if (!anySelected) {
        allPill.classList.add('selected');
        allPill.style.background = '#4CAF50';
        allPill.style.borderColor = '#4CAF50';
      }
    }
  };
  window.addCoupon = () => openModal('Add Coupon', couponForm(), async () => {
    await post('/coupons', { code: fv('f-code').toUpperCase(), type: fv('f-type'), discount: +fv('f-discount'), minOrder: +fv('f-minorder'), maxUses: +fv('f-maxuses'), expiry: fv('f-expiry'), active: fc('f-active'), categories: getSelectedCats() });
    coupons = await get('/coupons'); toast('Coupon added'); closeModal(); render();
  });
  window.editCoupon = (id) => {
    const c = coupons.find(c => c.id === id);
    openModal('Edit Coupon', couponForm(c), async () => {
      await patch(`/coupons/${id}`, { type: fv('f-type'), discount: +fv('f-discount'), minOrder: +fv('f-minorder'), maxUses: +fv('f-maxuses'), expiry: fv('f-expiry'), active: fc('f-active'), categories: getSelectedCats() });
      coupons = await get('/coupons'); toast('Updated'); closeModal(); render();
    });
  };
  window.deleteCoupon = async (id) => {
    if (!confirm('Delete?')) return;
    await del(`/coupons/${id}`); coupons = await get('/coupons'); toast('Deleted'); render();
  };
  render();
}

// ════════════════════════════════════════════════════════════════════════════════
// PAYMENTS
// ════════════════════════════════════════════════════════════════════════════════
async function pagePayments() {
  const [payments, stats] = await Promise.all([get('/payments'), get('/stats')]);
  window.__exportRows = payments.map(p => ({ 'Payment ID': p.id, 'Booking ID': p.bookingId, Customer: p.customerName, Photographer: p.photographerName, Category: p.category, Amount: p.amount, Date: fmtDate(p.date), Method: p.method, Status: p.status }));

  document.getElementById('content').innerHTML = `
    <div class="stat-grid" style="grid-template-columns:repeat(3,1fr)">
      <div class="stat-card">
        <div class="stat-icon" style="background:#E8F5E9"><span class="material-icons" style="color:#2E7D32">account_balance_wallet</span></div>
        <div><div class="stat-value">${fmtCur(payments.reduce((s,p)=>s+p.amount,0))}</div><div class="stat-label">Total Revenue</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background:#E3F2FD"><span class="material-icons" style="color:#1565C0">receipt_long</span></div>
        <div><div class="stat-value">${payments.length}</div><div class="stat-label">Total Transactions</div></div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background:#FFF3E0"><span class="material-icons" style="color:#E65100">trending_up</span></div>
        <div><div class="stat-value">${fmtCur(stats.monthRevenue)}</div><div class="stat-label">This Month</div></div>
      </div>
    </div>
    <div class="card">
      <div class="page-toolbar">
        <div class="toolbar-left"></div>
        <div class="toolbar-right">
          <div class="export-wrap">
            <button class="btn btn-outline btn-sm" onclick="toggleExport(this)"><span class="material-icons">download</span> Export</button>
            <div class="export-menu">
              <div class="export-item csv" onclick="exportCSV('payments')"><span class="material-icons">description</span> Export CSV</div>
              <div class="export-item xls" onclick="exportXLS('payments')"><span class="material-icons">grid_on</span> Export XLS</div>
              <div class="export-item pdf" onclick="exportPDF('payments')"><span class="material-icons">picture_as_pdf</span> Export PDF</div>
            </div>
          </div>
        </div>
      </div>
      <div class="table-wrap"><table>
        <thead><tr><th>Payment ID</th><th>Booking ID</th><th>Customer</th><th>Photographer</th><th>Category</th><th>Amount</th><th>Date</th><th>Method</th><th>Status</th></tr></thead>
        <tbody>${payments.map(p => `<tr>
          <td><code>${p.id}</code></td><td><code>${p.bookingId}</code></td>
          <td>${p.customerName}</td><td>${p.photographerName}</td><td>${p.category}</td>
          <td class="fw-600">${fmtCur(p.amount)}</td><td>${fmtDate(p.date)}</td>
          <td>${p.method}</td><td><span class="badge badge-completed">Paid</span></td>
        </tr>`).join('') || '<tr class="empty-row"><td colspan="9">No payments yet</td></tr>'}</tbody>
      </table></div>
    </div>`;
}

// ─── Page map ─────────────────────────────────────────────────────────────────
const PAGES = {
  dashboard:     pageDashboard,
  bookings:      pageBookings,
  customers:     pageCustomers,
  providers:     pageProviders,
  categories:    pageCategories,
  subcategories: pageSubcategories,
  services:      pageServices,
  banners:       pageBanners,
  coupons:       pageCoupons,
  payments:      pagePayments,
};

// ─── Init ─────────────────────────────────────────────────────────────────────
function init() {
  // Build sidebar nav
  const navList = document.getElementById('nav-list');
  NAV.forEach(item => {
    const li = document.createElement('li');
    li.className = 'nav-item';
    li.dataset.page  = item.id;
    li.dataset.label = item.label;
    li.innerHTML = `<span class="material-icons">${item.icon}</span><span class="nav-label">${item.label}</span>`;
    li.onclick = () => navigate(item.id);
    navList.appendChild(li);
  });

  // Add sidebar toggle button to topbar
  document.querySelector('.topbar-left').insertAdjacentHTML('afterbegin',
    `<button class="sidebar-toggle-btn" onclick="toggleSidebar()" title="Toggle sidebar">
       <span class="material-icons" id="sidebar-toggle-icon">menu_open</span>
     </button>`
  );

  navigate('dashboard');
}

document.addEventListener('DOMContentLoaded', init);

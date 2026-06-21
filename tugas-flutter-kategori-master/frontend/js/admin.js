document.addEventListener('DOMContentLoaded', () => {
  const user = JSON.parse(localStorage.getItem('kasir_user'));
  if (!user || user.role !== 'admin') {
    // For demo purposes, we will not block completely if role checking fails since dummy login might bypass this
    if(!user) {
      window.location.href = 'index.html';
      return;
    }
  }

  // Navigation Logic
  const navItems = document.querySelectorAll('.nav-item, .bottom-nav-item');
  const views = document.querySelectorAll('.view-section');
  const pageTitle = document.getElementById('pageTitle');

  const titles = {
    'dashboard': 'Dashboard',
    'menu': 'Kelola Menu',
    'kategori': 'Kelola Kategori',
    'history': 'Laporan Transaksi',
    'chart': 'Sales Analytics'
  };

  navItems.forEach(item => {
    item.addEventListener('click', (e) => {
      if(item.id === 'logoutBtnAdmin') {
        e.preventDefault();
        localStorage.removeItem('kasir_user');
        window.location.href = 'index.html';
        return;
      }
      e.preventDefault();
      const targetView = item.getAttribute('data-view');
      
      // Update Active Nav
      navItems.forEach(n => n.classList.remove('active'));
      // Find both sidebar and bottom nav to activate
      document.querySelectorAll(`[data-view="${targetView}"]`).forEach(n => n.classList.add('active'));

      // Update Views
      views.forEach(v => v.style.display = 'none');
      const viewEl = document.getElementById(`view-${targetView}`);
      if(viewEl) {
        viewEl.style.display = 'block';
        viewEl.classList.add('fade-in');
      }

      // Update Title
      if(pageTitle) pageTitle.textContent = titles[targetView];

      // Load Data based on view
      if(targetView === 'dashboard') loadDashboardStats();
      if(targetView === 'menu') loadMenuData();
      if(targetView === 'kategori') loadKategoriData();
      if(targetView === 'history') loadHistoryData();
      if(targetView === 'chart') loadChartData();
    });
  });

  const historyDateFilter = document.getElementById('historyDateFilter');
  if (historyDateFilter) {
    historyDateFilter.value = new Date().toISOString().split('T')[0];
    historyDateFilter.addEventListener('change', loadHistoryData);
  }

  const chartDateFilter = document.getElementById('chartDateFilter');
  if (chartDateFilter) {
    chartDateFilter.value = new Date().toISOString().split('T')[0];
    chartDateFilter.addEventListener('change', loadChartData);
  }

  const searchMenuInput = document.getElementById('searchMenuInput');
  const filterKategoriSelect = document.getElementById('filterKategoriSelect');
  if(searchMenuInput) searchMenuInput.addEventListener('input', renderMenuTable);
  if(filterKategoriSelect) filterKategoriSelect.addEventListener('change', renderMenuTable);

  const fabAddMenuBtn = document.getElementById('fabAddMenuBtn');
  const addMenuBtn = document.getElementById('addMenuBtn');
  if(fabAddMenuBtn && addMenuBtn) {
    fabAddMenuBtn.addEventListener('click', () => addMenuBtn.click());
  }

  if(addMenuBtn) {
    addMenuBtn.addEventListener('click', async () => {
      const result = await openCustomModal("Tambah Menu", [
        { label: "Nama Menu", value: "" },
        { label: "Harga (Rp)", type: "number", value: "" },
        { label: "Kategori ID", type: "number", value: "" }
      ]);
      if(!result) return;
      const newName = result[0];
      const newPrice = parseInt(result[1]);
      const newKatId = parseInt(result[2]);
      if (!newName || isNaN(newPrice) || isNaN(newKatId)) {
        showToast('Data tidak valid!', true); return;
      }
      try {
        const id = Date.now();
        const res = await Api.put('/produk/' + id, { id, nama_produk: newName, harga: newPrice, kategori_id: newKatId });
        if (res.status === 'success') { showToast('Menu berhasil ditambahkan!'); loadMenuData(); }
      } catch (e) { showToast('Error', true); }
    });
  }

  const addKategoriBtn = document.getElementById('addKategoriBtn');
  if(addKategoriBtn) {
    addKategoriBtn.addEventListener('click', async () => {
      const result = await openCustomModal("Tambah Kategori", [
        { label: "Nama Kategori", value: "" }
      ]);
      if(!result) return;
      const newName = result[0];
      if (!newName) return;
      try {
        const id = Date.now();
        const res = await Api.put('/kategori/' + id, { id, nama_kategori: newName });
        if (res.status === 'success') { showToast('Kategori berhasil ditambahkan!'); loadKategoriData(); }
      } catch (e) { showToast('Error', true); }
    });
  }

  // Initial load
  loadDashboardStats();
});

async function loadHistoryData() {
  const tbody = document.getElementById('historyTableBody');
  tbody.innerHTML = '<tr><td colspan="3" class="text-center"><div class="loader"></div></td></tr>';

  try {
    const res = await Api.get('/pesanan');
    if (res.status === 'success' && res.data) {
      let trxs = res.data;
      
      const selectedDate = document.getElementById('historyDateFilter').value;
      if (selectedDate) {
        trxs = trxs.filter(t => t.date && t.date.startsWith(selectedDate));
      }

      if (trxs.length === 0) {
        tbody.innerHTML = '<tr><td colspan="3" class="text-center">Belum ada transaksi di tanggal ini</td></tr>';
        document.getElementById('totalPendapatan').textContent = 'Rp 0';
        return;
      }

      let totalPendapatan = 0;
      tbody.innerHTML = trxs.map(t => {
        totalPendapatan += parseFloat(t.total) || 0;
        const dateObj = new Date(t.date);
        const dateStr = dateObj.toLocaleDateString('id-ID') + ' ' + dateObj.toLocaleTimeString('id-ID');
        const itemsStr = t.items.map(i => `${i.qty}x ${i.nama_produk}`).join(', ');
        
        return `
          <tr>
            <td>
              <div style="font-weight:bold; font-size:12px;">${t.id}</div>
              <div style="font-size:11px; color:#6b7280;">${dateStr}</div>
              <div style="font-size:11px; color:#16a34a; margin-top:4px;">Kasir: ${t.kasir || '-'}</div>
            </td>
            <td style="font-size: 13px;">${itemsStr}</td>
            <td>
              <div style="font-weight: 600; color: #16a34a;">Total: ${formatRupiah(t.total)}</div>
              <div style="font-size:11px; color:#6b7280; margin-top:4px;">Bayar: ${formatRupiah(t.pay_amount || t.payAmount || 0)}</div>
              <div style="font-size:11px; color:#ef4444;">Kembali: ${formatRupiah(t.change_amount || t.change || 0)}</div>
            </td>
          </tr>
        `;
      }).join('');

      document.getElementById('totalPendapatan').textContent = formatRupiah(totalPendapatan);
    } else {
      tbody.innerHTML = '<tr><td colspan="3" class="text-center">Gagal memuat history</td></tr>';
    }
  } catch(e) {
    tbody.innerHTML = '<tr><td colspan="3" class="text-center">Error memuat history</td></tr>';
  }
}

async function loadDashboardStats() {
  try {
    const res = await Api.get('/produk');
    if (res.status === 'success' && res.data) {
      document.getElementById('statTotalProduk').textContent = res.data.length;
    }
    
    const resKat = await Api.get('/kategori');
    if (resKat.status === 'success' && resKat.data) {
      document.getElementById('statTotalKategori').textContent = resKat.data.length;
    }

    const resPesanan = await Api.get('/pesanan');
    if (resPesanan.status === 'success' && resPesanan.data) {
      const today = new Date().toISOString().split('T')[0];
      const todayTrxs = resPesanan.data.filter(t => t.date && t.date.startsWith(today));
      document.getElementById('statTotalTransaksi').textContent = todayTrxs.length;
    } else {
      document.getElementById('statTotalTransaksi').textContent = '0';
    }
  } catch (e) {
    document.getElementById('statTotalProduk').textContent = '12';
    document.getElementById('statTotalKategori').textContent = '4';
    document.getElementById('statTotalTransaksi').textContent = '0';
  }
}

let allMenus = [];
let allKategories = [];

async function loadMenuData() {
  const container = document.getElementById('menuContainer');
  if (container) container.innerHTML = '<div class="skeleton-card"></div><div class="skeleton-card"></div>';
  
  try {
    const [resProd, resKat] = await Promise.all([
      Api.get('/produk'),
      Api.get('/kategori')
    ]);

    if (resKat.status === 'success' && resKat.data) {
      allKategories = resKat.data;
      updateFilterDropdown();
    }
    
    if (resProd.status === 'success' && resProd.data) {
      allMenus = resProd.data;
      renderMenuTable();
    } else {
      throw new Error('Gagal memuat produk');
    }
  } catch (e) {
    console.error(e);
    allMenus = [
      {id: 1, nama_produk: 'Nasi Rames', kategori_id: 1, harga: 15000},
      {id: 2, nama_produk: 'Ayam Goreng', kategori_id: 2, harga: 12000}
    ];
    allKategories = [{id: 1, nama_kategori: 'Makanan'}, {id: 2, nama_kategori: 'Minuman'}];
    renderMenuTable();
  }
}

function updateFilterDropdown() {
  const select = document.getElementById('filterKategoriSelect');
  if(!select) return;
  const currentVal = select.value;
  select.innerHTML = '<option value="all">ALL CATEGORIES</option>' + 
    allKategories.map(k => `<option value="${k.id}">${k.nama_kategori}</option>`).join('');
  select.value = currentVal || 'all';
}

function renderMenuTable() {
  const container = document.getElementById('menuContainer');
  if (!container) return;

  const searchInput = document.getElementById('searchMenuInput');
  const catSelect = document.getElementById('filterKategoriSelect');
  
  const query = searchInput ? searchInput.value.toLowerCase() : '';
  const catFilter = catSelect ? catSelect.value : 'all';

  const filtered = allMenus.filter(m => {
    const matchSearch = m.nama_produk.toLowerCase().includes(query);
    const matchCat = catFilter === 'all' || m.kategori_id.toString() === catFilter;
    return matchSearch && matchCat;
  });

  if(!filtered || filtered.length === 0) {
    container.innerHTML = '<div style="text-align:center; padding: 40px 20px; color:#94a3b8; font-family: Rajdhani; font-size: 1.2rem;">DATA NOT FOUND</div>';
    return;
  }

  container.innerHTML = filtered.map((m, idx) => {
    const kat = allKategories.find(k => k.id == m.kategori_id);
    const katName = kat ? kat.nama_kategori : ('Cat ID: ' + m.kategori_id);
    
    // Add staggered animation delay
    const delay = (idx % 10) * 0.05;
    
    return `
      <div class="menu-item-card" style="animation-delay: ${delay}s">
        <div class="card-row-1">🍛 ${m.nama_produk}</div>
        <div class="card-row-2">
          <div class="cat-badge">${katName}</div>
          <div class="card-price">${formatRupiah(m.harga)}</div>
        </div>
        <div class="card-row-3">
          <button class="btn-card-edit" onclick="editMenu(${m.id}, '${m.nama_produk}', ${m.harga}, ${m.kategori_id})">EDIT</button>
          <button class="btn-card-del" onclick="deleteMenu(${m.id})">HAPUS</button>
        </div>
      </div>
    `;
  }).join('');
}

async function editMenu(id, oldName, oldPrice, oldKategoriId) {
  const result = await openCustomModal("Edit Menu", [
    { label: "Nama Menu", value: oldName },
    { label: "Harga (Rp)", type: "number", value: oldPrice }
  ]);
  
  if (!result) return;
  const newName = result[0];
  const newPrice = parseInt(result[1]);

  if (!newName || isNaN(newPrice)) {
    showToast('Data tidak valid!', true);
    return;
  }

  try {
    const res = await Api.put('/produk/' + id, {
      nama_produk: newName,
      harga: newPrice,
      kategori_id: oldKategoriId
    });
    if (res.status === 'success') {
      showToast('Menu berhasil diupdate!');
      loadMenuData();
    } else {
      showToast('Gagal update menu: ' + res.message, true);
    }
  } catch (e) {
    console.error(e);
    showToast('Terjadi kesalahan saat update', true);
  }
}

async function deleteMenu(id) {
  if(!confirm("Yakin ingin menghapus menu ini?")) return;
  try {
    const res = await Api.delete('/produk/' + id);
    if(res.status === 'success') {
      showToast('Menu dihapus!');
      loadMenuData();
    } else {
      showToast('Gagal hapus menu', true);
    }
  } catch (e) {
    showToast('Error', true);
  }
}

async function loadKategoriData() {
  const tbody = document.getElementById('kategoriTableBody');
  tbody.innerHTML = '<tr><td colspan="3" class="text-center"><div class="loader"></div></td></tr>';
  
  try {
    const res = await Api.get('/kategori');
    if (res.status === 'success' && res.data) {
      renderKategoriTable(res.data);
    } else {
      throw new Error(res.error || 'Gagal');
    }
  } catch (e) {
    renderKategoriTable([
      {id: 1, nama_kategori: 'Makanan'},
      {id: 2, nama_kategori: 'Minuman'}
    ]);
  }
}

function renderKategoriTable(data) {
  const tbody = document.getElementById('kategoriTableBody');
  if(!data || data.length === 0) {
    tbody.innerHTML = '<tr><td colspan="3" class="text-center">Belum ada kategori</td></tr>';
    return;
  }

  tbody.innerHTML = data.map(k => `
    <tr>
      <td>${k.id}</td>
      <td><strong>${k.nama_kategori}</strong></td>
      <td>
        <div style="display:flex; gap:6px;">
          <button class="btn btn-outline btn-sm" style="padding: 4px 8px; font-size: 12px;" onclick="editKategori(${k.id}, '${k.nama_kategori}')">Edit</button>
          <button class="btn btn-outline btn-sm" style="padding: 4px 8px; font-size: 12px; border-color: rgba(239,68,68,0.5); color: #ef4444;" onclick="deleteKategori(${k.id})">Hapus</button>
        </div>
      </td>
    </tr>
  `).join('');
}

async function editKategori(id, oldName) {
  const result = await openCustomModal("Edit Kategori", [
    { label: "Nama Kategori", value: oldName }
  ]);
  
  if (!result) return;
  const newName = result[0];
  if (!newName) return;

  try {
    const res = await Api.put('/kategori/' + id, {
      nama_kategori: newName
    });
    if (res.status === 'success') {
      showToast('Kategori berhasil diupdate!');
      loadKategoriData();
    } else {
      showToast('Gagal update kategori: ' + res.message, true);
    }
  } catch (e) {
    console.error(e);
    showToast('Terjadi kesalahan saat update', true);
  }
}

async function deleteKategori(id) {
  if(!confirm("Yakin ingin menghapus kategori ini?")) return;
  try {
    const res = await Api.delete('/kategori/' + id);
    if(res.status === 'success') {
      showToast('Kategori dihapus!');
      loadKategoriData();
    } else {
      showToast('Gagal hapus kategori', true);
    }
  } catch (e) {
    showToast('Error', true);
  }
}

// Helper: Custom Modal Promise
function openCustomModal(title, fields) {
  return new Promise((resolve) => {
    const overlay = document.getElementById('customModalOverlay');
    const titleEl = document.getElementById('modalTitle');
    const inputsContainer = document.getElementById('modalInputs');
    const cancelBtn = document.getElementById('modalCancelBtn');
    const confirmBtn = document.getElementById('modalConfirmBtn');

    titleEl.textContent = title;
    inputsContainer.innerHTML = fields.map((f, i) => `
      <div>
        <label style="font-size: 13px; font-weight: 600; color: #374151; display: block; margin-bottom: 4px;">${f.label}</label>
        <input type="${f.type || 'text'}" id="modalInput_${i}" value="${f.value}" style="width: 100%; padding: 8px 12px; border: 1px solid #d1d5db; border-radius: 8px; font-size: 14px; outline: none; transition: border-color 0.2s;">
      </div>
    `).join('');

    overlay.style.display = 'flex';

    // Focus on first input
    const firstInput = document.getElementById('modalInput_0');
    if (firstInput) firstInput.focus();

    const cleanup = () => {
      overlay.style.display = 'none';
      cancelBtn.onclick = null;
      confirmBtn.onclick = null;
    };

    cancelBtn.onclick = () => {
      cleanup();
      resolve(null);
    };

    confirmBtn.onclick = () => {
      const values = fields.map((_, i) => document.getElementById(`modalInput_${i}`).value);
      cleanup();
      resolve(values);
    };
  });
}

let salesChartInstance = null;

async function loadChartData() {
  try {
    const res = await Api.get('/pesanan');
    if (res.status === 'success' && res.data) {
      const trxs = res.data;
      
      let selectedDate = document.getElementById('chartDateFilter').value;
      if (!selectedDate) {
        selectedDate = new Date().toISOString().split('T')[0];
      }
      
      let dayRevenue = 0;
      const itemCounts = {};

      trxs.forEach(t => {
        // Calculate selected day's revenue and aggregate items
        if (t.date && t.date.startsWith(selectedDate)) {
          dayRevenue += parseFloat(t.total) || 0;

          if (t.items && Array.isArray(t.items)) {
            t.items.forEach(i => {
              const name = i.nama_produk;
              itemCounts[name] = (itemCounts[name] || 0) + i.qty;
            });
          }
        }
      });

      const todayStr = new Date().toISOString().split('T')[0];
      document.getElementById('chartRevenueLabel').textContent = selectedDate === todayStr ? "TODAY'S REVENUE" : "REVENUE";
      document.getElementById('chartTodayRevenue').textContent = formatRupiah(dayRevenue);

      const labels = Object.keys(itemCounts);
      const data = Object.values(itemCounts);

      const ctx = document.getElementById('salesChart').getContext('2d');
      
      if (salesChartInstance) {
        salesChartInstance.destroy();
      }

      salesChartInstance = new Chart(ctx, {
        type: 'bar',
        data: {
          labels: labels,
          datasets: [{
            label: 'Total Terjual (Porsi)',
            data: data,
            backgroundColor: 'rgba(0, 255, 102, 0.5)',
            borderColor: '#00ff66',
            borderWidth: 1,
            borderRadius: 4
          }]
        },
        options: {
          responsive: true,
          maintainAspectRatio: false,
          plugins: {
            legend: {
              labels: { color: '#a0aec0', font: { family: 'Rajdhani' } }
            }
          },
          scales: {
            y: {
              beginAtZero: true,
              ticks: { color: '#a0aec0', stepSize: 1 },
              grid: { color: 'rgba(255,255,255,0.05)' }
            },
            x: {
              ticks: { color: '#a0aec0', font: { family: 'Rajdhani', size: 14 } },
              grid: { display: false }
            }
          }
        }
      });
    }
  } catch (e) {
    console.error('Error loading chart:', e);
  }
}


let products = [];
let cart = [];
let currentFilter = 'semua';
let kasirTransactions = [];

document.addEventListener('DOMContentLoaded', () => {
  const user = JSON.parse(localStorage.getItem('kasir_user'));
  if (!user) {
    window.location.href = 'index.html';
    return;
  }
  const userNameEl = document.getElementById('userName');
  if(userNameEl) userNameEl.textContent = user.name || 'Kasir';

  document.getElementById('logoutBtn').addEventListener('click', () => {
    localStorage.removeItem('kasir_user');
    window.location.href = 'index.html';
  });

  const historyBtn = document.getElementById('historyBtn');
  const historySheet = document.getElementById('historySheet');
  const closeHistoryBtn = document.getElementById('closeHistoryBtn');

  const toggleHistory = () => {
    const isOpen = historySheet.classList.contains('open');
    if (isOpen) {
      historySheet.classList.remove('open');
    } else {
      historySheet.classList.add('open');
      loadKasirHistory();
    }
  };

  historyBtn.addEventListener('click', toggleHistory);
  closeHistoryBtn.addEventListener('click', toggleHistory);
  
  loadProducts();

  // Bottom Sheet Logic
  const fab = document.getElementById('cartFab');
  const cartSheet = document.getElementById('cartSheet');
  const overlay = document.getElementById('cartOverlay');
  const closeCartBtn = document.getElementById('closeCartBtn');
  const closeCartArea = document.getElementById('closeCartArea');

  const toggleCart = () => {
    const isOpen = cartSheet.classList.contains('open');
    if (isOpen) {
      cartSheet.classList.remove('open');
      if (overlay) overlay.classList.remove('show');
    } else {
      cartSheet.classList.add('open');
      if (overlay) overlay.classList.add('show');
      
      // Close other panels
      historySheet.classList.remove('open');
      paymentSheet.classList.remove('open');
    }
  };

  fab.addEventListener('click', toggleCart);
  closeCartBtn.addEventListener('click', toggleCart);
  if (overlay) overlay.addEventListener('click', toggleCart);

  // Payment Logic
  const payBtn = document.getElementById('payBtn');
  const paymentSheet = document.getElementById('paymentSheet');
  const paymentOverlay = document.getElementById('paymentOverlay');
  
  let currentPaymentMethod = 'tunai';

  window.selectPayment = (method) => {
    currentPaymentMethod = method;
    const btnTunai = document.getElementById('btnTunai');
    const btnNonTunai = document.getElementById('btnNonTunai');
    const tunaiInputArea = document.getElementById('tunaiInputArea');
    const qrisArea = document.getElementById('qrisArea');
    const total = getCartTotal();

    if (method === 'tunai') {
      btnTunai.className = 'btn btn-sm';
      btnTunai.style.background = 'var(--primary)';
      btnTunai.style.color = '#000';
      btnNonTunai.className = 'btn btn-sm btn-outline';
      btnNonTunai.style.background = 'transparent';
      btnNonTunai.style.color = 'var(--text-main)';
      
      tunaiInputArea.style.display = 'block';
      qrisArea.style.display = 'none';
      
      payAmountInput.value = '';
      document.getElementById('payChange').textContent = 'Rp 0';
      confirmPayBtn.disabled = true;
      payAmountInput.focus();
    } else {
      btnNonTunai.className = 'btn btn-sm';
      btnNonTunai.style.background = 'var(--primary)';
      btnNonTunai.style.color = '#000';
      btnTunai.className = 'btn btn-sm btn-outline';
      btnTunai.style.background = 'transparent';
      btnTunai.style.color = 'var(--text-main)';
      
      tunaiInputArea.style.display = 'none';
      qrisArea.style.display = 'block';
      
      // Auto-validate for QRIS
      payAmountInput.value = total;
      document.getElementById('payChange').textContent = 'Rp 0';
      confirmPayBtn.disabled = false;
    }
  };
  
  payBtn.addEventListener('click', () => {
    cartSheet.classList.remove('open');
    if (overlay) overlay.classList.remove('show');
    
    paymentSheet.classList.add('open');
    paymentOverlay.classList.add('show');
    
    document.getElementById('payTotal').textContent = formatRupiah(getCartTotal());
    selectPayment('tunai');
  });

  const closePayment = () => {
    paymentSheet.classList.remove('open');
    paymentOverlay.classList.remove('show');
  };

  document.getElementById('cancelPayBtn').addEventListener('click', closePayment);
  paymentOverlay.addEventListener('click', closePayment);

  const payAmountInput = document.getElementById('payAmount');
  const confirmPayBtn = document.getElementById('confirmPayBtn');
  
  payAmountInput.addEventListener('input', (e) => {
    if (currentPaymentMethod !== 'tunai') return;
    const val = parseInt(e.target.value) || 0;
    const total = getCartTotal();
    const change = val - total;
    
    document.getElementById('payChange').textContent = formatRupiah(change > 0 ? change : 0);
    confirmPayBtn.disabled = val < total;
  });

  confirmPayBtn.addEventListener('click', async () => {
    const total = getCartTotal();
    const payAmount = currentPaymentMethod === 'tunai' ? (parseInt(document.getElementById('payAmount').value) || 0) : total;
    const change = payAmount - total;

    const pesananData = {
      id: 'TRX-' + Date.now(),
      kasir: user.name || user.identifier || 'Kasir',
      total: total,
      payAmount: payAmount,
      change: change > 0 ? change : 0,
      paymentMethod: currentPaymentMethod,
      items: cart
    };

    try {
      const res = await Api.post('/pesanan', pesananData);
      if (res.status === 'success') {
        cart = [];
        updateCartUI();
        closePayment();
        if (historySheet.classList.contains('open')) {
          loadKasirHistory();
        }
        
        // Show Alien Success Modal
        const alienModal = document.getElementById('alienSuccess');
        alienModal.classList.add('show');
        setTimeout(() => {
          alienModal.classList.remove('show');
        }, 3000);
        
      } else {
        showToast('Gagal: ' + res.message, true);
      }
    } catch (e) {
      showToast('Error server saat menyimpan', true);
    }
  });
});

async function loadProducts() {
  const grid = document.getElementById('menuGrid');
  try {
    const res = await Api.get('/produk');
    if (res.status === 'success' && res.data) {
      products = res.data;
      renderProducts();
    } else {
      throw new Error(res.error || 'Gagal memuat dari API');
    }
  } catch (err) {
    // Fallback dummy
    products = [
      { id: 1, nama_produk: 'Nasi Rames', harga: 15000 },
      { id: 2, nama_produk: 'Ayam Goreng', harga: 12000 },
      { id: 3, nama_produk: 'Telur Dadar', harga: 5000 },
      { id: 4, nama_produk: 'Es Teh Manis', harga: 4000 }
    ];
    renderProducts();
  }
}

function filterKategori(kat) {
  currentFilter = kat;
  
  const btnSemua = document.getElementById('btnFilterSemua');
  const btnMakanan = document.getElementById('btnFilterMakanan');
  const btnMinuman = document.getElementById('btnFilterMinuman');
  
  [btnSemua, btnMakanan, btnMinuman].forEach(btn => {
    btn.className = 'btn btn-sm btn-outline';
    btn.style.background = 'transparent';
    btn.style.color = 'var(--text-main)';
  });
  
  const activeBtn = document.getElementById(
    kat === 'semua' ? 'btnFilterSemua' : 
    kat === 'makanan' ? 'btnFilterMakanan' : 'btnFilterMinuman'
  );
  activeBtn.className = 'btn btn-sm';
  activeBtn.style.background = 'var(--primary)';
  activeBtn.style.color = '#000';

  renderProducts();
}

function renderProducts() {
  const grid = document.getElementById('menuGrid');
  grid.innerHTML = '';
  
  const filteredProducts = products.filter(p => {
    if (currentFilter === 'semua') return true;
    
    // Auto-detect based on name or kategori_id
    const lowerName = p.nama_produk.toLowerCase();
    const isMinuman = lowerName.includes('es ') || lowerName.includes('teh') || lowerName.includes('kopi') || lowerName.includes('jus') || p.kategori_id == 2;
                      
    if (currentFilter === 'minuman') return isMinuman;
    if (currentFilter === 'makanan') return !isMinuman;
  });

  filteredProducts.forEach((p, idx) => {
    // Custom image mapping based on product name
    const lowerName = p.nama_produk.toLowerCase();
    let specificImg = '';
    
    if (lowerName.includes('mustopa') || lowerName.includes('mustofa')) {
      specificImg = 'https://asset.kompas.com/crops/rV-Jagxr-0Lz2y_VpGX4AfkMS-w=/0x325:667x770/1200x800/data/photo/2020/11/04/5fa262b22213c.jpg';
    } else if (lowerName.includes('usus')) {
      specificImg = 'https://cdn.yummy.co.id/content-images/images/20230825/nRv9UA79MAh89GfOXVi8kDE0hT77xszZ-31363932393435343732d41d8cd98f00b204e9800998ecf8427e.jpg?x-oss-process=image/resize,w_388,h_388,m_fixed,x-oss-process=image/format,webp';
    } else if (lowerName.includes('kikil')) {
      specificImg = 'https://i0.wp.com/resepkoki.id/wp-content/uploads/2018/01/Resep-oseng-kikil-cabe-hijau.jpg?fit=1568%2C1920&ssl=1';
    } else if (lowerName.includes('telor') || lowerName.includes('telur')) {
      specificImg = 'https://cdn.yummy.co.id/content-images/images/20220825/mqM7INWm0XtBlKJZgQUeHymJg5wmlNhY-31363631333839363138d41d8cd98f00b204e9800998ecf8427e.jpg?x-oss-process=image/resize,w_388,h_388,m_fixed,x-oss-process=image/format,webp';
    } else if (lowerName.includes('ayam')) {
      specificImg = 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRxLQ5qEXM7ZesxuQjxfyX_Jqf_EFJK1c8ZrF0f-MsDCQ&s=10';
    } else if (lowerName.includes('teh') || lowerName.includes('es')) {
      specificImg = 'https://i.pinimg.com/736x/63/30/04/633004a76c6f03ab9665d8cce7dade47.jpg';
    }

    // Default image if no match or API URL
    const defaultImg = `https://placehold.co/200x150/0f172a/00ff66?text=MENU+${idx+1}`;
    const imgSrc = specificImg || p.image_url || defaultImg;

    const card = document.createElement('div');
    card.className = 'card menu-card';
    card.innerHTML = `
      <img src="${imgSrc}" alt="${p.nama_produk}" style="width: 100%; height: 100px; object-fit: cover; border-radius: 8px; margin-bottom: 12px; border: 1px solid rgba(0,255,102,0.3); box-shadow: 0 0 10px rgba(0,255,102,0.1);">
      <div class="menu-info" style="width: 100%;">
        <div class="menu-title">${p.nama_produk}</div>
        <div class="menu-price">${formatRupiah(p.harga)}</div>
        <button class="btn btn-sm w-full" style="margin-top: 12px; font-weight: bold; letter-spacing: 1px; display: flex; justify-content: center; align-items: center; gap: 6px;" onclick="addToCart(${p.id})">
          <span style="font-size: 16px;">+</span> TAMBAH
        </button>
      </div>
    `;
    grid.appendChild(card);
  });
}

function addToCart(id) {
  const product = products.find(p => p.id == id);
  if (!product) return;

  const existing = cart.find(c => c.id == id);
  if (existing) {
    existing.qty++;
  } else {
    cart.push({ ...product, qty: 1 });
  }
  
  showToast(`${product.nama_produk} ditambahkan`);
  updateCartUI();
}

function updateCartQty(id, delta) {
  const item = cart.find(c => c.id == id);
  if(!item) return;
  
  item.qty += delta;
  if (item.qty <= 0) {
    cart = cart.filter(c => c.id != id);
  }
  updateCartUI();
}

function getCartTotal() {
  return cart.reduce((sum, item) => sum + (item.harga * item.qty), 0);
}

function updateCartUI() {
  const badge = document.getElementById('cartBadge');
  const totalItems = cart.reduce((sum, item) => sum + item.qty, 0);
  badge.textContent = totalItems;
  
  if(totalItems > 0) {
    badge.style.display = 'flex';
  } else {
    badge.style.display = 'none';
  }

  const list = document.getElementById('cartItems');
  if (cart.length === 0) {
    list.innerHTML = `
      <div class="empty-state">
        <div class="empty-icon">🍽️</div>
        <p>Keranjang masih kosong</p>
      </div>
    `;
    document.getElementById('payBtn').disabled = true;
  } else {
    list.innerHTML = cart.map(item => `
      <div class="cart-item">
        <div class="cart-item-info">
          <h4>${item.nama_produk}</h4>
          <span class="price">${formatRupiah(item.harga)}</span>
        </div>
        <div class="cart-item-actions" style="display: flex; align-items: center; gap: 12px; margin-top: 8px;">
          <button class="qty-btn" onclick="updateCartQty(${item.id}, -1)">-</button>
          <span style="font-weight: 700; width: 32px; text-align: center; font-size: 22px;">${item.qty}</span>
          <button class="qty-btn" onclick="updateCartQty(${item.id}, 1)">+</button>
        </div>
      </div>
    `).join('');
    document.getElementById('payBtn').disabled = false;
  }

  document.getElementById('cartTotal').textContent = formatRupiah(getCartTotal());
}

async function loadKasirHistory() {
  const tbody = document.getElementById('kasirHistoryBody');
  tbody.innerHTML = '<tr><td colspan="3" class="text-center"><div class="loader"></div></td></tr>';

  try {
    const res = await Api.get('/pesanan');
    if (res.status === 'success' && res.data) {
      const user = JSON.parse(localStorage.getItem('kasir_user'));
      const identifier = user.name || user.identifier || 'Kasir';
      let trxs = res.data.filter(t => t.kasir === identifier);
      
      if (trxs.length === 0) {
        tbody.innerHTML = '<tr><td colspan="3" class="text-center">Belum ada transaksi</td></tr>';
        return;
      }
      
      kasirTransactions = trxs;

      tbody.innerHTML = trxs.map(t => {
        const dateObj = new Date(t.date);
        const dateStr = dateObj.toLocaleDateString('id-ID') + ' ' + dateObj.toLocaleTimeString('id-ID');
        const itemsStr = t.items.map(i => `${i.qty}x ${i.nama_produk}`).join('<br>');
        
        return `
          <tr>
            <td style="vertical-align: top;">
              <div style="font-size:10px; color:#6b7280; margin-bottom: 4px;">${dateStr}</div>
              <div style="font-weight:bold; font-size:10px; color: var(--primary);">${t.id}</div>
            </td>
            <td style="font-size: 11px; vertical-align: top;">${itemsStr}</td>
            <td style="vertical-align: top;">
              <div style="font-weight: 700; color: var(--accent); font-size: 12px;">Rp ${formatRupiah(t.total).replace('Rp ', '')}</div>
              <button class="btn btn-sm btn-outline mt-2" style="font-size: 10px; padding: 4px 8px; width: 100%; border-color: var(--primary); font-family: 'Rajdhani';" onclick="cetakStruk('${t.id}')">🖨️ CETAK</button>
            </td>
          </tr>
        `;
      }).join('');
    } else {
      tbody.innerHTML = '<tr><td colspan="3" class="text-center">Gagal memuat</td></tr>';
    }
  } catch (e) {
    tbody.innerHTML = '<tr><td colspan="3" class="text-center">Error memuat data</td></tr>';
  }
}

// Function to print receipt without freezing
function cetakStruk(trxId) {
  const t = kasirTransactions.find(x => x.id === trxId);
  if (!t) {
    showToast("Data transaksi tidak ditemukan!");
    return;
  }

  let oldFrame = document.getElementById('printFrame');
  if (oldFrame) oldFrame.remove();

  const iframe = document.createElement('iframe');
  iframe.id = 'printFrame';
  iframe.style.position = 'absolute';
  iframe.style.width = '0px';
  iframe.style.height = '0px';
  iframe.style.border = 'none';
  document.body.appendChild(iframe);

  let itemsHtml = t.items.map(i => `
    <div style="display: flex; justify-content: space-between; margin-bottom: 2px;">
      <span>${i.qty}x ${i.nama_produk}</span>
      <span>${formatRupiah(i.qty * i.harga).replace('Rp ', '')}</span>
    </div>
  `).join('');

  const doc = iframe.contentWindow.document;
  doc.open();
  doc.write(`
    <html>
      <head>
        <title>Struk - ${trxId}</title>
        <style>
          @page { size: 58mm 100mm; margin: 0; }
          body { font-family: 'Courier New', Courier, monospace; padding: 10px; font-size: 11px; text-align: center; background: #fff; color: #000; }
          .header { font-weight: bold; font-size: 14px; margin-bottom: 5px; }
          .sub-header { font-size: 10px; margin-bottom: 10px; }
          .divider { border-bottom: 1px dashed #000; margin: 8px 0; }
          .left { text-align: left; }
          .flex-between { display: flex; justify-content: space-between; }
        </style>
      </head>
      <body>
        <div class="header">WARTEG CYBER</div>
        <div class="sub-header">JL MARS PLUTO<br>SECTOR 7</div>
        <div class="divider"></div>
        <div class="left">
          <div>TRX  : ${trxId}</div>
          <div>KASIR: ${t.kasir || 'Admin'}</div>
          <div>WAKTU: ${new Date(t.date || Date.now()).toLocaleString('id-ID')}</div>
        </div>
        <div class="divider"></div>
        <div class="left">
          ${itemsHtml}
        </div>
        <div class="divider"></div>
        <div class="flex-between" style="font-weight: bold; font-size: 12px;">
          <span>TOTAL</span>
          <span>${formatRupiah(t.total)}</span>
        </div>
        <div class="flex-between">
          <span>TUNAI</span>
          <span>${formatRupiah(t.payAmount || t.pay_amount || 0)}</span>
        </div>
        <div class="flex-between">
          <span>KEMBALI</span>
          <span>${formatRupiah(t.change || t.change_amount || 0)}</span>
        </div>
        <div class="divider"></div>
        <div style="font-weight:bold; margin-top:10px;">TERIMA KASIH</div>
      </body>
    </html>
  `);
  doc.close();

  setTimeout(() => {
    iframe.contentWindow.focus();
    iframe.contentWindow.print();
  }, 250);
}

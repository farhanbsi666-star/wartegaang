const FIREBASE_DB_URL = 'https://warteg-67eb7-default-rtdb.firebaseio.com';

const Api = {
  async get(endpoint) {
    try {
      const res = await fetch(`${FIREBASE_DB_URL}${endpoint}.json`);
      const data = await res.json();
      
      let arr = [];
      if (data) {
        if (Array.isArray(data)) {
          arr = data.filter(item => item !== null);
        } else if (typeof data === 'object') {
          arr = Object.keys(data).map(key => ({
            ...data[key],
            _firebaseKey: key
          }));
        }
      } else {
         // Auto-seed database if empty so the app isn't blank on first load
         if (endpoint === '/produk') {
            const seedData = [
              null, // to align index with ID 1
              {id: 1, nama_produk: 'Nasi Rames', kategori_id: 1, harga: 15000},
              {id: 2, nama_produk: 'Ayam Goreng Enak', kategori_id: 2, harga: 16000},
              {id: 3, nama_produk: 'Sate Usus', kategori_id: 1, harga: 3000},
              {id: 4, nama_produk: 'Tumis Kikil', kategori_id: 1, harga: 7000},
              {id: 5, nama_produk: 'Kentang Mustopa', kategori_id: 1, harga: 8000},
              {id: 6, nama_produk: 'Es Teh Manis', kategori_id: 4, harga: 5000}
            ];
            await fetch(`${FIREBASE_DB_URL}/produk.json`, { method: 'PUT', body: JSON.stringify(seedData) });
            arr = seedData.filter(item => item !== null);
         } else if (endpoint === '/kategori') {
            const seedKat = [
              null,
              {id: 1, nama_kategori: 'Makanan'},
              {id: 2, nama_kategori: 'Ayam & Bebek'},
              {id: 3, nama_kategori: 'Sayuran'},
              {id: 4, nama_kategori: 'Minuman'}
            ];
            await fetch(`${FIREBASE_DB_URL}/kategori.json`, { method: 'PUT', body: JSON.stringify(seedKat) });
            arr = seedKat.filter(item => item !== null);
         } else if (endpoint === '/users') {
            const seedUsers = [
              null,
              {id: 1, username: 'admin', passcode: 'admin', name: 'Admin Utama', role: 'admin'},
              {id: 2, username: 'kasir', passcode: 'kasir', name: 'Forehand', role: 'kasir'}
            ];
            await fetch(`${FIREBASE_DB_URL}/users.json`, { method: 'PUT', body: JSON.stringify(seedUsers) });
            arr = seedUsers.filter(item => item !== null);
         }
      }
      
      return { status: 'success', data: arr };
    } catch (e) {
      console.error(e);
      throw e;
    }
  },

  async post(endpoint, data) {
    try {
      const res = await fetch(`${FIREBASE_DB_URL}${endpoint}.json`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data)
      });
      const result = await res.json();
      return { status: 'success', data: { ...data, _firebaseKey: result.name } };
    } catch (e) {
      console.error(e);
      throw e;
    }
  },
  
  async put(endpoint, data) {
    try {
      // Use PATCH to update specific fields without wiping the entire node
      const res = await fetch(`${FIREBASE_DB_URL}${endpoint}.json`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data)
      });
      const result = await res.json();
      return { status: 'success', data: result };
    } catch (e) {
      console.error(e);
      throw e;
    }
  },

  async delete(endpoint) {
    try {
      const res = await fetch(`${FIREBASE_DB_URL}${endpoint}.json`, {
        method: 'DELETE'
      });
      return { status: 'success', data: await res.json() };
    } catch (e) {
      console.error(e);
      throw e;
    }
  }
};

// UI Utils
function showToast(msg, isError = false) {
  const toast = document.getElementById('toast');
  if(!toast) return;
  toast.textContent = msg;
  toast.style.background = isError ? '#ef4444' : '#333';
  toast.classList.add('show');
  setTimeout(() => toast.classList.remove('show'), 3000);
}

function formatRupiah(number) {
  return new Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', maximumFractionDigits: 0 }).format(number);
}

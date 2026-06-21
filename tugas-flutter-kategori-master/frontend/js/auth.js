document.addEventListener('DOMContentLoaded', () => {
  const loginForm = document.getElementById('loginForm');
  if(!loginForm) return;

  // Check if already logged in
  const user = JSON.parse(localStorage.getItem('kasir_user'));
  if (user) {
    if(user.role === 'admin') window.location.href = 'admin.html';
    else window.location.href = 'kasir.html';
  }

  loginForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    const userVal = document.getElementById('username').value.trim();
    const passVal = document.getElementById('password').value.trim();
    const btn = document.getElementById('loginBtn');
    
    btn.textContent = 'Memproses...';
    btn.disabled = true;

    try {
      const res = await Api.get('/users');
      let matchedUser = null;
      if (res.status === 'success' && res.data) {
         matchedUser = res.data.find(u => u.username === userVal && u.passcode === passVal);
      }
      
      if(matchedUser) {
        localStorage.setItem('kasir_user', JSON.stringify(matchedUser));
        showToast('Login berhasil!');
        setTimeout(() => {
          if(matchedUser.role === 'admin') window.location.href = 'admin.html';
          else window.location.href = 'kasir.html';
        }, 500);
      } else {
        showToast('Akses Ditolak! ID atau Passcode salah', true);
        btn.textContent = 'INITIALIZE CONNECTION';
        btn.disabled = false;
      }
    } catch(err) {
      console.error(err);
      showToast('Terjadi kesalahan koneksi', true);
      btn.textContent = 'INITIALIZE CONNECTION';
      btn.disabled = false;
    }
  });
});

function logout() {
  localStorage.removeItem('kasir_user');
  window.location.href = 'index.html';
}

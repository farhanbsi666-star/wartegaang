# 🍲 Cyber Warteg - Sistem Kasir Masa Depan

Aplikasi kasir dan manajemen warteg berbasis Web yang modern, responsif, dan bernuansa **Cyberpunk Dark Green**. Aplikasi ini dibangun menggunakan HTML, CSS (Vanilla), dan Vanilla JavaScript, serta menggunakan **Firebase Realtime Database** untuk penyimpanan data dan **Firebase Hosting** untuk perilisan.

## 🌟 Fitur Utama
- **UI Responsif & Futuristik:** Desain ala Cyberpunk yang dijamin *responsive* dan ramah ponsel (Mobile-Friendly).
- **Akses Kasir (POS):** Layar kasir (*Point of Sale*) dengan perhitungan keranjang otomatis, integrasi diskon/kembalian, dan cetak struk virtual.
- **Admin Dashboard:** Layar panel admin untuk memantau pemasukan, riwayat penjualan (dengan grafik), serta menambah dan menghapus menu atau kategori makanan.
- **PWA (Progressive Web App):** Aplikasi bisa di-*install* langsung ke layar utama HP layaknya aplikasi asli.
- **Realtime Firebase:** Jika admin mengubah harga makanan, layar kasir akan langsung mendapatkan *update* harganya tanpa perlu *refresh* halaman.
- **Auto-Seeding Database:** Anda tak perlu ribet menginput data satu persatu dari nol saat pertama kali *database* dibuat.

---

## 🚀 Cara Menjalankan Secara Online (Tanpa Localhost)
Kabar baiknya! Anda **TIDAK PERLU LAGI** menggunakan perintah `php -S localhost` karena aplikasi ini sudah dirilis langsung ke internet melalui Firebase Hosting!

Anda atau teman Anda cukup membuka *link* berikut dari HP atau laptop manapun:
🔗 **https://warteg-67eb7.web.app**

---

## 🔑 Akun Uji Coba (Login)
Pada halaman awal (*Login*), gunakan salah satu ID dan Passcode berikut:

| Peran | Operator ID | Passcode | Tujuan Layar |
| :--- | :--- | :--- | :--- |
| **Kasir** | `kasir` | `kasir` | Melayani transaksi penjualan & cetak struk |
| **Admin** | `admin` | `admin` | Mengelola menu, kategori, & melihat omset kasir |

*(Catatan: Sistem kami secara pintar telah mengatasi masalah "spasi ganda" otomatis pada keyboard HP, jadi tenang saja saat mengetik ID di ponsel).*

---

## 🛠️ Panduan Untuk Developer

Jika Anda ingin memodifikasi atau *deploy* ulang aplikasinya:

### Prasyarat
1. Pastikan **Node.js** dan **NPM** ter-install di laptop Anda.
2. Pastikan **Firebase CLI** ter-install. Jika belum, jalankan:
   ```bash
   npm install -g firebase-tools
   ```

### Cara Deploy (Unggah) Pembaruan Kode
Misalkan Anda mengganti warna di file CSS atau menambah fitur di JS, dan ingin memperbarui *link* web Anda:

1. Buka Terminal / CMD / PowerShell.
2. Arahkan *folder* terminal Anda ke *folder* `frontend`.
3. Pastikan Anda sudah login ke Firebase (jika belum, ketik `firebase login`).
4. Ketik perintah ajaib ini:
   ```bash
   firebase deploy
   ```
5. Selesai! Web Anda akan otomatis ter-update untuk seluruh dunia.

---

*Cyber Warteg by Farhan & Team - 2026*

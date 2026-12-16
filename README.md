# 🦏 RUPA BANTEN
### Jelajahi Karya Lokal.

**Rupa Banten** adalah aplikasi mobile berbasis Flutter yang dikembangkan untuk mempertemukan masyarakat dengan produk-produk UMKM lokal Banten melalui platform marketplace digital.

Aplikasi ini bertujuan membantu masyarakat menemukan dan membeli produk lokal Banten dengan lebih mudah, sekaligus memberikan ruang digital bagi pelaku UMKM untuk memperkenalkan dan memasarkan produknya.

> Mengangkat potensi lokal Banten melalui pengalaman belanja digital yang modern, mudah digunakan, dan berorientasi pada pemberdayaan UMKM.

---

## 📌 1. Tentang Project

| Informasi | Keterangan |
|---|---|
| Nama aplikasi | Rupa Banten |
| Kategori | Mobile Application |
| Platform | Android |
| Framework | Flutter |
| Bahasa pemrograman | Dart |
| Database | Cloud Firestore dan SQLite |
| Backend Service | Firebase |
| State Management | GetX |
| Repository | GitHub |

### Tujuan Pengembangan

1. Memperkenalkan produk dan potensi UMKM lokal Banten.
2. Memudahkan konsumen menemukan dan membeli produk UMKM.
3. Membantu pelaku UMKM mengelola produk dan pesanan.
4. Mengembangkan aplikasi mobile dengan integrasi layanan cloud dan penyimpanan lokal.
5. Menerapkan kolaborasi pengembangan perangkat lunak menggunakan Git dan GitHub.

### Target Pengguna

- **Pembeli (Buyer):** Pengguna yang mencari, memilih, dan membeli produk UMKM.
- **Penjual (Seller):** Pelaku UMKM yang mengelola toko, produk, dan pesanan.

---

## 🛍️ 2. Fitur Aplikasi

### Fitur Utama

| Fitur | Deskripsi |
|---|---|
| Katalog Toko | Menampilkan produk UMKM lokal Banten. |
| Pencarian | Mencari produk berdasarkan nama atau kata kunci. |
| Keranjang | Menyimpan produk yang ingin dibeli. |
| Checkout Simulasi | Melakukan proses pemesanan tanpa pembayaran sungguhan. |
| Riwayat Pesanan | Melihat daftar dan status pesanan pengguna. |

### Fitur Tambahan

| Fitur | Deskripsi |
|---|---|
| Autentikasi | Registrasi, login, dan logout pengguna. |
| Profil Pengguna | Mengelola informasi akun. |
| Detail Produk | Menampilkan informasi lengkap produk. |
| Kategori Produk | Mengelompokkan produk berdasarkan kategori. |
| Dashboard Penjual | Mengelola toko dan produk UMKM. |
| Chat | Komunikasi antara pembeli dan penjual. |
| Upload Foto | Menggunakan kamera atau galeri untuk foto produk. |
| Penyimpanan Offline | Menyimpan data tertentu secara lokal agar dapat diakses ketika offline. |

*Catatan: Fitur-fitur di atas merupakan ruang lingkup pengembangan. Implementasinya dilakukan secara bertahap.*

---

## 🧰 3. Teknologi yang Digunakan

| Teknologi | Kegunaan |
|---|---|
| Flutter & Dart | Pengembangan aplikasi mobile. |
| GetX | State management, dependency injection, routing, dan binding. |
| Firebase Authentication | Autentikasi pengguna. |
| Cloud Firestore | Database cloud. |
| Firebase Storage | Penyimpanan gambar produk. |
| SQLite | Penyimpanan data lokal dan cache. |
| Image Picker | Mengambil gambar dari kamera atau galeri. |
| Git & GitHub | Version control dan kolaborasi tim. |

### Arsitektur Project

Project menggunakan pemisahan tanggung jawab agar kode lebih terstruktur dan mudah dikembangkan.

- **View:** Tampilan dan komponen antarmuka pengguna.
- **Controller:** Mengatur state dan interaksi pengguna menggunakan GetX.
- **Binding:** Mengatur dependency injection.
- **Model:** Mendefinisikan struktur data.
- **Repository:** Mengatur akses dan pengelolaan data.
- **Service:** Menangani komunikasi dengan Firebase, database lokal, dan layanan lainnya.

Struktur folder utama:

```text
lib/
├── app/
│   ├── bindings/
│   └── routes/
│
├── core/
│   ├── constants/
│   ├── theme/
│   ├── utils/
│   └── widgets/
│
├── data/
│   ├── models/
│   ├── repositories/
│   ├── providers/
│   └── local/
│
├── services/
│   ├── firebase/
│   ├── database/
│   └── storage/
│
└── modules/
    ├── auth/
    ├── home/
    ├── catalog/
    ├── product_detail/
    ├── cart/
    ├── checkout/
    ├── orders/
    ├── chat/
    ├── profile/
    └── seller/
```

Penambahan folder atau modul harus tetap mengikuti kesepakatan struktur project tim.

---

# 🚀 4. Getting Started — Persiapan Project

Ikuti langkah-langkah berikut untuk menjalankan project di komputer masing-masing.

### A. Persyaratan Awal

Pastikan perangkat sudah memiliki:

- Git.
- Flutter SDK.
- Dart SDK (sudah termasuk dalam Flutter).
- Visual Studio Code.
- Android Studio atau Android SDK.
- Emulator Android atau perangkat Android fisik.

Periksa instalasi Flutter:

```bash
flutter doctor
```

Pastikan konfigurasi Flutter sudah siap sebelum melanjutkan.

### B. Clone Repository

**1. Pastikan sudah mendapatkan akses repository GitHub.**

Repository:

https://github.com/tingkerrbell/rupa-banten

Jika repository bersifat private, pemilik repository harus mengundang akun GitHub kamu sebagai Collaborator terlebih dahulu.

**2. Buka terminal atau Command Prompt.**

Pindah ke direktori tempat project ingin disimpan.

Contoh:

```cmd
cd C:\Users\NamaKamu
```

**3. Clone repository.**

```bash
git clone https://github.com/tingkerrbell/rupa-banten.git
```

**4. Masuk ke direktori project.**

```bash
cd rupa-banten
```

**5. Buka project menggunakan VS Code.**

```bash
code .
```

**6. Install seluruh dependency Flutter.**

```bash
flutter pub get
```

**7. Jalankan aplikasi.**

Pastikan emulator atau perangkat Android sudah terhubung.

```bash
flutter devices
```

Kemudian:

```bash
flutter run
```

### C. Konfigurasi Firebase

Project menggunakan layanan Firebase. Setiap anggota tim perlu menyiapkan konfigurasi Firebase untuk menjalankan fitur yang terhubung dengan Firebase.

File konfigurasi yang dibutuhkan antara lain:

- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist` (jika mengembangkan untuk iOS)

**PENTING:**

File konfigurasi Firebase lokal tidak disimpan di repository karena termasuk file yang dikecualikan oleh `.gitignore`.

Mintalah konfigurasi yang diperlukan kepada pengelola project melalui saluran berbagi yang aman. Jangan mengunggah kredensial, private key, atau file rahasia ke GitHub.

---

# 🌿 5. Git Collaboration Workflow

Seluruh anggota tim WAJIB mengikuti workflow berikut.

### A. Struktur Branch

Branch utama:

```text
main
```

Branch `main` merupakan branch utama yang berisi hasil integrasi project.

Setiap anggota harus bekerja menggunakan branch fitur masing-masing.

Contoh:

```text
main
│
├── feature/authentication
├── feature/product-catalog
├── feature/cart
├── feature/checkout
├── feature/chat
└── feature/user-profile
```

### B. Membuat Branch Sebelum Coding

Sebelum mulai mengerjakan fitur, pastikan perubahan terbaru sudah diambil dari repository.

```bash
git switch main
git pull origin main
```

Buat branch baru sesuai fitur yang dikerjakan.

```bash
git switch -c feature/nama-fitur
```

Contoh:

```bash
git switch -c feature/product-catalog
```

**Jangan mengerjakan fitur langsung di branch `main`.**

### C. Setelah Selesai Coding

Periksa perubahan terlebih dahulu:

```bash
git status
git diff
```

Tambahkan perubahan:

```bash
git add .
```

Buat commit:

```bash
git commit -m "feat: add product catalog"
```

Push branch ke GitHub:

```bash
git push -u origin feature/nama-fitur
```

Setelah berhasil push:

1. Buka repository GitHub.
2. Pilih **Compare & pull request**.
3. Pastikan base branch adalah `main`.
4. Isi judul dan deskripsi Pull Request.
5. Minta anggota tim lain melakukan review.
6. Merge setelah perubahan disetujui.

### D. Sinkronisasi Ketika Anggota Lain Melakukan Perubahan

Jika anggota lain sudah menggabungkan perubahan ke `main`, lakukan sinkronisasi sebelum melanjutkan pekerjaan.

Jika sedang berada di branch fitur:

```bash
git fetch origin
git merge origin/main
```

Jika tidak terjadi conflict, lanjutkan pekerjaan seperti biasa.

Setelah sinkronisasi, push kembali jika branch lokal memiliki commit baru yang perlu dikirim:

```bash
git push
```

---

# 📏 6. Aturan Kolaborasi Tim

## ✅ HAL YANG BOLEH DILAKUKAN

1. Mengembangkan fitur sesuai pembagian tugas.
2. Membuat branch baru untuk setiap fitur atau perbaikan.
3. Menambahkan widget, model, controller, service, dan komponen baru sesuai kebutuhan.
4. Melakukan refactoring selama tidak merusak fungsi fitur lain.
5. Memperbaiki bug dan meningkatkan kualitas kode.
6. Memberikan saran atau review terhadap kode anggota lain.
7. Memperbarui dokumentasi jika ada perubahan implementasi.
8. Mengusulkan perubahan arsitektur melalui diskusi tim.

## ❌ HAL YANG TIDAK BOLEH DILAKUKAN

1. Melakukan coding langsung pada branch `main`.
2. Melakukan force push tanpa persetujuan tim.
3. Menghapus atau mengubah pekerjaan anggota lain tanpa koordinasi.
4. Mengunggah file rahasia, API key, password, atau private key.
5. Mengubah struktur folder utama tanpa persetujuan tim.
6. Mengubah konfigurasi Firebase tanpa koordinasi.
7. Mengubah dependency di `pubspec.yaml` tanpa memberi tahu anggota lain.
8. Menghapus package yang sedang digunakan fitur lain.
9. Melakukan merge Pull Request tanpa pemeriksaan.
10. Mengunggah file build, cache, atau file sementara yang tidak diperlukan.

## ⚠️ File yang Harus Dikoordinasikan

Beberapa file berpengaruh terhadap keseluruhan aplikasi. Perubahan pada file berikut harus dikomunikasikan terlebih dahulu:

- `pubspec.yaml`
- `pubspec.lock`
- Konfigurasi routing dan binding GetX.
- Konfigurasi Firebase.
- Theme dan design system.
- Model data utama.
- Repository dan service bersama.
- Konfigurasi Android.

Jangan mengedit file-file tersebut secara bersamaan tanpa koordinasi.

---

# 🧩 7. Aturan Menghindari Git Conflict

Git conflict dapat terjadi ketika dua anggota mengubah bagian yang sama pada file yang sama.

Untuk meminimalkan risiko:

1. Bagi pekerjaan berdasarkan fitur dan tanggung jawab.
2. Hindari mengerjakan file yang sama pada waktu bersamaan.
3. Selalu sinkronkan branch sebelum mulai bekerja.
4. Beri tahu anggota lain jika akan mengubah file bersama.
5. Lakukan commit secara berkala.
6. Jangan menumpuk terlalu banyak perubahan dalam satu Pull Request.
7. Lakukan review sebelum merge.
8. Jangan menyelesaikan conflict dengan langsung memilih seluruh perubahan milik sendiri tanpa memeriksa isinya.

### Jika Terjadi Conflict

Jangan panik dan jangan langsung menghapus perubahan.

Periksa file yang mengalami conflict:

```bash
git status
```

Buka file tersebut dan cari penanda conflict:

```text
<<<<<<< HEAD
Kode dari branch saat ini
=======
Kode dari branch yang digabungkan
>>>>>>> origin/main
```

Diskusikan dan gabungkan bagian kode yang benar secara manual.

Setelah conflict selesai:

```bash
git add .
git commit -m "fix: resolve merge conflict"
```

Jika branch sebelumnya sudah pernah di-push:

```bash
git push
```

Jika tidak yakin dengan penyelesaiannya, hentikan proses dan minta bantuan anggota tim.

---

# 📝 8. Standar Commit Message

Gunakan format:

```text
type: description
```

Jenis commit yang digunakan:

| Type | Keterangan |
|---|---|
| `feat` | Menambahkan fitur baru. |
| `fix` | Memperbaiki bug. |
| `style` | Perubahan tampilan atau formatting. |
| `refactor` | Perubahan struktur kode tanpa mengubah fungsi. |
| `docs` | Perubahan dokumentasi. |
| `test` | Menambahkan atau memperbaiki pengujian. |
| `chore` | Perubahan konfigurasi atau maintenance. |

Contoh:

```bash
git commit -m "feat: add authentication"
git commit -m "fix: resolve cart calculation"
git commit -m "style: improve product card layout"
git commit -m "docs: update README"
git commit -m "refactor: organize product controller"
```

Gunakan deskripsi yang singkat, jelas, dan sesuai perubahan.

---

# 🧪 9. Standar Sebelum Pull Request

Sebelum mengajukan Pull Request, pastikan:

- [ ] Fitur sudah sesuai dengan tugas yang diberikan.
- [ ] Tidak ada perubahan yang tidak diperlukan.
- [ ] Dependency sudah diperiksa.
- [ ] Tidak ada error pada proses analisis kode.
- [ ] Fitur sudah diuji.
- [ ] Tidak ada file rahasia yang ikut terunggah.
- [ ] Branch sudah disinkronkan dengan `main`.
- [ ] Commit message sudah sesuai standar.
- [ ] Deskripsi Pull Request menjelaskan perubahan yang dilakukan.

Jalankan pemeriksaan:

```bash
flutter analyze
```

Jika memungkinkan, jalankan pengujian:

```bash
flutter test
```

---

# 📚 10. Referensi Pengembangan

Seluruh pengembangan Rupa Banten harus memperhatikan dua acuan utama:

**1. Brief Tugas Akhir Pemrograman Mobile (Utilitas & UMKM)**

Dokumen ini merupakan acuan utama untuk persyaratan akademik, ruang lingkup fitur, arsitektur, integrasi teknologi, dan deliverables tugas.

**2. Dokumentasi Resmi Flutter**

https://docs.flutter.dev/

Dokumentasi ini digunakan sebagai referensi teknis untuk implementasi Flutter, struktur aplikasi, navigasi, pengelolaan data, testing, dan build aplikasi.

Dokumentasi pendukung:

- Flutter Architecture: https://docs.flutter.dev/app-architecture
- Flutter Testing: https://docs.flutter.dev/testing/overview
- Firebase Flutter Setup: https://firebase.google.com/docs/flutter/setup
- Cloud Firestore: https://firebase.google.com/docs/firestore
- Firebase Authentication: https://firebase.google.com/docs/auth
- GetX: https://pub.dev/packages/get
- SQLite: https://pub.dev/packages/sqflite

Jika terdapat perbedaan antara contoh dokumentasi teknis dan persyaratan tugas, persyaratan akademik pada brief menjadi acuan utama.

---

# 🤝 11. Prinsip Kerja Tim

Seluruh anggota diharapkan menerapkan prinsip:

**Communicate Before Coding.**  
Diskusikan perubahan sebelum mengerjakan bagian yang berpotensi bersinggungan dengan anggota lain.

**Synchronize Before Working.**  
Pastikan branch sudah mendapatkan perubahan terbaru.

**Review Before Merging.**  
Jangan menggabungkan kode tanpa pemeriksaan.

**Keep the Code Clean.**  
Tulis kode yang terstruktur, konsisten, dan mudah dipahami.

**Respect Each Other's Work.**  
Hargai pekerjaan dan kontribusi setiap anggota.

---

## 💚 Let's Build Rupa Banten Together!

Rupa Banten bukan hanya tentang membangun aplikasi marketplace, tetapi juga tentang memperkenalkan potensi UMKM lokal Banten melalui teknologi.

Mari berkolaborasi, saling membantu, dan membangun aplikasi yang bermanfaat.

**RUPA BANTEN — Jelajahi Karya Lokal.**
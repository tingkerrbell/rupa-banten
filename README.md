# RUPA BANTEN
### Jelajahi Karya Lokal.

RUPA BANTEN adalah aplikasi mobile marketplace berbasis Flutter yang bertujuan mempertemukan pelaku UMKM lokal Banten dengan konsumen melalui platform digital yang sederhana, fungsional, dan mudah digunakan.

Aplikasi ini dikembangkan sebagai proyek UAS Pemrograman Mobile dengan fokus pada pengembangan ekosistem digital untuk mendukung pemasaran produk lokal Banten.

---

## 1. Project Overview

**Nama Aplikasi:** RUPA BANTEN  
**Tagline:** Jelajahi Karya Lokal.  
**Platform:** Mobile Application  
**Framework:** Flutter  
**Programming Language:** Dart  
**Backend:** Firebase  
**Database:** Cloud Firestore & SQLite  
**State Management:** GetX  

### Project Goals

- Memperkenalkan dan memasarkan produk UMKM lokal Banten.
- Memudahkan konsumen menemukan dan membeli produk lokal.
- Memberikan fasilitas digital bagi pelaku UMKM untuk mengelola toko dan produk.
- Mengembangkan aplikasi mobile dengan arsitektur yang terstruktur dan mudah dikembangkan.

---

## 2. Features & Scope

### Core Features

1. **Product Catalog** — Menampilkan daftar produk UMKM.
2. **Search** — Mencari produk berdasarkan nama atau kata kunci.
3. **Shopping Cart** — Menambahkan dan mengelola produk dalam keranjang.
4. **Simulated Checkout** — Melakukan proses pemesanan tanpa payment gateway.
5. **Order History** — Melihat riwayat dan status pesanan.

### Supporting Features

- Authentication: Register, Login, Logout.
- Role Management: Buyer dan Seller.
- Product & Store Detail.
- Category and Product Filtering.
- Seller Dashboard.
- Product Management (CRUD).
- Address Management.
- Buyer-Seller Chat.
- Product Image Upload menggunakan Camera/Image Picker.
- Local Data Storage menggunakan SQLite.
- Offline Cache dan Connectivity Handling.

---

## 3. Team Structure & Responsibilities

Proyek ini dikerjakan oleh **3 orang anggota tim**. Seluruh anggota memiliki tanggung jawab sebagai developer dan terlibat langsung dalam proses pengembangan aplikasi.

Pembagian tugas dilakukan berdasarkan kepemilikan modul utama (*primary module ownership*) agar pekerjaan lebih terarah dan mengurangi konflik saat integrasi.

### Developer 1 — Foundation & User Management

Tanggung jawab utama:
- Project setup dan struktur arsitektur aplikasi.
- Authentication (Register, Login, Logout).
- User Profile dan Address Management.
- Role Management (Buyer & Seller).
- GetX Routing, Bindings, dan Dependency Injection.
- Integrasi fondasi aplikasi dan navigasi.

### Developer 2 — Product & Store Management

Tanggung jawab utama:
- Product Catalog.
- Search dan Category Filtering.
- Product Detail dan Store Detail.
- Seller Dashboard.
- Product Management (Create, Read, Update, Delete).
- Upload gambar produk menggunakan Camera/Image Picker.
- Integrasi Firebase Storage dan Firestore untuk data produk.

### Developer 3 — Transaction & Communication

Tanggung jawab utama:
- Shopping Cart.
- Simulated Checkout.
- Order History.
- Order Status Management.
- Buyer-Seller Chat.
- Implementasi dan integrasi kebutuhan penyimpanan lokal SQLite.
- Pengujian alur transaksi.

### Shared Responsibilities — All Developers

Hal-hal berikut merupakan tanggung jawab bersama seluruh anggota:

- Memahami keseluruhan arsitektur dan alur aplikasi.
- Melakukan integrasi antar-modul.
- Melakukan code review dan debugging.
- Melakukan pengujian fitur dan aplikasi.
- Membantu anggota lain ketika mengalami kendala teknis.
- Menjaga konsistensi UI, kode, dan struktur proyek.
- Menyusun dokumentasi teknis.
- Menyiapkan screenshot dan bukti pengujian.
- Menyusun laporan akhir secara bersama-sama.
- Menyiapkan demo dan presentasi aplikasi.

**Catatan:** Pembagian modul bukan batasan mutlak. Setiap anggota diperbolehkan membantu atau mengembangkan bagian lain sesuai kebutuhan tim. Seluruh anggota tetap bertanggung jawab terhadap keberhasilan proyek secara keseluruhan.

---

## 4. Technology Stack

| Technology | Usage |
|---|---|
| Flutter | Mobile application framework |
| Dart | Programming language |
| GetX | State management, routing, dependency injection |
| Firebase Authentication | User authentication |
| Cloud Firestore | Remote database |
| Firebase Storage | Product image storage |
| SQLite (sqflite) | Local database |
| Image Picker | Camera and gallery access |
| connectivity_plus | Network connectivity detection |
| shared_preferences | Lightweight local preferences |
| cached_network_image | Image caching |
| Git & GitHub | Version control and collaboration |

---

## 5. Project Structure

Struktur folder mengikuti pemisahan tanggung jawab antara presentation, data, dan services.

```text
lib/
├── app/
│   ├── routes/
│   └── bindings/
│
├── core/
│   ├── constants/
│   ├── theme/
│   ├── widgets/
│   └── utils/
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
├── modules/
│   ├── auth/
│   ├── home/
│   ├── catalog/
│   ├── product/
│   ├── cart/
│   ├── checkout/
│   ├── orders/
│   ├── seller/
│   ├── profile/
│   └── chat/
│
└── main.dart
```

Setiap modul dapat memiliki:
- `controllers/`
- `views/`
- `bindings/`

Struktur dapat disesuaikan selama pemisahan tanggung jawab dan konsistensi arsitektur tetap dijaga.

---

## 6. Getting Started

### Prerequisites

Pastikan perangkat pengembangan sudah memiliki:

- Git
- Flutter SDK
- Dart SDK
- Visual Studio Code atau Android Studio
- Android SDK / Emulator atau perangkat Android
- Firebase project configuration

### Clone Repository

Buka terminal dan jalankan:

```bash
git clone https://github.com/tingkerrbell/rupa-banten.git
```

Masuk ke folder proyek:

```bash
cd rupa-banten
```

Buka proyek di VS Code:

```bash
code .
```

Install dependencies:

```bash
flutter pub get
```

Periksa perangkat yang tersedia:

```bash
flutter devices
```

Jalankan aplikasi:

```bash
flutter run
```

### Firebase Configuration

Setiap anggota perlu menyiapkan konfigurasi Firebase untuk lingkungan pengembangan masing-masing.

File konfigurasi yang diperlukan antara lain:

```text
android/app/google-services.json
ios/Runner/GoogleService-Info.plist
```

File konfigurasi pribadi dan kredensial tidak boleh diunggah ke repository apabila mengandung informasi sensitif.

Jangan pernah membagikan API key privat, service account, password, atau credential lainnya melalui commit Git.

---

## 7. Git Workflow & Collaboration

Seluruh anggota wajib menggunakan Git dan GitHub untuk mengelola perubahan kode.

### Branch Structure

```text
main
│
├── feature/authentication
├── feature/product-catalog
├── feature/product-management
├── feature/cart-checkout
├── feature/order-history
└── feature/chat
```

Branch `main` merupakan branch utama yang berisi kode hasil integrasi dan perubahan yang telah diperiksa.

**Dilarang mengembangkan fitur langsung di branch `main`.**

### Before Starting Work

Selalu sinkronkan repository sebelum mulai mengerjakan fitur:

```bash
git switch main
git pull origin main
```

Buat branch baru sesuai fitur:

```bash
git switch -c feature/nama-fitur
```

Contoh:

```bash
git switch -c feature/product-catalog
```

### Saving Changes

Sebelum melakukan commit:

```bash
git status
git diff
```

Tambahkan perubahan:

```bash
git add .
```

Commit dengan pesan yang jelas:

```bash
git commit -m "feat: add product catalog"
```

Push branch:

```bash
git push -u origin feature/nama-fitur
```

### Pull Request & Merge

1. Push branch ke GitHub.
2. Buat Pull Request menuju `main`.
3. Anggota lain melakukan review perubahan.
4. Periksa apakah terdapat konflik atau error.
5. Setelah disetujui, lakukan merge.
6. Sinkronkan kembali repository lokal.

Setelah fitur berhasil di-merge:

```bash
git switch main
git pull origin main
```

---

## 8. Rules to Prevent Git Conflicts

Agar proses kolaborasi berjalan lancar, seluruh anggota wajib mengikuti aturan berikut.

### DO

- Selalu `git pull origin main` sebelum memulai pekerjaan.
- Gunakan branch terpisah untuk setiap fitur.
- Lakukan commit secara berkala.
- Gunakan pesan commit yang deskriptif.
- Komunikasikan perubahan pada file yang digunakan bersama.
- Lakukan Pull Request sebelum merge ke `main`.
- Jalankan `flutter analyze` sebelum mengajukan Pull Request.
- Informasikan anggota lain jika ada perubahan struktur atau dependency.

### DON'T

- Jangan melakukan coding langsung di branch `main`.
- Jangan melakukan `git push --force` ke branch bersama.
- Jangan menggunakan `git reset --hard` tanpa memahami dampaknya.
- Jangan mengubah file yang sedang dikerjakan anggota lain tanpa koordinasi.
- Jangan melakukan commit terhadap file konfigurasi rahasia.
- Jangan mengubah dependency di `pubspec.yaml` tanpa menginformasikan anggota lain.
- Jangan menggabungkan perubahan yang belum diperiksa.

### Shared Files — Must Coordinate

Beberapa file berpotensi menimbulkan konflik apabila diubah bersamaan:

- `pubspec.yaml`
- `pubspec.lock`
- `main.dart`
- GetX Routes dan Bindings.
- Core Theme dan Shared Widgets.
- Data Models.
- Firebase Configuration.
- Repository dan Services.
- Android Configuration.

Jika perlu mengubah file-file tersebut, koordinasikan terlebih dahulu melalui grup tim.

### Synchronizing Feature Branch

Jika branch utama sudah mendapatkan pembaruan dari anggota lain, sinkronkan branch fitur:

```bash
git fetch origin
git merge origin/main
```

Jika terjadi konflik:
1. Buka file yang mengalami konflik.
2. Diskusikan perubahan dengan anggota terkait.
3. Selesaikan konflik secara manual.
4. Jalankan kembali aplikasi dan pengujian.
5. Commit hasil penyelesaian konflik.

---

## 9. Commit Message Convention

Gunakan format:

```text
type: short description
```

Jenis commit yang digunakan:

| Type | Description |
|---|---|
| feat | Menambahkan fitur baru |
| fix | Memperbaiki bug |
| style | Perubahan tampilan atau formatting |
| refactor | Perbaikan struktur kode |
| docs | Perubahan dokumentasi |
| test | Menambahkan atau memperbaiki pengujian |
| chore | Konfigurasi dan pemeliharaan proyek |

Contoh:

```bash
git commit -m "feat: add authentication"
git commit -m "feat: implement shopping cart"
git commit -m "fix: resolve checkout validation"
git commit -m "style: improve product detail layout"
git commit -m "docs: update project readme"
```

---

## 10. Testing & Quality Control

Seluruh anggota bertanggung jawab memastikan fitur yang dikembangkan berjalan dengan baik.

Jalankan pemeriksaan kode:

```bash
flutter analyze
```

Jalankan unit dan widget test:

```bash
flutter test
```

Sebelum melakukan integrasi, pastikan:

- Fitur berjalan sesuai kebutuhan.
- Tidak terdapat error kritis.
- Form memiliki validasi.
- Loading, empty, dan error state tersedia.
- Data tersimpan sesuai kebutuhan.
- Navigasi berjalan dengan benar.
- Hak akses Buyer dan Seller diterapkan.
- Fitur inti tetap dapat mengakses data lokal saat offline sesuai kebutuhan.
- Tidak ada credential sensitif di dalam repository.

---

## 11. Documentation & Report Management

Dokumentasi dan laporan akhir merupakan tanggung jawab bersama seluruh anggota tim.

Setiap anggota wajib mendokumentasikan modul yang dikerjakan, termasuk:
- Penjelasan fitur.
- Implementasi teknis.
- Screenshot hasil aplikasi.
- Hasil pengujian.
- Kendala dan solusi.

Penyusunan laporan dilakukan secara kolaboratif dengan pembagian kontribusi berdasarkan bagian yang dikerjakan masing-masing anggota.

### Recommended Documentation Structure

```text
docs/
├── laporan/
│   └── laporan-akhir.pdf
│
├── screenshots/
│   ├── authentication/
│   ├── catalog/
│   ├── transaction/
│   └── profile/
│
└── testing/
    └── test-results.md
```

Seluruh anggota wajib berkontribusi dalam pemeriksaan akhir laporan agar isi dokumentasi sesuai dengan implementasi aplikasi yang sebenarnya.

---

## 12. Development References

Pengembangan aplikasi wajib mengacu pada dua sumber utama:

### Academic Reference

Brief Tugas Akhir Pemrograman Mobile (Utilitas & UMKM) digunakan sebagai acuan utama untuk memastikan seluruh persyaratan akademik terpenuhi.

### Technical References

Dokumentasi resmi Flutter:

- https://docs.flutter.dev/
- https://docs.flutter.dev/app-architecture
- https://docs.flutter.dev/app-architecture/recommendations
- https://docs.flutter.dev/data-and-backend
- https://docs.flutter.dev/testing/overview
- https://docs.flutter.dev/deployment/android

Dokumentasi Firebase:

- https://firebase.google.com/docs/flutter/setup
- https://firebase.google.com/docs/auth
- https://firebase.google.com/docs/firestore
- https://firebase.google.com/docs/storage

Dokumentasi package:

- https://pub.dev/packages/get
- https://pub.dev/packages/sqflite
- https://pub.dev/packages/image_picker
- https://pub.dev/packages/connectivity_plus
- https://pub.dev/packages/shared_preferences

Jika terdapat perbedaan antara referensi teknis dan persyaratan tugas, persyaratan akademik menjadi acuan utama.

---

## 13. Teamwork Principles

Untuk menjaga kualitas dan kelancaran pengembangan, seluruh anggota berkomitmen untuk:

1. Bertanggung jawab terhadap modul yang dikerjakan.
2. Mengutamakan komunikasi sebelum melakukan perubahan pada bagian bersama.
3. Menghargai kontribusi dan hasil pekerjaan anggota lain.
4. Tidak melakukan perubahan sepihak yang berpotensi merusak kode anggota lain.
5. Saling membantu ketika menemukan kendala.
6. Melakukan pengujian sebelum mengintegrasikan perubahan.
7. Berkontribusi dalam penyusunan laporan dan persiapan presentasi.
8. Menjaga repository tetap rapi, aman, dan terstruktur.

**RUPA BANTEN — Jelajahi Karya Lokal.**

Built collaboratively by the RUPA BANTEN Development Team.
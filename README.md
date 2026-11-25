# CIRCLO (Kelompok 3): Upload Material, AI Classification, Profil

Bagian ini mencakup SRS 4.3 (Mengelola Profil), 4.6 (Upload dan Mengelola Material), dan 4.14 (AI Material Classification),
dengan komponen AI sesuai SRS 3.3.3 (Python, Pandas, NumPy, Scikit-learn, Random Forest Regressor, XGBoost) ditambah LLM Gemini.
# ♻️ CIRCLO
### AI-Powered Recycled Material Marketplace

**Menghubungkan kebutuhan material daur ulang dengan solusi yang lebih cerdas.**

CIRCLO adalah platform berbasis web yang dirancang untuk membantu pengguna menemukan, mengenali, dan mengelola kebutuhan material daur ulang secara lebih mudah. Dengan menggabungkan marketplace dan kecerdasan buatan, CIRCLO bertujuan mendukung pemanfaatan kembali material serta membuka peluang ekonomi sirkular.

Browser -> Next.js -> `/api/classify-material` -> CIRCLO AI Service (Python/FastAPI)

- Gemini hanya dipanggil dari `ai-service`, API key-nya tidak pernah ada di Next.js atau browser.
- `/api/classify-material` memeriksa sesi login: hanya Seller yang boleh memakainya (di production wajib login).
- Data material disimpan di Supabase (tabel dan bucket foto, lihat `supabase/materials.sql`).
  Tanpa konfigurasi Supabase aplikasi jalan dalam **mode demo**: data hanya di browser itu sendiri (localStorage).

## Halaman

| Alamat | Untuk | Keterangan |
| --- | --- | --- |
| `/upload-material` | Seller | Form material (Description, Quantity, Condition, Price, Location, Photo). Dengan `?id=` menjadi mode Edit. |
| `/upload-material/result` | Seller | Hasil klasifikasi AI, tombol Edit dan Confirm. |
| `/my-materials` | Seller | Daftar material milik Seller dan tombol Edit. |
| `/profile` | Semua peran | Lihat profil, Edit Profil (Full Name, Phone Number), Keluar. |

Menu navbar mengikuti peran (Buyer, Seller, Pemerintah) di `lib/roles.js`. Pesan sukses setelah redirect
(mis. "Material uploaded successfully") ditampilkan oleh `components/FlashBanner.js` yang sudah ada di Navbar,
jadi halaman milik anggota lain otomatis ikut menampilkannya.

## Pembagian Folder per Sprint

Satu fitur dikerjakan di folder utamanya masing-masing agar perubahan antaranggota tidak saling menimpa.
Komponen khusus fitur diletakkan di `components/<nama-fitur>/`, sedangkan API route di `app/api/<nama-fitur>/`.
File bersama (`components/Navbar.js`, `components/Footer.js`, `lib/auth.js`, `lib/roles.js`, `lib/supabase.js`)
sebaiknya diubah setelah dikoordinasikan agar tidak bentrok.

### Sprint 1

| Fitur | Folder / file utama | Catatan |
| --- | --- | --- |
| Register (Buyer, Seller) | `app/register/page.jsx`, `components/auth/` | Form dan validasi register untuk role buyer/seller. |
| Login (Buyer, Seller, Government) | `app/login/page.jsx`, `components/auth/`, `lib/auth.js`, `lib/roles.js` | Redirect setelah login mengikuti role. Role dibaca dari metadata user. |
| Cari Material: mengirim pesan ke AI | `app/cari-material/page.jsx` | Input pesan dan tampilan percakapan. |
| Cari Material: AI merespons dan memberi rekomendasi | `app/api/chat/route.js`, `app/api/search/route.js`, `ai-service/`, `circlo_ai/` | Frontend di `app/cari-material`; logika respons dan rekomendasi ada di `ai-service/` dan `circlo_ai/`. |
| Upload Material: input form detail material | `app/upload-material/page.js`, `app/upload-material/result/page.js`, `lib/materials.js`, `supabase/materials.sql` | Isian deskripsi, jumlah, kondisi, harga, lokasi, dan foto. Mode edit lewat `?id=`. |
| Upload Material: AI membantu klasifikasi | `app/api/classify-material/route.js`, `app/api/generate-description/route.js`, `ai-service/main.py` | Hasil klasifikasi dan deskripsi AI ditampilkan di `app/upload-material/result/page.js`. |

### Sprint 2

| Fitur | Folder / file utama | Catatan |
| --- | --- | --- |
| Dashboard Buyer | `app/buyer/page.jsx` | Ringkasan dan navigasi utama buyer. |
| Material Catalog | `app/marketplace/page.js` | Daftar material. Saat ini masih placeholder, lanjutkan implementasinya di file ini. |
| Material Detail | `app/katalog/[id]/page.jsx`, `components/MaterialImage.jsx`, `components/MaterialOrderPanel.jsx` | Detail material dan tombol untuk memesan. |
| Dashboard Seller | `app/seller/page.jsx` | Ringkasan dan navigasi utama seller. |
| KPI Ringkasan Penjualan | `app/seller/kpi/page.jsx` | Kartu KPI, pesanan terbaru, dan material terlaris. |
| Mengelola Catalog | `app/seller/catalog/page.jsx`, `app/my-materials/page.js`, `app/upload-material/page.js`, `lib/materials.js` | Daftar, tambah, edit, dan atur status material milik seller. |
| Mengelola Pesanan | `app/seller/orders/page.jsx`, `app/api/orders/route.js` | Konfirmasi pesanan masuk dan pembaruan status pesanan. |
| Checkout: menentukan jumlah pesanan | `app/checkout/page.jsx`, `components/checkout/CheckoutFlow.jsx`, `components/checkout/JumlahPesananStep.jsx` | Langkah pertama checkout. |
| Checkout: mengisi alamat | `components/checkout/AlamatPengirimanStep.jsx` | Langkah kedua checkout. |
| Checkout: pembayaran | `components/checkout/PembayaranStep.jsx` | Langkah ketiga checkout. Integrasi pembayaran belum aktif. |
| Profile (Buyer, Seller) | `app/profile/page.js`, `lib/auth.js`, `lib/roles.js` | Lihat profil, edit nama/telepon, dan keluar. |
| Detail Pesanan (Buyer) | `app/orders/[id]/page.jsx`, `app/orders/page.jsx`, `app/api/orders/route.js` | Detail item, alamat, pembayaran, dan riwayat status pesanan. |

### Sprint 3

| Fitur | Folder / file utama | Catatan |
| --- | --- | --- |
| Cart (Buyer) | `app/cart/page.jsx`, `app/api/cart/route.js`, `app/checkout/cart/page.jsx` | Keranjang tersimpan di server dan bisa langsung masuk ke checkout keranjang. |
| Dashboard Government: KPI Laporan | `app/government/page.jsx`, `app/monitoring/page.jsx`, `components/government/GovernmentContext.jsx`, `app/api/government/route.js` | `/government` mengarah ke `/monitoring`; data KPI dan rekap wilayah diambil dari API government. |
| Dashboard Government: Chart | `components/government/TrenBulanan.jsx`, `components/government/KondisiWilayah.jsx`, `components/government/MatriksPasokan.jsx`, `components/government/NeracaPasokan.jsx` | Visualisasi tren bulanan, kondisi wilayah, matriks, dan neraca pasokan. |
| Dashboard Government: Insight AI | `components/government/InsightAI.jsx`, `app/api/government/insight/route.js`, `circlo_ai/` | Insight memakai endpoint AI khusus government. |
| Chat (Buyer, Seller) | `app/chat/page.jsx`, `components/chat/`, `app/api/percakapan/`, `supabase/chat.sql` | Chat antarpengguna Buyer-Seller dengan tabel `percakapan` dan `pesan_chat`. |

Untuk mencoba halaman sesuai peran saat `npm run dev`, tambahkan query `?role=buyer`, `?role=seller`, atau
`?role=government` pada URL. Contoh: `/checkout?role=buyer`, `/seller/kpi?role=seller`, dan
`/orders/1?role=buyer`.
🌱 *Turn Waste Into Worth.*

---

## 🌍 About CIRCLO

Material yang dianggap tidak terpakai masih memiliki potensi untuk diolah menjadi produk bernilai. Namun, menemukan material yang sesuai, memahami karakteristiknya, dan menghubungkan pihak yang membutuhkan dengan penyedia material dapat menjadi tantangan tersendiri.

**CIRCLO hadir untuk menjembatani kebutuhan tersebut** melalui platform digital yang mengintegrasikan pencarian material, katalog, klasifikasi material, dan asisten AI.

## ✨ Key Features

| Feature | Description |
|---|---|
| 🔎 **Cari Material dengan AI** | Membantu pengguna menemukan material daur ulang berdasarkan kebutuhan melalui interaksi dengan asisten AI. |
| 🛍️ **Marketplace Material** | Menyediakan pengalaman menjelajahi material dan kebutuhan terkait dalam satu platform. |
| 📦 **Katalog Material** | Menampilkan informasi material melalui halaman katalog dan detail material. |
| 🧠 **AI Material Assistant** | Mendukung pencarian dan pemberian rekomendasi material berdasarkan informasi yang tersedia. |
| 🧪 **Klasifikasi Material** | Menyediakan alur klasifikasi material melalui layanan backend. |
| 🔐 **Autentikasi Pengguna** | Menyediakan halaman login dan registrasi untuk mendukung akses pengguna. |
| 📤 **Upload Material** | Menyediakan alur pengunggahan material untuk diproses lebih lanjut. |

## 🛠️ Tech Stack

**Frontend**
- Next.js
- React
- Tailwind CSS
- Lucide React

Terminal 2 (Next.js):

    npm install
    cp .env.example .env.local  # isi nilai pada .env.local, jangan commit
    npm run dev

Di PowerShell jika `npm` diblokir, pakai `npm.cmd`. Gunakan `npm run dev`, bukan `npm start`:
di mode production, halaman Seller menuntut login sungguhan dan akan mengalihkan ke `/login`.

Mencoba tampilan peran tanpa login (hanya `npm run dev`): tambahkan `?role=buyer`, `?role=seller`, atau
`?role=government` di URL, dan `?role=reset` untuk menghapusnya. Tanpa pilihan itu, mode dev dianggap Seller.

## Yang perlu disambungkan dengan anggota lain

- **Login/Register**: role dibaca hanya dari `app_metadata.role` (`buyer`, `seller`, `government`).
  Trigger `handle_new_user` di `supabase/profiles.sql` menyalin role pendaftaran ke `app_metadata.role`
  dengan nilai `buyer` atau `seller` (selain itu `buyer`). Ubah `roleFromUser()` di `lib/roles.js` bila
  sumber role berubah. Alamat login lewat `NEXT_PUBLIC_LOGIN_PATH`.
- **Tabel `materials`**: nama kolom ada di satu fungsi, `toRow()` di `lib/materials.js`. Samakan dengan tabel di Supabase
  atau jalankan `supabase/materials.sql`. Ada kolom baru `kondisi_seller` (isian field Condition).
- **/dashboard dan /marketplace**: tombol Back di Profil menuju `/dashboard`, Confirm menuju `/marketplace`.
  Keduanya sudah tersedia; `/marketplace` menampilkan katalog material.
**Backend & AI**
- Python
- API berbasis Python
- Pemrosesan dan rekomendasi material
- Integrasi layanan AI

**Database & Authentication**
- Supabase

## 🏗️ Project Architecture

CIRCLO menggunakan arsitektur yang memisahkan antarmuka pengguna, API aplikasi, dan pemrosesan AI.

```text
CIRCLO
├── app/                 # Halaman dan API Next.js
│   ├── api/             # API routes
│   ├── buyer/           # Halaman buyer
│   ├── cari-material/   # Pencarian material dengan AI
│   ├── katalog/         # Katalog dan detail material
│   ├── login/            # Autentikasi
│   ├── register/         # Registrasi
│   └── upload-material/ # Unggah material
├── components/          # Komponen antarmuka
├── lib/                 # Helper dan integrasi layanan
├── circlo_ai/           # Modul AI dan rekomendasi
├── dataset/             # Dataset dan data pendukung AI
├── circlo_api.py        # Backend API Python
├── circlo_llm.py        # Integrasi LLM
├── requirements.txt     # Dependensi Python
├── package.json         # Dependensi frontend
└── README.md
```

*Struktur di atas merupakan gambaran komponen utama proyek. Detail direktori dapat berubah mengikuti pengembangan.*

- Data latih harga di `ai-service/data/materials.csv` adalah data contoh sintetis, bukan harga pasar. Estimasi harga
  dikirim di field `estimasi_harga` tetapi belum ditampilkan di UI agar tampilan tetap sama dengan SRS.
- Model Gemini bawaan `ai-service` adalah `gemini-2.5-flash` (di `main.py`, `.env.example`, dan `render.yaml`).
  Nama model sering diganti Google, cek daftar terbaru di https://ai.google.dev/gemini-api/docs/changelog.
## 🚀 Getting Started

Ikuti langkah berikut untuk menjalankan CIRCLO secara lokal.

### Prerequisites

Pastikan perangkat telah memiliki:
- Node.js dan npm
- Python
- Git
- Akun dan konfigurasi Supabase jika ingin menggunakan fitur yang memerlukannya

### 1. Clone Repository

```bash
git clone https://github.com/AgilePemdigi-2026/CIRCLO---KELOMPOK-3.git
cd CIRCLO---KELOMPOK-3
```

### 2. Install Frontend Dependencies

```bash
npm install
```

### 3. Configure Environment Variables

Salin template `.env.example` di root proyek menjadi `.env.local`, lalu isi nilainya:

```bash
cp .env.example .env.local
```

`.env.example` sudah memuat variabel frontend (`NEXT_PUBLIC_*`, `CIRCLO_AI_URL`) dan backend
(`SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, `LLM_*`, `OPENROUTER_*`, `GEMINI_*`, `MIDTRANS_*`).
Gunakan secret milikmu sendiri dan jangan pernah memasukkan nilai asli ke repository.

### 4. Install Python Dependencies

```bash
python -m venv .venv
```

Aktifkan virtual environment di Windows:

```powershell
.\.venv\Scripts\Activate.ps1
```

Kemudian install dependensi:

```bash
pip install -r requirements.txt
```

### 5. Run the Application

Jalankan backend Python dari root proyek:

```bash
uvicorn circlo_api:app --host 127.0.0.1 --port 8000
```

Pastikan alamat backend sama dengan `CIRCLO_AI_URL` di `.env.local`.

Buka terminal kedua, lalu jalankan frontend:

```bash
npm run dev
```

Buka [http://localhost:3000](http://localhost:3000) di browser.

> Jika port berbeda, sesuaikan `--port` dan `CIRCLO_AI_URL` di `.env.local`.

## 👥 Team CIRCLO

Developed collaboratively by the CIRCLO project team.

- **Adit**: Pengembangan fitur dan integrasi aplikasi.
- **Allya**: Pengembangan antarmuka dan autentikasi.
- **Rani**: Pengembangan fitur login dan autentikasi.
- **Maysha**: Pengembangan fitur AI, pencarian material, dan rekomendasi.

*Kontribusi di atas merangkum area pengerjaan berdasarkan integrasi branch; silakan sesuaikan dengan pembagian tugas resmi tim.*

## 🌱 Our Vision

Kami percaya bahwa material yang tidak lagi digunakan bukan berarti kehilangan nilainya.

Melalui CIRCLO, kami ingin membantu menciptakan ekosistem yang menghubungkan material, manusia, dan teknologi untuk mendukung pemanfaatan sumber daya secara lebih berkelanjutan.

**CIRCLO: Discover. Reuse. Create Value.** ♻️

---

<p align="center">
  Made with 💚 by Team CIRCLO
</p>

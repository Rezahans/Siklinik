# Flutter Clinic AI — Starter Project

Aplikasi klinik sederhana yang dibangun dengan **Flutter** (Frontend) dan **FastAPI** (Backend). Proyek ini mencakup fitur pendaftaran pasien, screening kesehatan berbasis AI sederhana, manajemen antrian real-time, dan dashboard dokter.

## 🌟 Fitur Utama

### 🏥 Pasien (Flutter Web)
*   **Pendaftaran & Booking**: Form input data diri dan keluhan.
*   **AI Screening**: Analisis keluhan otomatis untuk menentukan prioritas (Urgent/Normal).
*   **Live Queue**: Melihat status antrian secara real-time.

### 👨‍⚕️ Dokter (Flutter App/APK)
*   **Login Aman**: Autentikasi menggunakan JWT.
*   **Dashboard Antrian**: Melihat daftar pasien yang menunggu.
*   **Manajemen Status**: Memanggil pasien (`Call`) dan menyelesaikan pemeriksaan (`Done`).

### ⚙️ Backend (FastAPI)
*   **REST API**: CRUD untuk booking dan status antrian.
*   **Database**: SQLite (Development) dengan SQLAlchemy ORM.
*   **Authentication**: Token-based auth (OAuth2 Password Bearer).
*   **Real-time**: Polling/WebSocket support (Basic implementation).

---

## 🛠️ Tech Stack

*   **Frontend**: Flutter (Dart) - Support Web, Android, iOS.
*   **Backend**: Python FastAPI.
*   **Database**: SQLite (Default) / PostgreSQL (Production ready).
*   **Container**: Docker support included.

---

## 🚀 Cara Menjalankan (Getting Started)

### Prasyarat
*   Python 3.8+
*   Flutter SDK
*   Git

### 1. Setup Backend

Masuk ke folder backend dan jalankan server:

```bash
cd backend

# 1. Buat Virtual Environment
python -m venv .venv

# 2. Aktifkan Virtual Environment
# Windows:
.venv\Scripts\activate
# Mac/Linux:
# source .venv/bin/activate

# 3. Install Dependencies
pip install -r requirements.txt

# 4. Jalankan Server
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

*Catatan: Database `clinic.db` akan otomatis dibuat saat server dijalankan pertama kali.*

#### Buat Akun Dokter (Opsional)
Secara default, Anda bisa register user baru via API, atau gunakan script/Postman:
`POST http://localhost:8000/auth/register`
Body: `username=admin`, `password=password`

### 2. Setup Frontend

Buka terminal baru dan masuk ke folder flutter_app:

```bash
cd flutter_app

# 1. Ambil dependencies
flutter pub get

# 2. Jalankan di Chrome (Web)
flutter run -d chrome
```

---

## 📂 Struktur Project

```
clinic-project/
├─ backend/                 # FastAPI Project
│  ├─ app/
│  │  ├─ main.py            # Entry point & Routes
│  │  ├─ auth.py            # Authentication Logic
│  │  ├─ db.py              # Database Connection
│  │  ├─ models/            # SQLAlchemy Models
│  │  └─ services/          # AI Logic
│  ├─ requirements.txt
│  └─ Dockerfile
│
├─ flutter_app/             # Flutter Project
│  ├─ lib/
│  │  ├─ main.dart          # Entry point & Routes
│  │  ├─ screens/           # UI Screens (Patient, Doctor, Login)
│  │  └─ services/          # API Integration
│  └─ pubspec.yaml
│
└─ README.md
```

## 📝 API Endpoints

Dokumentasi API interaktif (Swagger UI) dapat diakses di:
`http://localhost:8000/docs`

*   `POST /auth/login`: Login dokter.
*   `POST /appointments`: Buat janji temu baru.
*   `GET /appointments`: Ambil daftar antrian.
*   `POST /ai/screen`: Cek triage berdasarkan keluhan.

---

## 🔒 Keamanan

*   Password disimpan dalam bentuk hash (bcrypt).
*   Endpoint dokter dilindungi dengan JWT Token.
*   CORS diaktifkan untuk akses dari Flutter Web.

---

## 🤝 Kontribusi

Silakan fork repository ini dan buat Pull Request untuk fitur baru!

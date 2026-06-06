# RentSplit Proof

> Expense splitting app for college flatmates — Flask backend + Flutter frontend.

---

## 🚀 Running Locally

### Backend (Flask)

```powershell
cd backend

# 1. Create and activate virtual environment
python -m venv venv
.\venv\Scripts\activate      # Windows

# 2. Install dependencies
pip install -r requirements.txt

# 3. Copy env file and fill in your AWS keys (optional for dev)
copy .env.example .env

# 4. Start the server
python app.py
# → http://localhost:5000
```

### Frontend (Flutter)

> Make sure the backend is running first.
> For Android emulator, the API URL is already set to `http://10.0.2.2:5000/api`.
> For a physical device on the same Wi-Fi, update `apiBaseUrl` in `lib/config/constants.dart`.

```powershell
cd frontend

# 1. Get dependencies
flutter pub get

# 2. Run on connected device / emulator
flutter run
```

---

## 📂 Project Structure

```
rentsplit/
├── backend/
│   ├── app.py             ← Flask app factory + blueprints
│   ├── config.py          ← Dev / prod configuration
│   ├── models.py          ← SQLAlchemy models (User, Flat, Expense, …)
│   ├── routes/
│   │   ├── auth.py        ← POST /signup, /login, GET /profile
│   │   ├── flats.py       ← POST /create, /join; GET /list, /members
│   │   ├── expenses.py    ← POST /add; GET /list, /monthly
│   │   └── bills.py       ← POST /upload (S3 or local)
│   ├── utils/validators.py
│   ├── requirements.txt
│   └── .env.example
└── frontend/
    └── lib/
        ├── main.dart
        ├── config/        ← AppColors, Constants
        ├── models/        ← UserModel, FlatModel, ExpenseModel, SettlementModel
        ├── services/      ← ApiService (Dio singleton)
        ├── controllers/   ← AuthController, FlatController, ExpenseController
        ├── screens/       ← 10 screens (Splash → Settlement)
        └── widgets/       ← CustomAppBar, LoadingDialog, AppSnackbar
```

---

## 🔑 Key API Endpoints

| Method | URL | Auth | Description |
|--------|-----|------|-------------|
| POST | `/api/auth/signup` | ❌ | Create account → JWT |
| POST | `/api/auth/login` | ❌ | Login → JWT |
| GET  | `/api/auth/profile` | ✅ | Get current user |
| POST | `/api/flats/create` | ✅ | Create flat → joining code |
| POST | `/api/flats/join` | ✅ | Join flat by code |
| GET  | `/api/flats/list` | ✅ | My flats |
| POST | `/api/expenses/add` | ✅ | Add expense (auto equal-split) |
| GET  | `/api/expenses/list/<flat_id>` | ✅ | Expense history |
| GET  | `/api/expenses/monthly/<flat_id>/<YYYY-MM>` | ✅ | Settlement report |
| POST | `/api/bills/upload` | ✅ | Upload bill photo |

---

## ☁️ Production Deployment

### Backend → Render.com
1. Push `backend/` to a GitHub repo
2. Create a new **Web Service** on Render
3. Set environment variables from `.env.example`
4. Build command: `pip install -r requirements.txt`
5. Start command: `python app.py`

### Database → PostgreSQL on Render
Set `DATABASE_URL=postgresql://...` in Render environment variables.

### App → Google Play Store
```powershell
flutter build apk --release
# or
flutter build appbundle --release
```

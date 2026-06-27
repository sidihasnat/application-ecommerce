# E-Commerce Mobile App

A Flutter mobile application with a Flask backend for an e-commerce platform supporting both buyers and sellers.

## Tech Stack

- **Mobile**: Flutter with GetX state management
- **Backend**: Flask (Python) REST API
- **Database**: MySQL

## Features

- Product browsing and search
- Shopping cart
- Order management
- Seller dashboard (stock management, sales history)
- User wallet (recharge and withdrawal)
- VIP system
- PDF receipts
- User profiles

## Project Structure

```
flutter-ecommerce/
├── mobile/          # Flutter mobile app
│   └── lib/
│       ├── main.dart
│       ├── controllers/    # GetX controllers
│       └── models/         # Data models
├── backend/         # Flask REST API
│   ├── app.py
│   ├── db.py              # Database config (gitignored)
│   └── db.py.example      # Template for db.py
├── .gitignore
└── README.md
```

## Setup

### Flutter Mobile App

```bash
cd mobile
flutter pub get
flutter run
```

> **Note**: Update the API base URL in `lib/controllers/api_service.dart` to point to your backend.

### Flask Backend

```bash
cd backend
cp db.py.example db.py
# Edit db.py with your MySQL credentials
pip install flask flask-cors mysql-connector-python
python app.py
```

> **Note**: The API is currently hosted at `louly.pythonanywhere.com`.

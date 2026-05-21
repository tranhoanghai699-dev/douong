# Quick Start Guide

## Backend Setup (Quick Reference)

```bash
# 1. Install dependencies
cd backend
npm install

# 2. Update .env with your MySQL credentials
# Edit: backend/.env

# 3. Start the server
npm start
# or for development with auto-reload
npm run dev
```

## Flutter Setup (Quick Reference)

```bash
# 1. Install dependencies
flutter pub get

# 2. Update API URL
# Edit: lib/services/api_client.dart
# Change baseUrl based on your environment

# 3. Run the app
flutter run
```

## API URL by Environment

| Environment | URL |
|---|---|
| Development (localhost) | `http://localhost:3000/api` |
| Android Emulator | `http://10.0.2.2:3000/api` |
| iOS Simulator | `http://localhost:3000/api` |
| Physical Device | `http://YOUR_COMPUTER_IP:3000/api` |

## Testing the API

```bash
# Check if server is running
curl http://localhost:3000/api/health

# Get all products
curl http://localhost:3000/api/products

# Get categories
curl http://localhost:3000/api/categories

# Get user by phone
curl http://localhost:3000/api/users/0123456789
```

## Database Import

```bash
# Import the SQL file (first time only)
mysql -u root -p cafe < erp_douongngon.sql

# Verify tables
mysql -u root -p cafe -e "SHOW TABLES;"
```

## Project Structure

```
clone/
├── backend/                    # Node.js/Express API
│   ├── routes/                # API endpoints
│   │   ├── products.js
│   │   ├── categories.js
│   │   ├── users.js
│   │   ├── orders.js
│   │   ├── addresses.js
│   │   └── vouchers.js
│   ├── server.js              # Express app setup
│   ├── db.js                  # Database connection
│   ├── .env                   # Database credentials
│   ├── package.json
│   └── README.md
│
├── lib/                       # Flutter app
│   ├── services/             # API services
│   │   ├── api_client.dart   # HTTP client
│   │   ├── product_service.dart
│   │   ├── user_service.dart
│   │   ├── order_service.dart
│   │   ├── address_service.dart
│   │   ├── category_service.dart
│   │   ├── firebase_service.dart  # (optional)
│   │   └── payment_service.dart   # (optional)
│   ├── models/
│   ├── views/
│   └── main.dart
│
├── DATABASE_SETUP.md          # Setup guide
└── README.md
```

## Common Issues

### "Connection refused" error
→ Make sure MySQL and Node.js server are running

### "Cannot connect" from Flutter
→ Update API URL in `api_client.dart` to match your environment

### "Port 3000 already in use"
→ Change PORT in `.env` or kill process using port 3000

### "Table doesn't exist"
→ Import the SQL schema: `mysql -u root -p cafe < erp_douongngon.sql`

## File Changes Made

### New Files Created:
- `backend/` directory with complete API
- `lib/services/api_client.dart` - HTTP client
- `lib/services/user_service.dart` - User management
- `lib/services/order_service.dart` - Order management
- `lib/services/address_service.dart` - Address management
- `lib/services/category_service.dart` - Category management
- `DATABASE_SETUP.md` - Comprehensive setup guide
- `backend/README.md` - Backend documentation

### Files Modified:
- `pubspec.yaml` - Added `http` dependency
- `lib/services/product_service.dart` - Updated to use API instead of mock data

## Next Steps

1. ✅ Install backend dependencies: `npm install`
2. ✅ Configure database credentials in `.env`
3. ✅ Start backend server: `npm start`
4. ✅ Test API endpoints with curl or Postman
5. ✅ Update Flutter API URL in `api_client.dart`
6. ✅ Run Flutter app: `flutter run`

You're all set! Your Flutter app is now connected to the MySQL database via the Node.js API.

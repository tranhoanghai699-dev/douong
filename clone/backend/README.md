# Café App Backend API

This is a Node.js/Express backend API that connects your Flutter app to the MySQL database.

## Prerequisites

- Node.js (v14 or higher)
- npm or yarn
- PostgreSQL (or Docker) and pgAdmin if you want to use PostgreSQL

## Setup Instructions

### 1. Install Dependencies

```bash
cd backend
npm install
```

### 2. Configure Database Connection

Edit the `.env` file with your PostgreSQL credentials:

```bash
DB_HOST=localhost
DB_USER=postgres
DB_PASSWORD=your_password_here
DB_NAME=cafe
DB_PORT=5432
PORT=3000
NODE_ENV=development
```

### 3. Import Database Schema (PostgreSQL)

I included `pg_migration.sql` which creates PostgreSQL tables. To import data:

1. Install PostgreSQL and pgAdmin (or use Docker).
2. Open `pgAdmin` → connect to your server → create a database named `cafe`.
3. Open Query Tool and run the contents of `backend/pg_migration.sql`.
4. Convert the MySQL dump `erp_douongngon.sql` INSERT statements to PostgreSQL-compatible INSERTs (remove backticks, convert tinyint -> boolean values, adjust enum values), then run them in pgAdmin. Alternatively, manually insert sample rows.

If you prefer, I can generate converted INSERT statements for the main tables from the dump — tell me if you want that.

### 4. Start the Server

```bash
npm start
```

Or for development with auto-reload:

```bash
npm run dev
```

The API will be available at `http://localhost:3000`

## API Endpoints

### Products
- `GET /api/products` - Get all products
- `GET /api/products/:id` - Get product by ID
- `GET /api/products/category/:categoryId` - Get products by category
- `GET /api/products/hot/list` - Get hot products

### Categories
- `GET /api/categories` - Get all categories
- `GET /api/categories/:id` - Get category by ID

### Users
- `GET /api/users/:phone` - Get user by phone
- `POST /api/users` - Create or update user
- `PUT /api/users/:phone` - Update user profile

### Orders
- `GET /api/orders/user/:phone` - Get user's orders
- `GET /api/orders/:id` - Get order by ID
- `POST /api/orders` - Create order
- `PUT /api/orders/:id` - Update order status

### Addresses
- `GET /api/addresses/user/:phone` - Get user's addresses
- `GET /api/addresses/:id` - Get address by ID
- `POST /api/addresses` - Create address
- `PUT /api/addresses/:id` - Update address
- `DELETE /api/addresses/:id` - Delete address

### Vouchers
- `GET /api/vouchers/user/:phone` - Get user's vouchers
- `GET /api/vouchers/:id` - Get voucher by ID
- `PUT /api/vouchers/:id/use` - Mark voucher as used

## Flutter App Configuration

In `lib/services/api_client.dart`, update the `baseUrl`:

- **For development (localhost)**: `http://localhost:3000/api`
- **For Android emulator**: `http://10.0.2.2:3000/api`
- **For iOS simulator**: `http://localhost:3000/api`
- **For physical device**: `http://YOUR_COMPUTER_IP:3000/api` (e.g., `http://192.168.1.100:3000/api`)

## CORS

The API is configured to accept requests from any origin. For production, update the CORS settings in `server.js`:

```javascript
app.use(cors({
  origin: 'https://yourdomain.com', // Specify your domain
  credentials: true
}));
```

## Troubleshooting

### Connection refused error
- Make sure MySQL is running
- Check database credentials in `.env`
- Verify the database name is correct

### Port already in use
- Change the PORT in `.env` file
- Or kill the process using port 3000: `lsof -ti:3000 | xargs kill -9`

### CORS errors in Flutter app
- Update the `baseUrl` in `api_client.dart` with your computer's IP address
- Make sure the backend server is running and accessible

## Next Steps

1. Run the backend server
2. Update Flutter app's `api_client.dart` with correct server URL
3. Test API endpoints using Postman or curl
4. Run Flutter app with `flutter pub get` then `flutter run`

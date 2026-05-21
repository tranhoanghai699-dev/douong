# Database Connection Setup Guide

This guide explains how to connect your MySQL café database to the Flutter app.

## Architecture Overview

```
MySQL Database
     ↓
Node.js/Express Backend API
     ↓
Flutter App (HTTP Requests)
```

## Step 1: Set Up the MySQL Database

1. Make sure MySQL is installed and running
2. Import the database schema using the SQL file:
   ```bash
   mysql -u root -p cafe < erp_douongngon.sql
   ```
   Or use MySQL Workbench/PhpMyAdmin to import it manually.

3. Verify the database:
   ```bash
   mysql -u root -p cafe -e "SHOW TABLES;"
   ```

You should see these tables:
- addresses
- categories
- order_items
- orders
- products
- stores
- users
- vouchers

## Step 2: Set Up the Backend API

### Windows:
```bash
cd backend
npm install
```

Edit `.env` file with your MySQL credentials:
```env
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_mysql_password
DB_NAME=cafe
DB_PORT=3306
PORT=3000
```

Start the server:
```bash
npm start
```

You should see: `Server is running on http://localhost:3000`

## Step 3: Test the Backend API

Open a new terminal and test:

```bash
# Test API health
curl http://localhost:3000/api/health

# Get all products
curl http://localhost:3000/api/products

# Get all categories
curl http://localhost:3000/api/categories
```

Or use Postman to test the endpoints (see backend/README.md for all endpoints).

## Step 4: Configure Flutter App

### Update the API URL

Edit `lib/services/api_client.dart`:

```dart
class ApiClient {
  static const String baseUrl = 'http://localhost:3000/api';
  // Change this based on your setup:
  // - Android emulator: http://10.0.2.2:3000/api
  // - iOS simulator: http://localhost:3000/api
  // - Physical device: http://YOUR_COMPUTER_IP:3000/api
}
```

### Install Dependencies

In the Flutter project root:
```bash
flutter pub get
```

## Step 5: Run the Flutter App

```bash
flutter run
```

The app should now:
- Load products from the database
- Display categories
- Allow user registration/login
- Create and view orders
- Manage addresses

## API Services in Flutter

The app provides these services:

- **ProductService**: Fetch products and categories
- **UserService**: User registration and profile management
- **OrderService**: Create and view orders
- **AddressService**: Manage delivery addresses
- **CategoryService**: Fetch product categories

## Example Usage in Flutter

```dart
// Fetch products
List<Product> products = await ProductService.fetchProducts();

// Fetch products by category
List<Product> categoryProducts = await ProductService.fetchProductsByCategory('tra-trai-cay');

// Create user
User user = await UserService.createOrUpdateUser(User(
  phone: '0123456789',
  name: 'John Doe',
));

// Get user orders
List<Order> orders = await OrderService.getUserOrders('0123456789');

// Create order
String orderId = await OrderService.createOrder(Order(
  id: 'order-123',
  userPhone: '0123456789',
  totalPrice: 100000,
  status: 'pending',
  items: [/* order items */],
));
```

## Troubleshooting

### Flutter app can't connect to backend

**For Android Emulator:**
- Use `http://10.0.2.2:3000/api` instead of `http://localhost:3000/api`
- Make sure the emulator can access your host machine's network

**For iOS Simulator:**
- Use `http://localhost:3000/api`
- Make sure the backend is running on the same machine

**For Physical Device:**
- Find your computer's IP address:
  - Windows: `ipconfig` (look for IPv4 Address)
  - Mac/Linux: `ifconfig` (look for inet)
- Use `http://YOUR_IP:3000/api` in the Flutter app
- Make sure the device is on the same network as your computer
- Verify firewall isn't blocking port 3000

### Database connection error

```
Error: connect ECONNREFUSED 127.0.0.1:3306
```

- Check if MySQL is running
- Verify credentials in `.env` file
- Make sure the database name is correct

### Port 3000 already in use

```bash
# Kill the process using port 3000 (Windows)
netstat -ano | findstr :3000
taskkill /PID <PID> /F

# Or Mac/Linux
lsof -ti:3000 | xargs kill -9

# Or just change PORT in .env to 3001
```

## Production Deployment

For production, you'll need to:

1. Deploy the Node.js backend to a server (e.g., AWS, DigitalOcean, Heroku)
2. Update the Flutter app's `baseUrl` to your production server
3. Set up proper CORS settings
4. Use environment variables for sensitive data
5. Add authentication/authorization
6. Implement error handling and logging
7. Use HTTPS instead of HTTP

## Next Steps

- Customize the API responses as needed
- Add authentication with JWT tokens
- Implement payment processing
- Add image upload functionality
- Set up database backups
- Monitor API performance

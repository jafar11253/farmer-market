# Farmer Market Flutter App - Complete Documentation

A complete Flutter Android application for a farmer market platform with three user roles: **Admin**, **Farmer**, and **Buyer**. Features Firebase authentication, Firestore database, image handling, shopping cart, order management, and comprehensive admin controls.

## ✅ Project Status: COMPLETE

All three user roles (Admin, Farmer, Buyer) have been successfully implemented with full feature parity.

---

## 🚀 Quick Start

### Prerequisites
- Flutter SDK (v3.9.0+)
- Firebase account
- Android/iOS development environment

### Setup
```bash
# Navigate to project directory
cd e:\dart\Farmer_market

# Install dependencies
flutter pub get

# Run the app
flutter run

# Build APK
flutter build apk
```

### Firebase Setup
1. Add `google-services.json` to `android/app/`
2. Add `GoogleService-Info.plist` to `ios/Runner/`
3. Enable authentication methods in Firebase Console
4. Set up Firestore database with required collections

---

## 📱 Implemented Sections

### 1. **ADMIN SECTION** ✅
**Location:** `lib/admin/`

**Files:**
- `admin_login.dart` - Admin authentication
- `admin_dashboard.dart` - Dashboard with overview
- `admin_users.dart` - Manage users (farmers and buyers)
- `admin_listings.dart` - Manage product listings
- `admin_reports.dart` - View reports and statistics

**Features:**
- User management and status control
- Listing management and moderation
- Analytics and reporting
- Dashboard statistics

**Admin Credentials:**
```
Email: admin@farmermarket.com
Password: [Your admin password]
```

---

### 2. **FARMER SECTION** ✅
**Location:** `lib/farmer/`

**Files:**
- `farmer_registration.dart` - Create new farmer account
- `farmer_login.dart` - Authenticate farmers
- `farmer_dashboard.dart` - Main hub with 4 sections:
  - Dashboard Home (stats, quick actions)
  - Add Product (create new listings)
  - Manage Products (view, edit, delete listings)
  - Profile (view/edit account info)
- `create_product.dart` - Product/listing creation form
- `manage_products.dart` - Product management interface
- `farmer_profile.dart` - Profile viewing and editing

**Features:**
- Product listing creation with image selection
- Manage product inventory and status
- View sales and order statistics
- Profile management
- Product categories and pricing

**Dashboard Stats Displayed:**
- Active Products count
- Total Sales amount
- Total Orders count
- Pending Orders

---

### 3. **BUYER SECTION** ✅
**Location:** `lib/buyer/`

**Files:**
- `buyer_registration.dart` - Create new buyer account
- `buyer_login.dart` - Authenticate buyers
- `buyer_dashboard.dart` - Main hub with 5 sections:
  - Dashboard Home (stats, quick actions)
  - Browse Products (grid with filters)
  - Shopping Cart (item management)
  - Order History (tracking)
  - Profile (view/edit account)
- `browse_products.dart` - Product catalog with filtering
- `product_detail.dart` - Detailed product view
- `cart.dart` - Shopping cart management
- `checkout.dart` - Order placement
- `orders.dart` - Order history and status
- `buyer_profile.dart` - Profile management

**Features:**
- Browse products by category and district
- Filter products with multiple options
- Add items to cart with quantity control
- Checkout with delivery information
- Multiple payment methods (Credit Card, Debit Card, Mobile Money, Bank Transfer)
- Order tracking and history
- Profile management

---

## 📍 Route Reference

| Route | Purpose | File |
|-------|---------|------|
| `/` | Home page | lib/home_page.dart |
| `/farmer-register` | Farmer registration | lib/farmer/farmer_registration.dart |
| `/farmer-login` | Farmer login | lib/farmer/farmer_login.dart |
| `/farmer-dashboard` | Farmer main area | lib/farmer/farmer_dashboard.dart |
| `/buyer-register` | Buyer registration | lib/buyer/buyer_registration.dart |
| `/buyer-login` | Buyer login | lib/buyer/buyer_login.dart |
| `/buyer-dashboard` | Buyer main area | lib/buyer/buyer_dashboard.dart |
| `/checkout` | Checkout page | lib/buyer/checkout.dart |
| `/admin-login` | Admin login | lib/admin/admin_login.dart |
| `/admin-dashboard` | Admin main area | lib/admin/admin_dashboard.dart |

---

## 🔧 Service Methods Reference

### **AuthService** (`lib/services/auth_service.dart`)

**Farmer Authentication:**
```dart
farmerRegister(email, password, name, district, bio)
farmerLogin(email, password)
```

**Buyer Authentication:**
```dart
buyerRegister(email, password, name, district)
buyerLogin(email, password)
```

**Admin Authentication:**
```dart
adminLogin(email, password)
```

---

### **FirestoreService** (`lib/services/firestore_service.dart`)

**Farmer Operations:**
```dart
createListing()                    // Create product listing
getFarmerListings()               // Get farmer's products
getFarmerProfile()                // Get farmer profile
updateFarmerProfile()             // Update farmer info
getFarmerStats()                  // Get dashboard statistics
```

**Buyer Operations:**
```dart
getListings()                     // Get all active listings
getListingsByCategory()           // Get listings by category
getListingsByDistrict()           // Get listings by district
getProductDetail()                // Get product details
createOrder()                     // Create new order
getBuyerOrders()                  // Get buyer's order history
updateOrderStatus()               // Update order status
```

**Admin Operations:**
```dart
getAllUsers()                     // Get all users
getUsersByRole()                  // Get users by role
deleteUser()                      // Delete user
updateUserStatus()                // Update user status
getAllListings()                  // Get all listings
getListingsByStatus()             // Get listings by status
updateListingStatus()             // Update listing status
deleteListing()                   // Delete listing
getAllOrders()                    // Get all orders
getTotalRevenue()                 // Get total revenue
getDashboardStats()               // Get dashboard stats
getReportedListings()             // Get reported listings
getReviews()                      // Get reviews
```

---

## 🗄️ Firestore Collections Structure

### **users** collection
```
- uid (document ID)
- name
- email
- role (farmer/buyer/admin)
- district
- bio/address
- phone
- created_at
- updated_at
```

### **listings** collection
```
- id (document ID)
- title
- description
- category (Vegetables, Fruits, Grains, Dairy, Other)
- price
- quantity
- farmer_id
- farmer_name
- image_url
- status (active/sold/ended)
- sale_type (fixed_price/auction)
- created_at
- updated_at
```

### **orders** collection
```
- id (document ID)
- buyer_id
- items (array of order items)
- delivery_address
- payment_method
- total_price
- status (pending/shipped/delivered)
- created_at
- updated_at
```

---

## 📋 Step-by-Step Firebase Setup

### 1. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a new project"
3. Name it "FarmerMarket"
4. Enable Google Analytics (optional)
5. Click "Create project"

### 2. Android Setup
1. In Firebase Console → Project Settings
2. Add Android app with package name: `com.example.farmer_market`
3. Download `google-services.json`
4. Place it in: `android/app/google-services.json`
5. Update `android/build.gradle`:
   ```gradle
   buildscript {
     dependencies {
       classpath 'com.google.gms:google-services:4.3.15'
     }
   }
   ```
6. Update `android/app/build.gradle` (add at bottom):
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

### 3. iOS Setup
1. In Firebase Console → Project Settings
2. Add iOS app with bundle ID: `com.example.farmerMarket`
3. Download `GoogleService-Info.plist`
4. Open `ios/Runner.xcworkspace`
5. Drag and drop `GoogleService-Info.plist` into Xcode
6. Ensure "Copy items if needed" is checked

### 4. Configure Firebase
Edit `lib/services/firebase_options.dart` and update with your Firebase credentials:
- `apiKey`
- `appId`
- `projectId`
- `authDomain`
- `databaseURL`
- `storageBucket`
- `messagingSenderId`

### 5. Create Firestore Collections
In Firebase Console:
1. Go to **Firestore Database** → Create Database
2. Start in test mode (for development)
3. Create collections: **users**, **listings**, **orders**

---

## 📦 Dependencies

- `firebase_core` - Firebase initialization
- `firebase_auth` - Authentication
- `cloud_firestore` - Database
- `firebase_storage` - Image storage
- `provider` - State management
- `intl` - Date formatting
- `cached_network_image` - Image caching
- `image_picker` - Image selection

---

## 🏗️ Project File Structure

```
lib/
├── main.dart                          # App entry point
├── home_page.dart                     # Home/landing page
├── services/
│   ├── auth_service.dart             # Authentication logic
│   ├── firestore_service.dart        # Firestore operations
│   └── firebase_options.dart         # Firebase config
├── admin/
│   ├── admin_login.dart
│   ├── admin_dashboard.dart
│   ├── admin_users.dart
│   ├── admin_listings.dart
│   └── admin_reports.dart
├── farmer/
│   ├── farmer_registration.dart
│   ├── farmer_login.dart
│   ├── farmer_dashboard.dart
│   ├── create_product.dart
│   ├── manage_products.dart
│   └── farmer_profile.dart
└── buyer/
    ├── buyer_registration.dart
    ├── buyer_login.dart
    ├── buyer_dashboard.dart
    ├── browse_products.dart
    ├── product_detail.dart
    ├── cart.dart
    ├── checkout.dart
    ├── orders.dart
    └── buyer_profile.dart
```

---

## 🔐 Authentication Flow

**Farmer:**
Home → Register/Login → Dashboard (4 tabs) → Manage Products, Create Listings, View Profile

**Buyer:**
Home → Register/Login → Dashboard (5 tabs) → Browse Products, Cart, Checkout, Orders, Profile

**Admin:**
Login → Dashboard (4 sections) → Users, Listings, Reports, Analytics

---

## 📞 Support Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Firestore Guide](https://firebase.google.com/docs/firestore)
- [Firebase Authentication](https://firebase.google.com/docs/auth)

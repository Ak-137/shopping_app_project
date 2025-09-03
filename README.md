# Shopping App

A fully functional Flutter shopping app built with clean architecture, featuring user authentication, product catalog, shopping cart, and wishlist functionality.

## Features

### Implemented Features

* **User Authentication**

  * User registration and login
  * Password validation and encryption
  * Session management with SharedPreferences
  * Profile management and editing

* **Product Catalog**

  * Browse products by categories
  * Search products by name or description
  * Product details with images, ratings, and reviews
  * Sale price and discount indicators
  * Stock availability tracking

* **Shopping Cart**

  * Add/remove products to/from cart
  * Update product quantities
  * Cart persistence across app sessions
  * Order summary with totals

* **Wishlist**

  * Save favorite products
  * Toggle wishlist status from product cards
  * Persistent wishlist storage

* **User Interface**

  * Modern Material Design 3 UI
  * Responsive design for different screen sizes
  * Beautiful animations and transitions
  * Dark/Light theme support (theme structure ready)

## Architecture


```
lib/
├── core/                    # Core utilities and constants
│   ├── constants/          # App constants and colors
│   └── utils/              # Validators and utilities
├── data/                   # Data layer
│   ├── models/            # Data models (User, Product, CartItem, Order)
│   └── repositories/      # Data repositories
├── business_logic/        # Business logic layer (BLoC)
│   ├── auth/             # Authentication BLoC
│   ├── products/         # Products BLoC
│   └── cart/             # Cart & Wishlist BLoC
├── presentation/          # Presentation layer
│   ├── screens/          # App screens
│   └── widgets/          # Reusable widgets
└── services/             # Services (Database, Authentication)
```

## Tech Stack

* **Framework**: Flutter 3.35.2
* **Language**: Dart 3.9.0
* **State Management**: BLoC/Cubit Pattern
* **Local Database**: SQLite (sqflite)
* **Navigation**: go\_router
* **Form Validation**: formz + custom validators
* **Image Caching**: cached\_network\_image
* **Architecture**: Clean Architecture + BLoC



## Getting Started

### Installation

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd flutter_application_1
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Run the app**

   ```bash
   flutter run
   ```

### Demo Credentials

For testing purposes, use these demo credentials:

* **Username/Email**: `demo@example.com` or `demo`
* **Password**: `demo123`

## Testing

### Run Unit Tests

```bash
flutter test test/unit/
```

### Run All Tests

```bash
flutter test
```

### Test Coverage

```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## App Screens

1. Splash Screen – App initialization and route checking
2. Authentication – Login and Registration Screens
3. Home Screen – Product catalog with search and filtering
4. Product Details – Product view with add-to-cart option
5. Shopping Cart – Cart management and checkout
6. Profile Screen – User profile and account management

## UI/UX Features

* Material Design 3 components
* Responsive layouts
* Smooth animations and transitions
* Error handling with user-friendly messages
* Loading states with progress indicators
* Empty states with helpful guidance
* Real-time form validation


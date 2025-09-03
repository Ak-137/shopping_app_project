import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../core/constants/app_constants.dart';

class DatabaseService {
  static Database? _database;
  static final DatabaseService _instance = DatabaseService._internal();

  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, AppConstants.databaseName);

    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create users table
    await db.execute('''
      CREATE TABLE ${AppConstants.usersTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        phone TEXT,
        profile_image TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create products table
    await db.execute('''
      CREATE TABLE ${AppConstants.productsTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        category TEXT NOT NULL,
        image_url TEXT NOT NULL,
        stock_quantity INTEGER NOT NULL DEFAULT 0,
        rating REAL DEFAULT 0.0,
        review_count INTEGER DEFAULT 0,
        is_on_sale INTEGER DEFAULT 0,
        sale_price REAL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create cart_items table
    await db.execute('''
      CREATE TABLE ${AppConstants.cartItemsTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES ${AppConstants.usersTable}(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES ${AppConstants.productsTable}(id) ON DELETE CASCADE,
        UNIQUE(user_id, product_id)
      )
    ''');

    // Create wishlist table
    await db.execute('''
      CREATE TABLE ${AppConstants.wishlistTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES ${AppConstants.usersTable}(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES ${AppConstants.productsTable}(id) ON DELETE CASCADE,
        UNIQUE(user_id, product_id)
      )
    ''');

    // Create orders table
    await db.execute('''
      CREATE TABLE ${AppConstants.ordersTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        total_amount REAL NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        shipping_address TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES ${AppConstants.usersTable}(id) ON DELETE CASCADE
      )
    ''');

    // Create order_items table
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        price REAL NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (order_id) REFERENCES ${AppConstants.ordersTable}(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES ${AppConstants.productsTable}(id) ON DELETE CASCADE
      )
    ''');

    // Insert sample data
    await _insertSampleData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades
    if (oldVersion < newVersion) {
      // Add migration logic here if needed
    }
  }

  Future<void> _insertSampleData(Database db) async {
    // Insert sample products
    final sampleProducts = [
      {
        'name': 'iPhone 14 Pro',
        'description':
            'Latest iPhone with Pro camera system and A16 Bionic chip',
        'price': 999.99,
        'category': 'Electronics',
        'image_url':
            'https://store.storeimages.cdn-apple.com/4982/as-images.apple.com/is/iphone-14-pro-model-unselect-gallery-1-202209.jpeg',
        'stock_quantity': 50,
        'rating': 4.8,
        'review_count': 1245,
        'is_on_sale': 1,
        'sale_price': 899.99,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
      {
        'name': 'Samsung Galaxy S23',
        'description':
            'Flagship Android phone with excellent camera and performance',
        'price': 849.99,
        'category': 'Electronics',
        'image_url':
            'https://images.samsung.com/is/image/samsung/p6pim/us/galaxy-s23/gallery/us-galaxy-s23-s911-sm-s911bzkeaaa-thumb-534846115',
        'stock_quantity': 30,
        'rating': 4.6,
        'review_count': 856,
        'is_on_sale': 0,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
      {
        'name': 'MacBook Pro 14"',
        'description': 'Professional laptop with M2 Pro chip for power users',
        'price': 1999.99,
        'category': 'Electronics',
        'image_url':
            'https://store.storeimages.cdn-apple.com/4982/as-images.apple.com/is/macbook-pro-14-m2-pro-silver-select-202301.jpeg',
        'stock_quantity': 15,
        'rating': 4.9,
        'review_count': 432,
        'is_on_sale': 0,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
      {
        'name': 'Nike Air Max 90',
        'description': 'Classic running shoes with Air Max technology',
        'price': 120.00,
        'category': 'Clothing',
        'image_url':
            'https://static.nike.com/a/images/t_PDP_1728_v1/f_auto,q_auto:eco/00375837-849f-4f17-ba24-d201d27be49b/air-max-90-shoes-6n7roP.png',
        'stock_quantity': 75,
        'rating': 4.4,
        'review_count': 2341,
        'is_on_sale': 1,
        'sale_price': 99.99,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
      {
        'name': 'The Great Gatsby',
        'description': 'Classic American novel by F. Scott Fitzgerald',
        'price': 12.99,
        'category': 'Books',
        'image_url':
            'https://images-na.ssl-images-amazon.com/images/I/81QuEGw8VPL.jpg',
        'stock_quantity': 100,
        'rating': 4.2,
        'review_count': 5678,
        'is_on_sale': 0,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      },
    ];

    for (final product in sampleProducts) {
      await db.insert(AppConstants.productsTable, product);
    }

    // Insert demo user for easy testing
    await db.insert(AppConstants.usersTable, {
      'username': 'demo',
      'email': 'demo@example.com',
      'password_hash':
          'demo123', // In production, this should be properly hashed
      'first_name': 'Demo',
      'last_name': 'User',
      'phone': '+1234567890',
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  Future<void> deleteDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, AppConstants.databaseName);
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}

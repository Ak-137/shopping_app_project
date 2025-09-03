import '../models/product.dart';
import '../../services/database_service.dart';
import '../../core/constants/app_constants.dart';

class ProductRepository {
  final DatabaseService _databaseService = DatabaseService();

  /// Get all products
  Future<List<Product>> getAllProducts() async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        AppConstants.productsTable,
        orderBy: 'created_at DESC',
      );

      return maps.map((map) => Product.fromMap(map)).toList();
    } catch (e) {
      print('Error getting all products: $e');
      return [];
    }
  }

  /// Get product by ID
  Future<Product?> getProductById(int id) async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        AppConstants.productsTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return Product.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error getting product by ID: $e');
      return null;
    }
  }

  /// Get products by category
  Future<List<Product>> getProductsByCategory(String category) async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        AppConstants.productsTable,
        where: 'category = ?',
        whereArgs: [category],
        orderBy: 'name ASC',
      );

      return maps.map((map) => Product.fromMap(map)).toList();
    } catch (e) {
      print('Error getting products by category: $e');
      return [];
    }
  }

  /// Search products by name or description
  Future<List<Product>> searchProducts(String query) async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        AppConstants.productsTable,
        where: 'name LIKE ? OR description LIKE ?',
        whereArgs: ['%$query%', '%$query%'],
        orderBy: 'name ASC',
      );

      return maps.map((map) => Product.fromMap(map)).toList();
    } catch (e) {
      print('Error searching products: $e');
      return [];
    }
  }

  /// Get products on sale
  Future<List<Product>> getProductsOnSale() async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        AppConstants.productsTable,
        where: 'is_on_sale = ?',
        whereArgs: [1],
        orderBy: 'sale_price ASC',
      );

      return maps.map((map) => Product.fromMap(map)).toList();
    } catch (e) {
      print('Error getting products on sale: $e');
      return [];
    }
  }

  /// Get featured products (top rated)
  Future<List<Product>> getFeaturedProducts({int limit = 10}) async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        AppConstants.productsTable,
        orderBy: 'rating DESC, review_count DESC',
        limit: limit,
      );

      return maps.map((map) => Product.fromMap(map)).toList();
    } catch (e) {
      print('Error getting featured products: $e');
      return [];
    }
  }

  /// Get products by price range
  Future<List<Product>> getProductsByPriceRange(
    double minPrice,
    double maxPrice,
  ) async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        AppConstants.productsTable,
        where: 'price BETWEEN ? AND ?',
        whereArgs: [minPrice, maxPrice],
        orderBy: 'price ASC',
      );

      return maps.map((map) => Product.fromMap(map)).toList();
    } catch (e) {
      print('Error getting products by price range: $e');
      return [];
    }
  }

  /// Create new product (admin function)
  Future<int?> createProduct(Product product) async {
    try {
      final db = await _databaseService.database;
      final productMap = product.toMap();
      productMap.remove('id'); // Remove id for auto increment

      final id = await db.insert(AppConstants.productsTable, productMap);
      return id;
    } catch (e) {
      print('Error creating product: $e');
      return null;
    }
  }

  /// Update product (admin function)
  Future<bool> updateProduct(Product product) async {
    try {
      final db = await _databaseService.database;
      final productMap = product.toMap();

      final count = await db.update(
        AppConstants.productsTable,
        productMap,
        where: 'id = ?',
        whereArgs: [product.id],
      );

      return count > 0;
    } catch (e) {
      print('Error updating product: $e');
      return false;
    }
  }

  /// Delete product (admin function)
  Future<bool> deleteProduct(int productId) async {
    try {
      final db = await _databaseService.database;
      final count = await db.delete(
        AppConstants.productsTable,
        where: 'id = ?',
        whereArgs: [productId],
      );

      return count > 0;
    } catch (e) {
      print('Error deleting product: $e');
      return false;
    }
  }

  /// Update product stock
  Future<bool> updateProductStock(int productId, int newStock) async {
    try {
      final db = await _databaseService.database;
      final count = await db.update(
        AppConstants.productsTable,
        {
          'stock_quantity': newStock,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [productId],
      );

      return count > 0;
    } catch (e) {
      print('Error updating product stock: $e');
      return false;
    }
  }

  /// Get all categories
  Future<List<String>> getAllCategories() async {
    try {
      final db = await _databaseService.database;
      final maps = await db.rawQuery(
        'SELECT DISTINCT category FROM ${AppConstants.productsTable} ORDER BY category ASC',
      );

      return maps.map((map) => map['category'] as String).toList();
    } catch (e) {
      print('Error getting categories: $e');
      return AppConstants.productCategories;
    }
  }
}

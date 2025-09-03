import '../models/cart_item.dart';
import '../models/product.dart';
import '../../services/database_service.dart';
import '../../core/constants/app_constants.dart';

class CartRepository {
  final DatabaseService _databaseService = DatabaseService();

  /// Get all cart items for a user
  Future<List<CartItem>> getCartItems(int userId) async {
    try {
      final db = await _databaseService.database;

      // Join cart items with products to get product details
      final maps = await db.rawQuery(
        '''
        SELECT 
          c.*,
          p.name, p.description, p.price, p.category, p.image_url,
          p.stock_quantity, p.rating, p.review_count, p.is_on_sale, p.sale_price,
          p.created_at as product_created_at, p.updated_at as product_updated_at
        FROM ${AppConstants.cartItemsTable} c
        JOIN ${AppConstants.productsTable} p ON c.product_id = p.id
        WHERE c.user_id = ?
        ORDER BY c.created_at DESC
      ''',
        [userId],
      );

      return maps.map((map) {
        // Create product from joined data
        final product = Product.fromMap({
          'id': map['product_id'],
          'name': map['name'],
          'description': map['description'],
          'price': map['price'],
          'category': map['category'],
          'image_url': map['image_url'],
          'stock_quantity': map['stock_quantity'],
          'rating': map['rating'],
          'review_count': map['review_count'],
          'is_on_sale': map['is_on_sale'],
          'sale_price': map['sale_price'],
          'created_at': map['product_created_at'],
          'updated_at': map['product_updated_at'],
        });

        // Create cart item with product
        return CartItem.fromMap({
          'id': map['id'],
          'user_id': map['user_id'],
          'product_id': map['product_id'],
          'quantity': map['quantity'],
          'created_at': map['created_at'],
          'updated_at': map['updated_at'],
        }).copyWith(product: product);
      }).toList();
    } catch (e) {
      print('Error getting cart items: $e');
      return [];
    }
  }

  /// Add item to cart
  Future<int?> addToCart(CartItem cartItem) async {
    try {
      final db = await _databaseService.database;

      // Check if item already exists
      final existing = await db.query(
        AppConstants.cartItemsTable,
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [cartItem.userId, cartItem.productId],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        // Update existing item quantity
        final existingItem = CartItem.fromMap(existing.first);
        final newQuantity = existingItem.quantity + cartItem.quantity;

        await updateCartItemQuantity(existingItem.id!, newQuantity);
        return existingItem.id;
      } else {
        // Insert new item
        final cartMap = cartItem.toMap();
        cartMap.remove('id'); // Remove id for auto increment

        final id = await db.insert(AppConstants.cartItemsTable, cartMap);
        return id;
      }
    } catch (e) {
      print('Error adding to cart: $e');
      return null;
    }
  }

  /// Remove item from cart
  Future<bool> removeFromCart(int productId, int userId) async {
    try {
      final db = await _databaseService.database;
      final count = await db.delete(
        AppConstants.cartItemsTable,
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [userId, productId],
      );

      return count > 0;
    } catch (e) {
      print('Error removing from cart: $e');
      return false;
    }
  }

  /// Update cart item quantity
  Future<bool> updateCartItemQuantity(int cartItemId, int quantity) async {
    try {
      final db = await _databaseService.database;
      final count = await db.update(
        AppConstants.cartItemsTable,
        {'quantity': quantity, 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [cartItemId],
      );

      return count > 0;
    } catch (e) {
      print('Error updating cart item quantity: $e');
      return false;
    }
  }

  /// Clear all cart items for a user
  Future<bool> clearCart(int userId) async {
    try {
      final db = await _databaseService.database;
      final count = await db.delete(
        AppConstants.cartItemsTable,
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      return count >= 0; // 0 or more items deleted is success
    } catch (e) {
      print('Error clearing cart: $e');
      return false;
    }
  }

  /// Get cart item count for a user
  Future<int> getCartItemCount(int userId) async {
    try {
      final db = await _databaseService.database;
      final result = await db.rawQuery(
        'SELECT SUM(quantity) as total FROM ${AppConstants.cartItemsTable} WHERE user_id = ?',
        [userId],
      );

      return result.first['total'] as int? ?? 0;
    } catch (e) {
      print('Error getting cart item count: $e');
      return 0;
    }
  }

  /// Add product to wishlist
  Future<bool> addToWishlist(int productId, int userId) async {
    try {
      final db = await _databaseService.database;

      // Check if already in wishlist
      final existing = await db.query(
        AppConstants.wishlistTable,
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [userId, productId],
        limit: 1,
      );

      if (existing.isEmpty) {
        await db.insert(AppConstants.wishlistTable, {
          'user_id': userId,
          'product_id': productId,
          'created_at': DateTime.now().toIso8601String(),
        });
      }

      return true;
    } catch (e) {
      print('Error adding to wishlist: $e');
      return false;
    }
  }

  /// Remove product from wishlist
  Future<bool> removeFromWishlist(int productId, int userId) async {
    try {
      final db = await _databaseService.database;
      final count = await db.delete(
        AppConstants.wishlistTable,
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [userId, productId],
      );

      return count > 0;
    } catch (e) {
      print('Error removing from wishlist: $e');
      return false;
    }
  }

  /// Get wishlist items for a user
  Future<List<Product>> getWishlistItems(int userId) async {
    try {
      final db = await _databaseService.database;

      // Join wishlist with products to get product details
      final maps = await db.rawQuery(
        '''
        SELECT p.*
        FROM ${AppConstants.wishlistTable} w
        JOIN ${AppConstants.productsTable} p ON w.product_id = p.id
        WHERE w.user_id = ?
        ORDER BY w.created_at DESC
      ''',
        [userId],
      );

      return maps.map((map) => Product.fromMap(map)).toList();
    } catch (e) {
      print('Error getting wishlist items: $e');
      return [];
    }
  }

  /// Check if product is in wishlist
  Future<bool> isInWishlist(int productId, int userId) async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        AppConstants.wishlistTable,
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [userId, productId],
        limit: 1,
      );

      return maps.isNotEmpty;
    } catch (e) {
      print('Error checking wishlist: $e');
      return false;
    }
  }
}

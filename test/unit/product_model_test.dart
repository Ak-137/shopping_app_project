import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/data/models/product.dart';

void main() {
  group('Product Model Tests', () {
    test('should create product from map correctly', () {
      final productMap = {
        'id': 1,
        'name': 'Test Product',
        'description': 'Test Description',
        'price': 99.99,
        'category': 'Test Category',
        'image_url': 'https://example.com/image.jpg',
        'stock_quantity': 10,
        'rating': 4.5,
        'review_count': 100,
        'is_on_sale': 1,
        'sale_price': 79.99,
        'created_at': '2023-01-01T00:00:00.000Z',
        'updated_at': '2023-01-01T00:00:00.000Z',
      };

      final product = Product.fromMap(productMap);

      expect(product.id, 1);
      expect(product.name, 'Test Product');
      expect(product.price, 99.99);
      expect(product.isOnSale, true);
      expect(product.salePrice, 79.99);
    });

    test('should calculate effective price correctly', () {
      final regularProduct = Product(
        name: 'Regular Product',
        description: 'Description',
        price: 100.0,
        category: 'Category',
        imageUrl: 'image.jpg',
        stockQuantity: 10,
        isOnSale: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final saleProduct = Product(
        name: 'Sale Product',
        description: 'Description',
        price: 100.0,
        category: 'Category',
        imageUrl: 'image.jpg',
        stockQuantity: 10,
        isOnSale: true,
        salePrice: 80.0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(regularProduct.effectivePrice, 100.0);
      expect(saleProduct.effectivePrice, 80.0);
    });

    test('should calculate discount percentage correctly', () {
      final product = Product(
        name: 'Discount Product',
        description: 'Description',
        price: 100.0,
        category: 'Category',
        imageUrl: 'image.jpg',
        stockQuantity: 10,
        isOnSale: true,
        salePrice: 75.0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(product.discountPercentage, 25.0);
    });

    test('should check stock availability correctly', () {
      final inStockProduct = Product(
        name: 'In Stock Product',
        description: 'Description',
        price: 100.0,
        category: 'Category',
        imageUrl: 'image.jpg',
        stockQuantity: 5,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final outOfStockProduct = Product(
        name: 'Out of Stock Product',
        description: 'Description',
        price: 100.0,
        category: 'Category',
        imageUrl: 'image.jpg',
        stockQuantity: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(inStockProduct.isInStock, true);
      expect(outOfStockProduct.isInStock, false);
    });

    test('should convert to map correctly', () {
      final product = Product(
        id: 1,
        name: 'Test Product',
        description: 'Test Description',
        price: 99.99,
        category: 'Test Category',
        imageUrl: 'https://example.com/image.jpg',
        stockQuantity: 10,
        rating: 4.5,
        reviewCount: 100,
        isOnSale: true,
        salePrice: 79.99,
        createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
        updatedAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
      );

      final productMap = product.toMap();

      expect(productMap['id'], 1);
      expect(productMap['name'], 'Test Product');
      expect(productMap['price'], 99.99);
      expect(productMap['is_on_sale'], 1);
      expect(productMap['sale_price'], 79.99);
    });
  });
}

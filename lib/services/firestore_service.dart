import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lecture_10_exercises/models/product.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get stream of all products
  Stream<List<Product>> getProductsStream() {
    return _firestore
        .collection('products')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Product.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  // Get single product by ID
  Future<Product?> getProduct(String productId) async {
    try {
      final doc = await _firestore.collection('products').doc(productId).get();
      if (doc.exists) {
        return Product.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      print('Error getting product: $e');
      return null;
    }
  }

  // Get user's favorite products stream
  Stream<List<String>> getFavoriteProductIdsStream() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toList());
  }

  // Check if a product is favorite
  Stream<bool> isProductFavoriteStream(String productId) {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value(false);
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(productId)
        .snapshots()
        .map((snapshot) => snapshot.exists);
  }

  // Toggle favorite status
  Future<void> toggleFavorite(String productId) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    final favoriteRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(productId);

    final doc = await favoriteRef.get();
    if (doc.exists) {
      // Remove from favorites
      await favoriteRef.delete();
    } else {
      // Add to favorites
      await favoriteRef.set({
        'addedAt': FieldValue.serverTimestamp(),
        'productId': productId,
      });
    }
  }

  // Get favorite products with details
  Stream<List<Product>> getFavoriteProductsStream() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .snapshots()
        .asyncMap((snapshot) async {
      final favoriteProductIds = snapshot.docs.map((doc) => doc.id).toList();
      
      if (favoriteProductIds.isEmpty) {
        return [];
      }

      // Fetch product details for each favorite
      final products = <Product>[];
      for (final productId in favoriteProductIds) {
        final product = await getProduct(productId);
        if (product != null) {
          products.add(product);
        }
      }
      
      return products;
    });
  }

  // Add a new product (for testing/admin purposes)
  Future<void> addProduct(Product product) async {
    await _firestore.collection('products').doc(product.id).set(product.toMap());
  }

  // Update existing product
  Future<void> updateProduct(Product product) async {
    await _firestore.collection('products').doc(product.id).update(product.toMap());
  }

  // Delete product
  Future<void> deleteProduct(String productId) async {
    await _firestore.collection('products').doc(productId).delete();
  }
}
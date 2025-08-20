import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
class CartProvider extends ChangeNotifier {
  List<CartItem> _cartItems = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<CartItem> get cartItems => _cartItems;

  Future<void> addToCart(CartItem item, String userId, BuildContext context) async {
    try {
      // Check if the item already exists in Firestore by title, size, and price
      final cartItemDoc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('cart')
          .where('title', isEqualTo: item.title)
          .where('selectedSize', isEqualTo: item.selectedSize)
          .where('selectedPrice', isEqualTo: item.selectedPrice)
          .get();

      if (cartItemDoc.docs.isNotEmpty) {
        // If the item exists, do not update or add it
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.title} is already in your cart!'),
            duration: const Duration(seconds: 1),
          ),
        );
      } else {
        // If the item does not exist, add it to Firestore
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('cart')
            .add({
          'title': item.title,
          'imagePath': item.imagePath,
          'sizesAndPrices': item.sizesAndPrices,
          'quantity': item.quantity,
          'selectedSize': item.selectedSize,
          'selectedPrice': item.selectedPrice,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.title} added to your cart!'),
            duration: const Duration(seconds: 1),
          ),
        );
      }

      // Fetch updated cart items
      await fetchCartItems(userId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding to cart: $e');
    }
  }


  Future<void> fetchCartItems(String userId) async {
    final querySnapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .get();

    _cartItems = querySnapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return CartItem(
        title: data['title'] ?? 'Unknown',
        imagePath: data['imagePath'] ?? '',
        sizesAndPrices: List<Map<String, dynamic>>.from(data['sizesAndPrices'] ?? []),
        quantity: data['quantity'] ?? 1,
        selectedSize: data['selectedSize'] ?? '',
        selectedPrice: data['selectedPrice'] ?? 0.0,
      );
    }).toList();
    notifyListeners();
  }

  Future<void> clearCart(String userId) async {
    final batch = _firestore.batch();
    final cartItemsCollection = _firestore.collection('users').doc(userId).collection('cart');

    final querySnapshot = await cartItemsCollection.get();
    for (final doc in querySnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
    _cartItems.clear();
    notifyListeners();
  }

  Future<void> updateItemSizeAndPrice(CartItem item, String newSize, double newPrice, String userId) async {
    try {
      // Find the document in Firestore by matching the item details
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('cart')
          .where('title', isEqualTo: item.title)
          .where('selectedSize', isEqualTo: item.selectedSize)
          .where('selectedPrice', isEqualTo: item.selectedPrice)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        // Update Firestore with the new size and price
        final docRef = querySnapshot.docs.first.reference;
        await docRef.update({
          'selectedSize': newSize,
          'selectedPrice': newPrice,
        });

        // Update local state
        item.selectedSize = newSize;
        item.selectedPrice = newPrice;

        notifyListeners(); // Notify listeners to update the UI
      }
    } catch (e) {
      debugPrint('Error updating size and price: $e');
    }
  }



  Future<void> updateQuantity(CartItem item, int quantity, String userId) async {
    try {
      // Find the document in Firestore by matching the item details
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('cart')
          .where('title', isEqualTo: item.title)
          .where('selectedSize', isEqualTo: item.selectedSize)
          .where('selectedPrice', isEqualTo: item.selectedPrice)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        // Update the quantity in Firestore
        final docRef = querySnapshot.docs.first.reference;
        await docRef.update({
          'quantity': quantity,
        });

        // Update local state
        item.quantity = quantity;
        notifyListeners(); // Notify listeners to update the UI
      }
    } catch (e) {
      debugPrint('Error updating quantity: $e');
    }
  }


  Future<void> removeFromCart(CartItem item, String userId) async {
    final querySnapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .where('title', isEqualTo: item.title)
        .get();

    if (querySnapshot.docs.isNotEmpty) {
      await querySnapshot.docs.first.reference.delete();
    }
    await fetchCartItems(userId);
    notifyListeners();
  }

  double get totalPrice {
    if (_cartItems.isEmpty) return 0.0;
    return _cartItems.fold(0.0, (sum, item) => sum + (item.selectedPrice * item.quantity));
  }
}

class CartItem {
  final String title;
  final String imagePath;
  final List<Map<String, dynamic>> sizesAndPrices;
  int quantity;
  String selectedSize;
  double selectedPrice;

  CartItem({
    required this.title,
    required this.imagePath,
    required this.sizesAndPrices,
    this.quantity = 1,
    required this.selectedSize,
    required this.selectedPrice,
  });
}

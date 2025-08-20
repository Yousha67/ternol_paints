import 'package:cloud_firestore/cloud_firestore.dart';

class UserActivityService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// **🔥 Fetch Firestore Document ID by Product Title**
  Future<String?> _getProductDocId(String productTitle) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('products')
          .where('title', isEqualTo: productTitle)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first.id; // ✅ Firestore Document ID
      } else {
        print("🚨 Product not found in Firestore: $productTitle");
        return null;
      }
    } catch (e) {
      print("❌ Error fetching product ID: $e");
      return null;
    }
  }
  Future<String> getProductIdByTitle(String title) async {
    try {
      QuerySnapshot query = await FirebaseFirestore.instance
          .collection('products')
          .where('title', isEqualTo: title)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return query.docs.first.id; // ✅ Return document ID
      }
    } catch (e) {
      print("❌ Error getting product ID: $e");
    }
    return "";
  }

  /// **🔥 Track when a user views a product**
  Future<void> trackProductView(String userId, String productTitle) async {
    if (userId == "guest") return; // Skip tracking for guests

    try {
      // 🔍 Find the product in Firestore using the title
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('title', isEqualTo: productTitle)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        String docId = snapshot.docs.first.id; // ✅ Firestore Document ID

        DocumentReference userRef = FirebaseFirestore.instance.collection('user_activity').doc(userId);

        await userRef.set({
          'viewed_products': FieldValue.arrayUnion([docId]), // ✅ Use Firestore doc ID
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        print("✅ Tracked Product View: $docId for User: $userId");
      } else {
        print("🚨 Product not found in Firestore: $productTitle");
      }
    } catch (e) {
      print("❌ Error tracking product view: $e");
    }
  }


  Future<void> trackLikedProduct(String userId, String productTitle, bool isLiked) async {
    if (userId == "guest") return;

    try {
      // 🔍 Fetch the product by its title to get the Firestore document ID
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('title', isEqualTo: productTitle)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        String productId = snapshot.docs.first.id; // ✅ Get Firestore document ID

        DocumentReference userRef = FirebaseFirestore.instance.collection('user_activity').doc(userId);
        DocumentSnapshot userSnapshot = await userRef.get();

        List<String> likedProducts = [];
        if (userSnapshot.exists && userSnapshot.data() != null) {
          Map<String, dynamic> userData = userSnapshot.data() as Map<String, dynamic>;
          likedProducts = List<String>.from(userData['liked_products'] ?? []);
        }

        if (isLiked) {
          // ✅ Add the product if it's NOT already in the liked list
          if (!likedProducts.contains(productId)) {
            await userRef.set({
              "liked_products": FieldValue.arrayUnion([productId])
            }, SetOptions(merge: true));
            print("✅ Product added to liked list: $productId");
          }
        } else {
          // ❌ Remove the product from liked list
          if (likedProducts.contains(productId)) {
            await userRef.set({
              "liked_products": FieldValue.arrayRemove([productId])
            }, SetOptions(merge: true));
            print("🗑️ Product removed from liked list: $productId");
          }
        }
      } else {
        print("🚨 Product not found in Firestore for title: $productTitle");
      }
    } catch (e) {
      print("❌ Error updating liked product: $e");
    }
  }

  /// ✅ **Check if Product is Liked in Firestore**
  Future<bool> isProductLiked(String userId, String productTitle) async {
    try {
      DocumentSnapshot userSnapshot = await FirebaseFirestore.instance.collection('user_activity').doc(userId).get();

      if (userSnapshot.exists) {
        List<String> likedProducts = List<String>.from(userSnapshot.get('liked_products') ?? []);

        // 🔍 Fetch the product's Firestore ID
        QuerySnapshot snapshot = await FirebaseFirestore.instance
            .collection('products')
            .where('title', isEqualTo: productTitle)
            .limit(1)
            .get();

        if (snapshot.docs.isNotEmpty) {
          String productId = snapshot.docs.first.id;
          return likedProducts.contains(productId);
        }
      }
    } catch (e) {
      print("❌ Error checking liked status: $e");
    }
    return false;
  }




  /// **🔥 Track when a user purchases a product**
  Future<void> trackProductPurchase(String userId, String productTitle) async {


    try {
      // 🔍 Find the product in Firestore using the title
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('products')
          .where('title', isEqualTo: productTitle)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        String docId = snapshot.docs.first.id; // ✅ Firestore Document ID

        DocumentReference userRef = FirebaseFirestore.instance.collection('user_activity').doc(userId);

        await userRef.set({
          'purchased_products': FieldValue.arrayUnion([docId]), // ✅ Use Firestore doc ID
          'timestamp': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        print("✅ Tracked Product Purchase: $docId for User: $userId");
      } else {
        print("🚨 Product not found in Firestore: $productTitle");
      }
    } catch (e) {
      print("❌ Error tracking product purchase: $e");
    }
  }


  /// **🔥 Fetch User Activity Data**
  Future<Map<String, dynamic>?> getUserActivity(String userId) async {
    try {
      DocumentSnapshot userSnapshot = await _firestore.collection('user_activity').doc(userId).get();
      return userSnapshot.exists ? userSnapshot.data() as Map<String, dynamic> : null;
    } catch (e) {
      print("❌ Error fetching user activity: $e");
      return null;
    }
  }
}

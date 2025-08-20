import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:ternol_paints/themes/package_theme.dart';
import 'package:url_launcher/url_launcher.dart';
import 'cart_provider.dart';
import 'package:ternol_paints/themes/app_theme.dart';

class CartPage extends StatefulWidget {
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData) {
          return Center(child: Text('Please log in to view your cart.'));
        }

        final userId = snapshot.data!.uid;
        final cartProvider = Provider.of<CartProvider>(context, listen: false);
        cartProvider.fetchCartItems(userId);

        return CartContent(userId: userId);
      },
    );
  }
}

class CartContent extends StatelessWidget {
  final String userId;

  const CartContent({required this.userId});

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    Future<void> _sendWhatsAppMessage() async {
      final adminPhoneNumber = "+923196348134";
      final cartItems = cartProvider.cartItems;
      if (cartItems.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Your cart is empty.")),
        );
        return;
      }
      String message = "Hello Yousha,\n\nHere is my order:\n";
      for (var item in cartItems) {
        message +=
        "- ${item.title} (Size: ${item.selectedSize}, Quantity: ${item.quantity}, Price: PKR ${item.selectedPrice.toStringAsFixed(2)})\n";
      }
      message += "\nTotal Price: PKR ${cartProvider.totalPrice.toStringAsFixed(2)}";
      final encodedMessage = Uri.encodeComponent(message);
      final whatsappUrl = "https://wa.me/$adminPhoneNumber?text=$encodedMessage";

      if (await canLaunch(whatsappUrl)) {
        await launch(whatsappUrl);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not open WhatsApp. Please try again.")),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Your Cart',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: cartProvider.cartItems.isEmpty
          ? const Center(
        child: Text(
          'Your cart is empty',
          style: TextStyle(fontSize: 22, color: Colors.black87),
        ),
      )
          : ListView.builder(
        itemCount: cartProvider.cartItems.length,
        itemBuilder: (context, index) {
          final item = cartProvider.cartItems[index];
          return Card(
            margin: const EdgeInsets.all(12),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: item.imagePath,
                      height: 80,
                      width: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'PKR: ${item.selectedPrice.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                          //  const Text('Size:'),
                           // const SizedBox(width: 8),
                            Flexible( // Prevents overflow
                              child: SizedBox(
                                width: 150, // Set a max width for the dropdown
                                child: DropdownButton<String>(
                                  isExpanded: true, // Ensures the dropdown doesn't overflow
                                  value: item.selectedSize,
                                  dropdownColor: isDarkMode?AppTheme1.grey:Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  items: item.sizesAndPrices.map<DropdownMenuItem<String>>((sizePrice) {
                                    return DropdownMenuItem<String>(
                                      value: sizePrice['size'],
                                      child: Text(sizePrice['size'], overflow: TextOverflow.ellipsis),
                                    );

                                  }).toList(),
                                  onChanged: (newSize) async {
                                    if (newSize != null) {
                                      final newPrice = item.sizesAndPrices.firstWhere(
                                              (sizePrice) => sizePrice['size'] == newSize)['price'];
                                      await cartProvider.updateItemSizeAndPrice(item, newSize, newPrice, userId);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),

                      ],
                    ),
                  ),
                  Column(
                    children: [
                    Container(
                    height: 30, // Reduced height

                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: Colors.grey.shade200,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min, // Shrinks to fit content
                      children: [
                        Container(
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(15), topLeft: Radius.circular(15)),
                            color: Colors.grey.shade400,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.remove_circle, color: Colors.red, size: 18), // Decreased icon size
                            onPressed: () {
                              if (item.quantity > 1) {
                                cartProvider.updateQuantity(item, item.quantity - 1, userId);
                              }
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5.0), // Reduced padding
                          child: Text(
                            '${item.quantity}',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold,color: Colors.black), // Smaller text
                          ),
                        ),
                        Container(
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.only(
                                bottomRight: Radius.circular(15), topRight: Radius.circular(15)),
                            color: Colors.grey.shade400,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.add_circle, color: Colors.green, size: 18), // Decreased icon size
                            onPressed: () {
                              cartProvider.updateQuantity(item, item.quantity + 1, userId);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

              IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red, size: 25),
                        onPressed: () {
                          cartProvider.removeFromCart(item, userId);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(topLeft: Radius.circular(20),topRight:  Radius.circular(20)),
          color: isDarkMode?AppTheme1.grey:AppTheme1.darkBlue,
        ),
        padding: const EdgeInsets.all(16.0),

        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total: PKR ${cartProvider.totalPrice.toStringAsFixed(2)}',
              style:  TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDarkMode?AppTheme1.white:Colors.white),
            ),
            ElevatedButton(
              onPressed: _sendWhatsAppMessage,
              style: ElevatedButton.styleFrom(
                backgroundColor: isDarkMode?AppTheme1.orange:Colors.greenAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text('Confirm', style: TextStyle(fontSize: 16, color: Colors.black)),
            ),
          ],
        ),
      ),
    );
  }
}

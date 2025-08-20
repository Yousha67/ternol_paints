import 'package:flutter/material.dart';
import 'package:ternol_paints/model/order_confirmation.dart';
import 'package:ternol_paints/themes/app_theme.dart';

import '../themes/package_theme.dart';

class CartInfoPage extends StatelessWidget {
  const CartInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration:  BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [isDarkMode?Colors.black38:Color(0xFFe3f2fd),isDarkMode?Colors.black38: Color(0xFF90caf9)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title Section
                Text(
                  'Important Information About Your Cart',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: isDarkMode?AppTheme1.white:AppTheme1.darkBlue,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                // Cart is Saved Section
                buildCartInfoRow(
                  context: context,
                  icon: Icons.cloud_done,
                  color: Colors.green,
                  title: 'Your Cart is Saved!',
                  description:
                  'All items added to your cart are securely stored. You can access your cart anytime, even after closing the app.',
                ),

                const SizedBox(height: 16),

                // Stock Availability Section
                buildCartInfoRow(
                  context: context,
                  icon: Icons.shopping_cart_outlined,
                  color: Colors.orange,
                  title: 'Stock Availability',
                  description:
                  'Items in your cart are not reserved until you confirm your order. Stock and prices may change before confirmation.',
                ),

                const SizedBox(height: 16),

                // Delivery Fees Section
                buildCartInfoRow(
                  context: context,
                  icon: Icons.local_shipping,
                  color: Colors.blue,
                  title: 'Delivery Fees',
                  description:
                  'Delivery fees will be calculated during the confirmation process based on your location and the items ordered.',
                ),

                const SizedBox(height: 16),

                // Order Review Section
                buildCartInfoRow(
                  context: context,
                  icon: Icons.checklist,
                  color: Colors.purple,
                  title: 'Order Review',
                  description:
                  'Before confirming your order, you can review the items, quantities, and estimated costs for accuracy.',
                ),

                const SizedBox(height: 16),

                // Data Security Section
                buildCartInfoRow(
                  context: context,
                  icon: Icons.security,
                  color: Colors.teal,
                  title: 'Data Security',
                  description:
                  'Your cart information is securely stored using Firebase. Your personal data and preferences are protected.',
                ),

                const SizedBox(height: 24),

                // Call to action reminder
                Text(
                  'Make sure to confirm your order promptly to secure your selected items.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: isDarkMode?AppTheme1.white:AppTheme1.darkBlue,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 30),

                // Proceed to Confirmation Button
                ElevatedButton(
                  onPressed: () {
                    // Handle navigation or confirmation process
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme1.darkBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 40),
                  ),
                  child: const Text(
                    'Proceed to Confirmation',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper method to build information rows with icons
  Widget buildCartInfoRow({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String title,
    required String description,
  }) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon Circle
        Container(
          padding: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.2),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(width: 16),

        // Text Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: isDarkMode?AppTheme1.grey:AppTheme1.darkBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(color:isDarkMode?AppTheme1.white: Colors.grey[700], height: 1.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

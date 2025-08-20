import 'package:flutter/material.dart';
import 'package:ternol_paints/themes/package_theme.dart';

class OrderConfirmationPage extends StatelessWidget {
  const OrderConfirmationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return Scaffold(
      body: Container(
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
                  'Order Confirmation Instructions',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: isDarkMode?AppTheme1.white:AppTheme1.darkBlue,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                // Explanation of Confirm Order
                buildSectionHeader('How Confirmation Works'),
                const SizedBox(height: 12),
                Text(
                  'When you confirm your order:',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: isDarkMode?AppTheme1.white:Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                buildBulletPoint(
                  context,
                  'A message will be sent to the Admin WhatsApp along with order details.',
                ),
                buildBulletPoint(
                  context,
                  'Your selected items are reserved and prepared for processing.',
                ),
                buildBulletPoint(
                  context,
                  'You will receive a call or message to finalize delivery or pickup.',
                ),
                buildBulletPoint(
                  context,
                  'Stock availability is guaranteed once the order is confirmed.',
                ),
                const SizedBox(height: 24),

                // Steps for Confirmation
                buildStepCard(
                  icon: Icons.call,
                  title: 'Step 1: Call Us',
                  description:
                  'Contact our support team at\n0314 2401099 to confirm your order details and delivery preferences.',
                  iconColor: Colors.green,
                  context: context,
                  isClickable: true,
                ),
                const SizedBox(height: 20),
                buildStepCard(
                  icon: Icons.location_on,
                  title: 'Step 2: Visit Our Store',
                  description:
                  'Confirm your order in person at our shop:\n\nTernol Paint Store\nTernol Fateh Jhung Road\nOpposite Noor Hospital Islamabad\n\nStore Hours: 9:00 AM - 7:30 PM (Monday to Saturday)',
                  iconColor: Colors.red,
                  context: context,
                  isClickable: false,
                ),
                const SizedBox(height: 20),

                // Confirmation Note
                Text(
                  'Once you have confirmed your order, our team will take care of the rest. If you have any questions, feel free to reach out!',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: isDarkMode?AppTheme1.white :Colors.black87,
                  ),
                ),
                const SizedBox(height: 30),

                // Confirm Button
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme1.darkBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 40),
                  ),
                  child: const Text(
                    'Confirm Order',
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

  // Helper function to build a styled section header
  Widget buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  // Helper function to build bullet points
  Widget buildBulletPoint(BuildContext context, String text) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
         Text(
          '• ',
          style: TextStyle(fontSize: 18, color: isDarkMode?AppTheme1.white:Colors.black87,),
        ),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: isDarkMode?AppTheme1.white:Colors.black87,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  // Helper function to build a styled step card
  Widget buildStepCard({
    required IconData icon,
    required String title,
    required String description,
    required Color iconColor,
    required BuildContext context,
    required bool isClickable,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return GestureDetector(
      onTap: isClickable ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          color: isDarkMode?AppTheme1.grey:Colors.white,
          borderRadius: BorderRadius.circular(12.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8.0,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: iconColor.withOpacity(0.2),
              ),
              child: Icon(icon, color: iconColor, size: 28),
            ),
            const SizedBox(width: 16),

            // Text Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDarkMode?AppTheme1.white:AppTheme1.darkBlue,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Description
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color:Colors.black87,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

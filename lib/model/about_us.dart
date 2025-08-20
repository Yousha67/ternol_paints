import 'package:flutter/material.dart';
import 'package:ternol_paints/themes/app_theme.dart';

import '../themes/package_theme.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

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
                  'Welcome to Ternol Hardware & Paint Store!',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: isDarkMode?AppTheme1.white:AppTheme1.darkBlue,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                // Mission Section
                buildSection(
                  context,
                  title: 'Our Mission',
                  icon: Icons.flag,
                  content:
                  'Our mission is to be your trusted partner in home improvement by offering top-quality products at competitive prices, backed by excellent customer service.',
                ),

                const SizedBox(height: 20),

                // Values Section
                buildSection(
                  context,
                  title: 'Our Values',
                  icon: Icons.star,
                  content:
                  '- Customer Satisfaction: We strive to make every customer experience a positive one.\n'
                      '- Quality: We offer products from top brands that meet the highest standards.\n'
                      '- Trust: We build relationships with customers based on trust and transparency.',
                ),

                const SizedBox(height: 20),

                // History Section
                buildSection(
                  context,
                  title: 'Our History',
                  icon: Icons.history,
                  content:
                  'Founded in 1990, Ternol Hardware & Paint Store has been serving the Springfield community for over 30 years. From a small local shop to a trusted name in hardware and paints, we are proud of our journey and the trust we have earned.',
                ),

                const SizedBox(height: 20),

                // Contact Section
                buildSection(
                  context,
                  title: 'Contact Us',
                  icon: Icons.contact_mail,
                  content:
                  'You can visit us at:\n\n'
                      'Shop: Ternol Hardware & Paint Store\n'
                      'Address: Ternol Fateh Jhung Road\n'
                      'Opposite Noor Hospital Islamabad\n\n'
                      'Call us: 0314 2401099\n'
                      'Email: imrankhanb892@gmail.com\n\n'
                      'We are open from 9:00 AM to 7:30 PM, Monday to Saturday.',
                ),

                const SizedBox(height: 30),

                // Visit Button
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
                    'Visit Us',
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

  // Helper to build each section with an icon
  Widget buildSection(BuildContext context, {required String title, required IconData icon, required String content}) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Icon
            Container(
              padding:  EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDarkMode?AppTheme1.orange.withOpacity(0.2):AppTheme1.darkBlue.withOpacity(0.2),
              ),
              child: Icon(icon, size: 28, color: isDarkMode?AppTheme1.orange:AppTheme1.darkBlue),
            ),
            const SizedBox(width: 16),

            // Title
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: isDarkMode?AppTheme1.grey:AppTheme1.darkBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Content
        Text(
          content,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isDarkMode?AppTheme1.white:Colors.black87,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:ternol_paints/components/Hardware.dart';
import 'package:ternol_paints/components/brands.dart';
import 'package:ternol_paints/components/my_silver_appbar.dart';
import 'package:ternol_paints/components/my_tab_bar.dart';
import 'package:ternol_paints/components/products.dart';
import 'package:ternol_paints/screens/categories/banner.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);


    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor, // Light color for better UI
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          MySilverAppbar(
            title: MyTabBar(tabController: _tabController),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: Column(
                children: [

                  AutoScrollingBanner(),
                  Brands(),
                  Hardware(),
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            Products(selectedFilter: "All"),
            Products(selectedFilter: "Paint"),
            Products(selectedFilter: "Hardware"),
          ],
        ),
      ),
    );
  }
}

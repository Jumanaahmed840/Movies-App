import 'package:flutter/material.dart';
import 'package:movie_app/l10n/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = "/home";

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  // استبدلهم بملفات الـ Tabs الحقيقية لما تتعمل
  final List<Widget> tabs = const [
    Center(child: Text("Home Tab")),
    Center(child: Text("Search Tab")),
    Center(child: Text("Browse Tab")),
    Center(child: Text("Profile Tab")),
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      extendBody: true, 
      body: tabs[selectedIndex],
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BottomNavigationBar(
              currentIndex: selectedIndex,
              onTap: (index) {
                setState(() {
                  selectedIndex = index;
                });
              },
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.home_filled, size: 26),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.search, size: 26),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.explore, size: 26),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.account_circle, size: 26),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
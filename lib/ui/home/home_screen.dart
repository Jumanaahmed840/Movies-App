import 'package:flutter/material.dart';
import 'package:movie_app/core/di/di.dart';
import 'package:movie_app/domain/entities/movie_entity.dart';
import 'package:movie_app/domain/usecases/add_to_history_usecase.dart';
import 'package:movie_app/l10n/app_localizations.dart';
import 'package:movie_app/ui/home/tabs/browse_tab/browse_tab.dart';
import 'package:movie_app/ui/home/tabs/home_tab/home_tab.dart';
import 'package:movie_app/ui/home/tabs/search_tab/search_tab.dart';
import 'package:movie_app/ui/movie_details/movie_details_tab.dart';
import 'package:movie_app/ui/profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = "/home";

  final int initialTabIndex;
  const HomeScreen({super.key, this.initialTabIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _selectedIndex;
  String? _selectedBrowseGenre;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTabIndex;
  }

  void _openBrowseWithGenre(String genre) {
    setState(() {
      _selectedBrowseGenre = genre;
      _selectedIndex = 2;
    });
  }

  void _openMovieDetails(MovieEntity movie) {
    if (getIt.isRegistered<AddToHistoryUseCase>()) {
      getIt<AddToHistoryUseCase>()(movie);
    }
    Navigator.of(context).pushNamed(
      MovieDetailsTab.routeName,
      arguments: movie.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeTab(
            onSeeMoreGenreTap: _openBrowseWithGenre,
            onMovieTap: _openMovieDetails,
          ),
          SearchTab(
            onMovieTap: _openMovieDetails,
          ),
          BrowseTab(
            initialGenre: _selectedBrowseGenre,
            onMovieTap: _openMovieDetails,
          ),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: _buildBottomNavBar(l10n),
    );
  }

  Widget _buildBottomNavBar(AppLocalizations l10n) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              if (_selectedIndex == index) return;
              setState(() {
                _selectedIndex = index;
              });
            },
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home_filled, size: 26),
                label: l10n.home,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.search, size: 26),
                label: l10n.search,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.explore, size: 26),
                label: l10n.browse,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.account_circle, size: 26),
                label: l10n.profile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
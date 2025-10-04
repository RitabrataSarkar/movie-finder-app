import 'package:flutter/material.dart';
import 'api/api_service.dart';
import 'models/movie.dart';
import 'screens/genre_screen.dart';
import 'screens/watchlist_screen.dart';
import 'widgets/movie_grid_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Movie Finder',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.amber,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();
  Future<List<Movie>>? _searchFuture;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      if (_searchController.text.isEmpty) {
        setState(() {
          _isSearching = false;
          _searchFuture = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _searchMovies(String query) {
    if (query.isNotEmpty) {
      setState(() {
        _isSearching = true;
        // We pass a function that fetches a single page for the search result view
        _searchFuture = _apiService.searchMovies(query, page: 1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          // The title is now the search bar
          title: TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            cursorColor: Colors.white,
            decoration: InputDecoration(
              hintText: 'Search movies...',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
              border: InputBorder.none,
            ),
            onSubmitted: _searchMovies,
          ),
          actions: [
            // Clear search button appears when typing
            if (_isSearching)
              IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                },
              ),
            IconButton(
              icon: const Icon(Icons.bookmark_outline),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const WatchlistScreen()),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.explore_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const GenreScreen()),
              ),
            ),
          ],
          bottom: _isSearching
              ? null // Hide tabs when searching
              : const TabBar(
                  tabs: [
                    Tab(text: 'Popular'),
                    Tab(text: 'Top Rated'),
                    Tab(text: 'Upcoming'),
                  ],
                ),
        ),
        body: _isSearching
            ? FutureBuilder<List<Movie>>(
                future: _searchFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                    // We reuse MovieList, but it won't be infinite scroll for search
                    return MovieList(
                      key: ValueKey(_searchController.text), // Important for state reset
                      fetcher: (page) => _apiService.searchMovies(_searchController.text, page: page),
                    );
                  } else {
                    return const Center(child: Text('No movies found.'));
                  }
                },
              )
            : TabBarView(
                children: [
                  MovieList(
                    key: const PageStorageKey('popular'),
                    fetcher: (page) => _apiService.fetchPopularMovies(page: page),
                  ),
                  MovieList(
                    key: const PageStorageKey('topRated'),
                    fetcher: (page) => _apiService.fetchTopRatedMovies(page: page),
                  ),
                  MovieList(
                    key: const PageStorageKey('upcoming'),
                    fetcher: (page) => _apiService.fetchUpcomingMovies(page: page),
                  ),
                ],
              ),
      ),
    );
  }
}


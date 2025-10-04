import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../models/genre.dart';
import '../widgets/movie_grid_view.dart';

class GenreScreen extends StatelessWidget {
  const GenreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ApiService apiService = ApiService();
    // A list of vibrant colors for the genre tiles
    final List<Color> tileColors = [
      Colors.blue.shade700,
      Colors.red.shade700,
      Colors.green.shade700,
      Colors.purple.shade700,
      Colors.orange.shade700,
      Colors.teal.shade700,
      Colors.pink.shade700,
      Colors.indigo.shade700,
      Colors.amber.shade800,
      Colors.brown.shade700,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse by Genre'),
      ),
      body: FutureBuilder<List<Genre>>(
        future: apiService.fetchGenres(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final genres = snapshot.data!;
            return GridView.builder(
              padding: const EdgeInsets.all(12.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12.0,
                mainAxisSpacing: 12.0,
                childAspectRatio: 1.5,
              ),
              itemCount: genres.length,
              itemBuilder: (context, index) {
                final genre = genres[index];
                final color = tileColors[index % tileColors.length];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => GenreMoviesScreen(genre: genre),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.0),
                    ),
                    color: color,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          genre.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                blurRadius: 2.0,
                                color: Colors.black54,
                                offset: Offset(1.0, 1.0),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          } else {
            return const Center(child: Text('No genres found.'));
          }
        },
      ),
    );
  }
}

class GenreMoviesScreen extends StatelessWidget {
  final Genre genre;
  const GenreMoviesScreen({super.key, required this.genre});

  @override
  Widget build(BuildContext context) {
    final ApiService apiService = ApiService();
    return Scaffold(
      appBar: AppBar(
        title: Text(genre.name),
      ),
      body: MovieList(
        // We use a key to ensure the widget rebuilds with the new fetcher
        key: ValueKey(genre.id),
        fetcher: (page) => apiService.fetchMoviesByGenre(genre.id, page: page),
      ),
    );
  }
}


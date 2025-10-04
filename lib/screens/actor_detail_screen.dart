// lib/screens/actor_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:movie_finder/models/movie.dart';
import 'movie_detail_screen.dart';
import '../api/api_service.dart';
import '../models/actor_details.dart';

class ActorDetailScreen extends StatefulWidget {
  final int personId;
  const ActorDetailScreen({super.key, required this.personId});

  @override
  State<ActorDetailScreen> createState() => _ActorDetailScreenState();
}

class _ActorDetailScreenState extends State<ActorDetailScreen> {
  final ApiService _apiService = ApiService();
  late Future<ActorDetails> _actorDetailsFuture;
  late Future<List<Movie>> _movieCreditsFuture;

  @override
  void initState() {
    super.initState();
    _actorDetailsFuture = _apiService.fetchActorDetails(widget.personId);
    _movieCreditsFuture = _apiService.fetchActorMovieCredits(widget.personId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<ActorDetails>(
        future: _actorDetailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final actor = snapshot.data!;
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 450.0,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(actor.name,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    background: actor.profilePath.isNotEmpty
                        ? Image.network(
                            'https://image.tmdb.org/t/p/w500${actor.profilePath}',
                            fit: BoxFit.cover,
                          )
                        : Container(
                            color: Colors.grey[800],
                            child: const Icon(Icons.person, size: 100)),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Biography',
                            style: TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(
                            actor.biography.isNotEmpty
                                ? actor.biography
                                : 'No biography available.',
                            style:
                                const TextStyle(fontSize: 16, height: 1.5)),
                        const SizedBox(height: 20),
                        const Text('Filmography',
                            style: TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(8.0),
                  sliver: FutureBuilder<List<Movie>>(
                    future: _movieCreditsFuture,
                    builder: (context, movieSnapshot) {
                      if (movieSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const SliverToBoxAdapter(
                            child: Center(child: CircularProgressIndicator()));
                      } else if (movieSnapshot.hasData) {
                        return SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.65,
                            crossAxisSpacing: 8.0,
                            mainAxisSpacing: 8.0,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final movie = movieSnapshot.data![index];
                              // Re-using the card logic from MovieGridView
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          MovieDetailScreen(movie: movie),
                                    ),
                                  );
                                },
                                child: Hero(
                                  tag: 'poster_${movie.id}',
                                  child: Card(
                                    // ... card UI from MovieGridView
                                  ),
                                ),
                              );
                            },
                            childCount: movieSnapshot.data!.length,
                          ),
                        );
                      } else {
                        return const SliverToBoxAdapter(
                            child: Center(child: Text('No movies found.')));
                      }
                    },
                  ),
                ),
              ],
            );
          } else {
            return const Center(child: Text('Actor not found.'));
          }
        },
      ),
    );
  }
}

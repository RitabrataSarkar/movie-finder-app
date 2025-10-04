import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../api/api_service.dart';
import '../models/cast_member.dart';
import '../models/movie.dart';
import '../models/movie_trailer.dart';
import '../services/watchlist_service.dart';
import '../widgets/shimmer_grid.dart';
import 'actor_detail_screen.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  final ApiService _apiService = ApiService();
  final WatchlistService _watchlistService = WatchlistService();
  bool _isInWatchlist = false;

  @override
  void initState() {
    super.initState();
    _checkIfInWatchlist();
  }

  Future<void> _checkIfInWatchlist() async {
    final isInWatchlist =
        await _watchlistService.isMovieInWatchlist(widget.movie.id);
    if (mounted) {
      setState(() {
        _isInWatchlist = isInWatchlist;
      });
    }
  }

  Future<void> _toggleWatchlist() async {
    if (_isInWatchlist) {
      await _watchlistService.removeFromWatchlist(widget.movie.id);
    } else {
      await _watchlistService.addToWatchlist(widget.movie);
    }
    _checkIfInWatchlist();
  }

  void _launchUrl(String key) async {
    final url = Uri.parse('https://www.youtube.com/watch?v=$key');
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.movie.title),
        actions: [
          IconButton(
            icon: Icon(
              _isInWatchlist ? Icons.bookmark : Icons.bookmark_border,
              color: _isInWatchlist ? Colors.amber : null,
            ),
            onPressed: _toggleWatchlist,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Hero(
                  tag: 'poster_${widget.movie.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.0),
                    child: Image.network(
                      'https://image.tmdb.org/t/p/w500${widget.movie.posterPath}',
                      height: 400,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.movie, size: 400),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                widget.movie.title,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildStatsRow(),
              const SizedBox(height: 20),
              _buildSectionTitle('Overview'),
              const SizedBox(height: 8),
              Text(
                widget.movie.overview,
                style: const TextStyle(fontSize: 16, height: 1.5),
              ),
              const SizedBox(height: 20),
              _buildSectionTitle('Trailers'),
              _buildTrailersSection(),
              const SizedBox(height: 20),
              _buildSectionTitle('Cast'),
              _buildCastSection(),
              const SizedBox(height: 20),
               _buildSectionTitle('Similar Movies'),
              _buildSimilarMoviesSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        const Icon(Icons.star, color: Colors.amber, size: 24),
        const SizedBox(width: 8),
        Text(
          '${widget.movie.voteAverage.toStringAsFixed(1)} / 10',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
        const Spacer(),
        const Icon(Icons.calendar_today, size: 20),
        const SizedBox(width: 8),
        Text(
          widget.movie.releaseDate,
          style: const TextStyle(fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildTrailersSection() {
    return FutureBuilder<List<MovieTrailer>>(
      future: _apiService.fetchMovieTrailers(widget.movie.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('No trailers found.');
        } else {
          final trailers = snapshot.data!;
          return SizedBox(
            height: 150,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: trailers.length,
              itemBuilder: (context, index) {
                final trailer = trailers[index];
                return GestureDetector(
                  onTap: () => _launchUrl(trailer.key),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Image.network(
                          'https://img.youtube.com/vi/${trailer.key}/0.jpg',
                          fit: BoxFit.cover,
                          width: 200,
                        ),
                        const Icon(Icons.play_circle_fill,
                            color: Colors.white, size: 50),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }
      },
    );
  }

  Widget _buildCastSection() {
    return FutureBuilder<List<CastMember>>(
      future: _apiService.fetchMovieCast(widget.movie.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('Cast information not available.');
        } else {
          final cast = snapshot.data!;
          return SizedBox(
            height: 160,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: cast.length,
              itemBuilder: (context, index) {
                final member = cast[index];
                return GestureDetector(
                   onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ActorDetailScreen(personId: member.id),
                    ),
                  ),
                  child: SizedBox(
                    width: 100,
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundImage: member.profilePath.isNotEmpty
                              ? NetworkImage(
                                  'https://image.tmdb.org/t/p/w200${member.profilePath}')
                              : null,
                          child: member.profilePath.isEmpty
                              ? const Icon(Icons.person, size: 40)
                              : null,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          member.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }
      },
    );
  }
   Widget _buildSimilarMoviesSection() {
    return FutureBuilder<List<Movie>>(
      future: _apiService.fetchSimilarMovies(widget.movie.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 250, child: ShimmerGrid());
        } else if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('No similar movies found.');
        } else {
          final movies = snapshot.data!;
          return SizedBox(
            height: 280,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: movies.length,
              itemBuilder: (context, index) {
                final movie = movies[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MovieDetailScreen(movie: movie),
                      ),
                    );
                  },
                  child: SizedBox(
                    width: 150,
                    child: Card(
                       clipBehavior: Clip.antiAlias,
                       child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Expanded(
                            child: movie.posterPath.isNotEmpty
                                ? Image.network(
                                    'https://image.tmdb.org/t/p/w500${movie.posterPath}',
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                  )
                                : const Center(child: Icon(Icons.movie)),
                           ),
                           Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(movie.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                           )
                         ],
                       ),
                    ),
                  ),
                );
              },
            ),
          );
        }
      },
    );
  }
}


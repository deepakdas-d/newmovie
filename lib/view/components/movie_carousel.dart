import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../model/movie.dart';
import '../../view_model/search_view_model.dart';
import '../components/unified_search_bar.dart';
import '../details/movie_details_screen.dart';
import 'pop_up_movie_slider.dart';

class MovieCarousel extends StatelessWidget {
  final List<Movie> movies;
  final List<Movie> popupMovies; // New parameter

  const MovieCarousel({
    super.key,
    required this.movies,
    required this.popupMovies,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    // Calculate height based on screen or fixed value
    // Increased height to accommodate the PopUpSlider at the bottom
    return SizedBox(
      height: 600,
      child: Stack(
        children: [
          // Main Background Carousel
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 500, // Original height
            child: CarouselSlider(
              options: CarouselOptions(
                height: 500.0,
                autoPlay: true,
                viewportFraction: 1.0,
                enableInfiniteScroll: true,
                autoPlayInterval: const Duration(seconds: 5),
                autoPlayAnimationDuration: const Duration(seconds: 1),
              ),
              items: movies.map((movie) {
                return Builder(
                  builder: (BuildContext context) {
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: movie.poster.replaceAll("SX300", "SX1000"),
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              Container(color: Colors.grey[900]),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.0),
                                Theme.of(context).scaffoldBackgroundColor
                                    .withValues(alpha: 0.8),
                                Theme.of(context).scaffoldBackgroundColor,
                              ],
                              stops: const [0.0, 0.5, 0.8, 1.0],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              }).toList(),
            ),
          ),

          // Pop-Up Slider Overlay (Fast & Furious)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            // This height should match the PopUpMovieSlider height roughly or let it size itself
            child: SizedBox(
              height: 280,
              child: PopUpMovieSlider(movies: popupMovies),
            ),
          ),

          // Search Bar Overlay
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Column(
              children: [
                UnifiedSearchBar(
                  controller: TextEditingController(),
                  // Note: In a real app we might want a persistent controller in State,
                  // but stateless widget + Provider works if we rely on ViewModel for data.
                  // However, clear button needs to clear text field.
                  // Better to use a StatefulWidget wrapper or just a builder.
                  // For now, I'll wrap this section in a Builder or Consumer to handle text clearing if needed,
                  // but simplest is just:
                  onChanged: (value) {
                    Provider.of<SearchViewModel>(
                      context,
                      listen: false,
                    ).onSearchQueryChanged(value);
                  },
                  onClear: () {
                    Provider.of<SearchViewModel>(
                      context,
                      listen: false,
                    ).clearSearch();
                  },
                ),
                const SizedBox(height: 5),
                Consumer<SearchViewModel>(
                  builder: (context, viewModel, child) {
                    if (viewModel.movies.isEmpty && !viewModel.isLoading) {
                      return const SizedBox.shrink();
                    }

                    return Container(
                      constraints: const BoxConstraints(maxHeight: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F1F1F).withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: viewModel.isLoading
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20.0),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              padding: const EdgeInsets.all(10),
                              itemCount: viewModel.movies.length,
                              separatorBuilder: (context, index) =>
                                  const Divider(color: Colors.white10),
                              itemBuilder: (context, index) {
                                final movie = viewModel.movies[index];
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: CachedNetworkImage(
                                      imageUrl: movie.poster,
                                      width: 50,
                                      height: 75,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Container(
                                        color: Colors.grey[800],
                                        width: 50,
                                        height: 75,
                                      ),
                                      errorWidget: (context, url, error) =>
                                          Container(
                                            color: Colors.grey[800],
                                            width: 50,
                                            height: 75,
                                            child: const Icon(
                                              Icons.error,
                                              size: 20,
                                            ),
                                          ),
                                    ),
                                  ),
                                  title: Text(
                                    movie.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    movie.year,
                                    style: TextStyle(color: Colors.grey[400]),
                                  ),
                                  onTap: () {
                                    // Navigate to Details
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            MovieDetailsScreen(
                                              imdbID: movie.imdbID,
                                            ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

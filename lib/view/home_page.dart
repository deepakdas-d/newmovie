import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../view_model/home_view_model.dart';
import 'components/movie_carousel.dart';
import 'components/movie_section.dart';
import 'components/shimmer_loader.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<HomeViewModel>(context, listen: false).fetchAllMovies();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF02021B),
              const Color(0xFF2A020A),
              const Color(0xFF590001),
            ],
          ),
        ),
        child: Consumer<HomeViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.isLoading) {
              return const ShimmerLoader();
            }

            if (viewModel.errorMessage != null) {
              return Center(child: Text('Error: ${viewModel.errorMessage}'));
            }

            return CustomScrollView(
              slivers: [
                // Carousel Section (Avengers) + PopUp (Fast & Furious)
                SliverToBoxAdapter(
                  child: MovieCarousel(
                    movies: viewModel.carouselMovies,
                    popupMovies: viewModel.fastAndFuriousMovies,
                  ),
                ),

                // Trending Section (Justice League)
                SliverToBoxAdapter(
                  child: MovieSection(
                    title: 'Trending Movie Near You',
                    movies: viewModel.trandingMovies,
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // Upcoming Section (Series)
                SliverToBoxAdapter(
                  child: MovieSection(
                    title: 'Upcoming',
                    movies: viewModel.seriesMovies,
                  ),
                ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 100),
                ), // Bottom padding
              ],
            );
          },
        ),
      ),
    );
  }
}

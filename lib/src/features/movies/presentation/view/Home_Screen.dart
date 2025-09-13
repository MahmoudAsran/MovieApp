import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:movieapp/src/features/movies/presentation/view/BrowseScreen.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_color.dart';
import '../../data/Models/MovieListModel.dart';
import '../viewmodels/HomeViewModel.dart';
import 'Moviedetails.dart';

class HomeScreen extends StatelessWidget {
  static const String routename = "home";

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeViewModel()..getMovies(),
      child: Consumer<HomeViewModel>(
        builder: (context, vm, child) {
          if (vm.isLoading) {
            return const Scaffold(
              backgroundColor: AppColors.black,
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (vm.errorMessage != null) {
            return Scaffold(
              backgroundColor: AppColors.black,
              body: Center(
                child: Text(
                  vm.errorMessage!,
                  style: const TextStyle(color: AppColors.white),
                ),
              ),
            );
          }

          final movies = vm.movies;

          return Scaffold(
            backgroundColor: AppColors.black,
            body: SafeArea(
              child: Container(
                color: AppColors.black,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        "assets/images/Available Now.png",
                        width: double.infinity,
                        height: 100,
                      ),

                      CarouselSlider(
                        options: CarouselOptions(
                          height: 300,
                          viewportFraction: 0.45,
                          enlargeCenterPage: true,
                          enlargeFactor: 0.35,
                          autoPlay: true,
                        ),
                        items: movies.take(5).map((movie) {
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      Moviedetails(movieId: movie.id!),
                                ),
                              );
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: AspectRatio(
                                aspectRatio: 2 / 3, // شكل البوستر زي السينما
                                child: Image.network(
                                  movie.largeCoverImage ?? "",
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      Image.asset(
                        "assets/images/Watch Now.png",
                        width: double.infinity,
                      ),

                      buildCategorySection("Action", movies, context),
                      buildCategorySection("Drama", movies, context),
                      buildCategorySection("Horror", movies, context),
                      buildCategorySection("Comedy", movies, context),
                      buildCategorySection("Sci-Fi", movies, context),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildCategorySection(
      String title, List<Movies> movies, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildCategoryRow(title, context),
        buildMovieList(
          movies.where((m) => m.genres?.contains(title) ?? false).toList(),
          context,
        ),
      ],
    );
  }

  Widget buildCategoryRow(String title, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Browse(initialCategory: title),
                ),
              );
            },
            child: const Text(
              "See More →",
              style: TextStyle(
                color: AppColors.yellow,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMovieList(List<Movies> movies, BuildContext context) {
    return SizedBox(
      height: 220,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: movies.map((movie) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Moviedetails(movieId: movie.id!),
                ),
              );
            },
            child: Container(
              width: 140,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: DecorationImage(
                  image: NetworkImage(movie.mediumCoverImage ?? ""),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
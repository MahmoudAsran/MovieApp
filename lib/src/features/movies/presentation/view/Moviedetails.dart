import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/theme/app_color.dart';
import '../viewmodels/MovieDetailsViewModel.dart';

class Moviedetails extends StatelessWidget {
  static const String routename = "Moviedetails";
  final int movieId;

  const Moviedetails({super.key, required this.movieId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MovieDetailsViewModel()..getMovieDetails(movieId),
      child: Consumer<MovieDetailsViewModel>(
        builder: (context, vm, _) {
          if (vm.isLoading) {
            return const Scaffold(
              backgroundColor: AppColors.black,
              body: Center(
                child: CircularProgressIndicator(color: AppColors.yellow),
              ),
            );
          }

          if (vm.errorMessage != null) {
            return Scaffold(
              backgroundColor: AppColors.black,
              body: Center(
                child: Text(
                  vm.errorMessage!,
                  style: const TextStyle(color: AppColors.yellow),
                ),
              ),
            );
          }

          final movie = vm.movie;
          if (movie == null) {
            return const Scaffold(
              backgroundColor: AppColors.black,
              body: Center(
                child: Text(
                  "No movie details available",
                  style: TextStyle(color: AppColors.white),
                ),
              ),
            );
          }

          return Scaffold(
            backgroundColor: AppColors.black,
            body: CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: AppColors.black,
                  expandedHeight: 400,
                  pinned: true,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: AppColors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.bookmark_add,
                          color: AppColors.yellow, size: 28),
                      onPressed: () async {
                        final uid = FirebaseAuth.instance.currentUser!.uid;
                        await FirebaseFirestore.instance
                            .collection("users")
                            .doc(uid)
                            .collection("watchlist")
                            .doc(movie.id.toString())
                            .set({
                          "id": movie.id,
                          "title": movie.title,
                          "cover": movie.mediumCoverImage,
                          "year": movie.year,
                          "rating": movie.rating,
                          "runtime": movie.runtime,
                          "dateAdded": DateTime.now(),
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Movie saved to Watchlist!"),
                            backgroundColor: AppColors.yellow,
                          ),
                        );
                      },
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(
                      movie.title ?? "",
                      style: const TextStyle(color: AppColors.white),
                    ),
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          movie.largeCoverImage != null &&
                              movie.largeCoverImage!.isNotEmpty
                              ? movie.largeCoverImage!
                              : "https://via.placeholder.com/300x400.png?text=No+Image",
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Image.asset("assets/images/placeholder.png",
                                  fit: BoxFit.cover),
                        ),
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, AppColors.black],
                              stops: [0.25, 1.0],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ===== Watch Button =====
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.yellow,
                            minimumSize: const Size(double.infinity, 58),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            final uid = FirebaseAuth.instance.currentUser!.uid;
                            await FirebaseFirestore.instance
                                .collection("users")
                                .doc(uid)
                                .collection("history")
                                .doc(movie.id.toString())
                                .set({
                              "id": movie.id,
                              "title": movie.title,
                              "cover": movie.mediumCoverImage,
                              "year": movie.year,
                              "rating": movie.rating,
                              "runtime": movie.runtime,
                              "watchedAt": DateTime.now(),
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Movie added to History!"),
                                backgroundColor: AppColors.yellow,
                              ),
                            );
                          },
                          child: const Text(
                            "Watch",
                            style: TextStyle(
                              color: AppColors.black,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ===== Stats =====
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatItem(Icons.favorite,
                              "${movie.likeCount ?? 0}"),
                          _buildStatItem(
                              Icons.schedule, "${movie.runtime ?? ''} min"),
                          _buildStatItem(Icons.star, "${movie.rating ?? ''}"),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // ===== Screen Shots =====
                      _buildSectionTitle("Screen Shots"),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            if (movie.mediumScreenshotImage1 != null &&
                                movie.mediumScreenshotImage1!.isNotEmpty)
                              _buildScreenshot(movie.mediumScreenshotImage1!),
                            if (movie.mediumScreenshotImage2 != null &&
                                movie.mediumScreenshotImage2!.isNotEmpty)
                              _buildScreenshot(movie.mediumScreenshotImage2!),
                            if (movie.mediumScreenshotImage3 != null &&
                                movie.mediumScreenshotImage3!.isNotEmpty)
                              _buildScreenshot(movie.mediumScreenshotImage3!),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ===== Similar =====
                      _buildSectionTitle("Similar"),
                      vm.suggestions.isEmpty
                          ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          "No similar movies found",
                          style: TextStyle(
                              color: AppColors.black, fontSize: 16),
                        ),
                      )
                          : GridView.builder(
                        padding:
                        const EdgeInsets.symmetric(horizontal: 16),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.65,
                        ),
                        itemCount: vm.suggestions.length,
                        itemBuilder: (_, index) {
                          final suggestion = vm.suggestions[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => Moviedetails(
                                      movieId: suggestion.id!),
                                ),
                              );
                            },
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius:
                                    BorderRadius.circular(8),
                                    child: Image.network(
                                      suggestion.mediumCoverImage !=
                                          null &&
                                          suggestion.mediumCoverImage!
                                              .isNotEmpty
                                          ? suggestion.mediumCoverImage!
                                          : "https://via.placeholder.com/200x300.png?text=No+Image",
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) =>
                                          Image.asset(
                                            "assets/images/placeholder.png",
                                            fit: BoxFit.cover,
                                          ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  suggestion.title ?? "",
                                  style: const TextStyle(
                                    color: AppColors.black,
                                    fontSize: 14,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // ===== Summary =====
                      _buildSectionTitle("Summary"),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          (movie.descriptionFull?.isNotEmpty == true)
                              ? movie.descriptionFull!
                              : (movie.descriptionIntro?.isNotEmpty == true)
                              ? movie.descriptionIntro!
                              : "No summary available",
                          style: const TextStyle(
                            color: AppColors.yellow,
                            fontSize: 16,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ===== Cast =====
                      _buildSectionTitle("Cast"),
                      Column(
                        children: movie.cast?.map((actor) {
                          return _buildCastTile(
                            imageUrl: actor.urlSmallImage ?? "",
                            name: actor.name ?? "Unknown",
                            character: actor.characterName ?? "",
                          );
                        }).toList() ??
                            [],
                      ),

                      const SizedBox(height: 20),

                      // ===== Genres =====
                      _buildSectionTitle("Genres"),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: movie.genres
                            ?.map((genre) => Chip(
                          backgroundColor: AppColors.yellow,
                          label: Text(
                            genre,
                            style: const TextStyle(
                                color: AppColors.white),
                          ),
                        ))
                            .toList() ??
                            [],
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.yellow, size: 22),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(color: AppColors.white)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w700,
          fontSize: 18,
        ),
      ),
    );
  }

  Widget _buildScreenshot(String url) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          url.isNotEmpty
              ? url
              : "https://via.placeholder.com/300x200.png?text=No+Image",
          fit: BoxFit.cover,
          width: double.infinity,
          height: 200,
          errorBuilder: (context, error, stackTrace) =>
              Image.asset("assets/images/placeholder.png", fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _buildCastTile({
    required String imageUrl,
    required String name,
    required String character,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: imageUrl.isNotEmpty
            ? NetworkImage(imageUrl)
            : const AssetImage("assets/images/avatar.png") as ImageProvider,
        backgroundColor: AppColors.yellow,
      ),
      title: Text(
        name,
        style: const TextStyle(color: AppColors.white),
      ),
      subtitle: Text(
        character,
        style: const TextStyle(color: AppColors.black),
      ),
    );
  }
}
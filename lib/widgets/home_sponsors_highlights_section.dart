
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/home_controller.dart';
import '../../model/sponsor_model.dart';
import '../../utils/dio_connector.dart';
import '../../utils/app_color.dart';
import 'home_common_widgets.dart';

class SponsorsSection extends StatelessWidget {
  final HomeController controller;

  const SponsorsSection({
    super.key,
    required this.controller,
  });

  String getLogo(Doc sponsor) {
    String logo = sponsor.logo?.url ?? '';

    if (logo.isNotEmpty && !logo.startsWith('http')) {
      logo = DioConnector.dio.options.baseUrl.replaceAll('/api/', '/') +
          logo;
    }

    return logo;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeSectionTitle(
            title: 'Our Partners',
            action: 'See all',
          ),
          const SizedBox(height: 17),
          Obx(() {
            if (controller.sponsors.isEmpty) {
              return const HomeEmptyCard(
                message: 'Our partners will appear here.',
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.sponsors.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 16,
                childAspectRatio: 1.12,
              ),
              itemBuilder: (context, index) {
                final sponsor = controller.sponsors[index];
                final logo = getLogo(sponsor);

                return Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: logo.isNotEmpty
                            ? Image.network(
                                logo,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) {
                                  return const Icon(
                                    Icons.business,
                                    color: Colors.black54,
                                    size: 30,
                                  );
                                },
                              )
                            : const Icon(
                                Icons.business,
                                color: Colors.black54,
                                size: 30,
                              ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      sponsor.name ?? 'Partner',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColor.grey,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                );
              },
            );
          }),
          const SizedBox(height: 17),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () {
                Get.snackbar(
                  'Become a Sponsor',
                  'Sponsor registration is coming soon.',
                  snackPosition: SnackPosition.BOTTOM,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                'Become a Sponsor 2026',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HighlightsSection extends StatelessWidget {
  final HomeController controller;

  const HighlightsSection({
    super.key,
    required this.controller,
  });

  String valueOf(dynamic item, List<String> keys) {
    if (item is Map) {
      for (final key in keys) {
        if (item[key] != null) {
          return item[key].toString();
        }
      }
    }

    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeSectionTitle(
            title: 'Match Highlights',
            action: 'View all',
          ),
          const SizedBox(height: 6),
          const Text(
            'Catch the action you missed — every goal, every cheer.',
            style: TextStyle(
              color: AppColor.grey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            if (controller.headlines.isEmpty) {
              return const HomeEmptyCard(
                message: 'No match highlights available yet.',
              );
            }

            final headline = controller.headlines.first;

            final title = valueOf(
              headline,
              ['title', 'name', 'headline'],
            );

            final imageUrl = valueOf(
              headline,
              [
                'image',
                'image_url',
                'thumbnail',
                'thumbnail_url',
              ],
            );

            return Container(
              decoration: BoxDecoration(
                color: const Color(0xFF17141B),
                borderRadius: BorderRadius.circular(20),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 205,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (imageUrl.isNotEmpty)
                          Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) {
                              return _highlightBackground();
                            },
                          )
                        else
                          _highlightBackground(),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColor.primary.withOpacity(0.35),
                                Colors.deepPurple.withOpacity(0.5),
                              ],
                            ),
                          ),
                        ),
                        const Center(
                          child: CircleAvatar(
                            radius: 35,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.play_arrow_rounded,
                              size: 43,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(17),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title.isNotEmpty ? title : 'Match Highlights',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF24212B),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.play_circle_outline,
                                color: AppColor.primary,
                              ),
                              SizedBox(width: 9),
                              Text(
                                'Watch Highlight',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _highlightBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFD41480),
            Color(0xFF321B69),
          ],
        ),
      ),
    );
  }
}

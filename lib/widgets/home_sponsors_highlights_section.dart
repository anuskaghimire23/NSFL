
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nsfl/routes/app_routes.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controller/home_controller.dart';

import '../../utils/dio_connector.dart';
import '../../utils/app_color.dart';
import 'home_common_widgets.dart';

class SponsorsSection extends StatelessWidget {
  final HomeController controller;

  const SponsorsSection({super.key, required this.controller});

  String getLogo(Map sponsor) {
    final raw = sponsor['logo'];
    String logo = '${(raw is Map ? raw['url'] : raw) ?? ''}';

    if (logo.isNotEmpty && !logo.startsWith('http')) {
      logo = DioConnector.dio.options.baseUrl.replaceAll('/api/', '/') + logo;
    }
    return logo;
  }

  Future<void> openWebsite(Map sponsor) async {
    String link = '${sponsor['website'] ?? sponsor['website_url'] ?? sponsor['link'] ?? sponsor['url'] ?? ''}';
    if (link.isNotEmpty && !link.startsWith('http')) link = 'https://$link';

    final uri = Uri.tryParse(link);
    final opened = link.isNotEmpty &&
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!opened) Get.snackbar('Partner', 'Website not available.');
  }

  @override
  Widget build(BuildContext context) {
    const fallback = Icon(Icons.business, color: Colors.black54, size: 30);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeSectionTitle(
            title: 'Our Partners',
            action: 'See all',
            onAction: () => Get.toNamed(AppRoutes.partners),
          ),
          const SizedBox(height: 17),
          Obx(() {
            // 2 rows x 3 partners
            final list =
                controller.sponsors.whereType<Map>().take(6).toList();

            if (list.isEmpty) {
              return const HomeEmptyCard(
                message: 'Our partners will appear here.',
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: list.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 16,
                childAspectRatio: 1.0,
              ),
              itemBuilder: (context, index) {
                final sponsor = list[index];
                final logo = getLogo(sponsor);

                return InkWell(
                  onTap: () => openWebsite(sponsor), // logo and name
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: logo.isEmpty
                              ? fallback
                              : Image.network(
                                  logo,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => fallback,
                                ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        '${sponsor['name'] ?? 'Partner'}',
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
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }
}
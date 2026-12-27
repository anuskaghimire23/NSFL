import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:nsfl/routes/app_routes.dart';
import 'package:nsfl/service/home_service.dart';
import 'package:nsfl/utils/app_color.dart';
import 'package:nsfl/utils/dio_connector.dart';

class PartnersSection extends StatefulWidget {
  const PartnersSection({super.key});

  @override
  State<PartnersSection> createState() => _PartnersSectionState();
}

class _PartnersSectionState extends State<PartnersSection> {
  List<Map> partners = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final response = await HomeService.getSponsors();
      final List docs = response.data['docs'] ?? [];
      partners = docs.whereType<Map>().take(6).toList(); // 2 rows of 3
      if (partners.isNotEmpty) debugPrint('SPONSOR ROW: ${partners.first}');
    } catch (e) {
      debugPrint('Sponsor Error: $e');
    }
    if (mounted) setState(() => loading = false);
  }

  // First key that has a value.
  String pick(Map item, List<String> keys) {
    for (final key in keys) {
      final value = '${item[key] ?? ''}'.trim();
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  String logoUrl(Map item) {
    final raw = item['logo'];
    final logo = '${(raw is Map ? raw['url'] : raw) ?? ''}';
    if (logo.isEmpty || logo.startsWith('http')) return logo;
    final base = DioConnector.dio.options.baseUrl.replaceAll('/api/', '/');
    return base + (logo.startsWith('/') ? logo.substring(1) : logo);
  }

  Future<void> openWebsite(Map item) async {
    var link = pick(item, ['website', 'website_url', 'link', 'url']);
    if (link.isNotEmpty && !link.startsWith('http')) link = 'https://$link';
    final uri = Uri.tryParse(link);
    final opened = link.isNotEmpty &&
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) Get.snackbar('Partner', 'Website not available.');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('OUR PARTNERS',
                    style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'BarlowCondensed',
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1)),
              ),
              InkWell(
                onTap: () => Get.toNamed(AppRoutes.partners),
                child: const Text('See all',
                    style: TextStyle(
                        color: AppColor.primary, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Fueling the future of football.',
              style: TextStyle(color: AppColor.grey, fontSize: 15)),
          const SizedBox(height: 18),
          if (loading)
            const Center(child: CircularProgressIndicator())
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: partners.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 14,
                mainAxisExtent: 134,
              ),
              itemBuilder: (_, i) => tile(partners[i]),
            ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton(
              onPressed: () => Get.snackbar('Become a Sponsor',
                  'Sponsor registration is coming soon.'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
              ),
              child: const Text('Become a Sponsor 2026',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }

  Widget tile(Map item) {
    const fallback = Icon(Icons.business, color: Colors.black54, size: 30);
    final logo = logoUrl(item);

    return InkWell(
      onTap: () => openWebsite(item),
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          Container(
            height: 80,
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F7),
              borderRadius: BorderRadius.circular(18),
            ),
            child: logo.isEmpty
                ? fallback
                : Image.network(logo,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => fallback),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              pick(item, ['title', 'type', 'category', 'tier', 'name'])
                  .toUpperCase(),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: AppColor.grey, fontSize: 11, height: 1.25),
            ),
          ),
        ],
      ),
    );
  }
}
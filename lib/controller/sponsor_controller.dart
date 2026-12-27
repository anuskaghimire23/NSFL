import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../service/home_service.dart';
import '../utils/dio_connector.dart';

class SponsorItem {
  SponsorItem({required this.title, required this.logo, required this.website});
  final String title, logo, website;

  factory SponsorItem.fromJson(Map json) {
    // Returns the first key that has a value.
    String pick(List<String> keys) {
      for (final k in keys) {
        final v = json[k];
        if (v != null && '$v'.trim().isNotEmpty) return '$v'.trim();
      }
      return '';
    }

    final raw = json['logo'];
    var logo = '${(raw is Map ? raw['url'] : raw) ?? ''}';
    if (logo.isNotEmpty && !logo.startsWith('http')) {
      final base = DioConnector.dio.options.baseUrl.replaceAll('/api/', '/');
      logo = base + (logo.startsWith('/') ? logo.substring(1) : logo);
    }

    return SponsorItem(
      // CHECK these key names against your API (see the console).
      title: pick(['title', 'type', 'category', 'tier', 'name']),
      website: pick(['website', 'website_url', 'link', 'url']),
      logo: logo,
    );
  }
}

class SponsorController extends GetxController {
  final sponsors = <SponsorItem>[].obs;
  final isLoading = false.obs;
  final error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadSponsors();
  }

  Future<void> loadSponsors() async {
    isLoading.value = true;
    error.value = '';
    try {
      final response = await HomeService.getSponsors();
      final List docs = response.data['docs'] ?? [];
      if (docs.isNotEmpty) debugPrint('SPONSOR ROW: ${docs.first}');
      sponsors.assignAll(docs.whereType<Map>().map(SponsorItem.fromJson));
    } catch (e) {
      error.value = 'Could not load partners';
      debugPrint('Sponsor Error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> openWebsite(SponsorItem item) async {
    var link = item.website;
    if (link.isNotEmpty && !link.startsWith('http')) link = 'https://$link';
    final uri = Uri.tryParse(link);
    final opened = link.isNotEmpty &&
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) Get.snackbar('Partner', 'Website not available.');
  }
}
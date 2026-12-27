import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/sponsor_controller.dart';
import '../utils/app_color.dart';
import '../widgets/app_bottom_navigation.dart';

class SponsorTile extends StatelessWidget {
  const SponsorTile({super.key, required this.item, required this.onTap});
  final SponsorItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const fallback = Icon(Icons.business, color: Colors.black54, size: 30);

    return Column(
      children: [
        Expanded(
          child: Material(
            color: const Color(0xFFF5F5F7),
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18),
              child: SizedBox.expand(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: item.logo.isEmpty
                      ? fallback
                      : Image.network(
                          item.logo,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => fallback,
                        ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 30,
          child: Text(
            item.title.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColor.grey,
              fontSize: 11,
              height: 1.25,
            ),
          ),
        ),
      ],
    );
  }
}

class SponsorView extends StatelessWidget {
  SponsorView({super.key});

  final SponsorController controller = Get.put(SponsorController());

  void _onTab(int index) {
    if (index == 0) Get.until((route) => route.isFirst);
    if (index == 1) Get.offNamed('/fixtures');
    if (index == 2) Get.offNamed('/league-table');
    if (index == 3) Get.offNamed('/teams');
    if (index == 4) Get.offNamed('/more');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0C0F),
      bottomNavigationBar: AppBottomNavigation(selectedIndex: 4, onTap: _onTab),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF250F1A), Color(0xFF0F0C0F)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _header(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.loadSponsors,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    children: [
                      const Text(
                        'Fueling the future of\nfootball.',
                        style: TextStyle(
                          color: AppColor.primary,
                          fontFamily: 'BarlowCondensed',
                          fontSize: 28,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'NSFL is backed by brands that believe in youth, '
                        'discipline, and national pride. Join us in building '
                        'the next generation.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Obx(_grid),
                      const SizedBox(height: 16),
                      _button(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
    child: Row(
      children: [
        IconButton.filled(
          style: IconButton.styleFrom(backgroundColor: const Color(0xFF18171B)),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        const SizedBox(width: 14),
        const Text(
          'PARTNERS',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'BarlowCondensed',
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  Widget _grid() {
    final list = controller.sponsors.toList();
    if (controller.isLoading.value && list.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (list.isEmpty) {
      return Center(
        child: TextButton(
          onPressed: controller.loadSponsors,
          child: Text(
            controller.error.isEmpty
                ? 'No partners yet'
                : '${controller.error.value}. Tap to retry',
          ),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: list.length,
      // gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      //   crossAxisCount: 3,
      //   crossAxisSpacing: 15,
      //   mainAxisSpacing: 16,
      //   childAspectRatio: 1,
      // ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 2,
  crossAxisSpacing: 15,
  mainAxisSpacing: 16,
  mainAxisExtent: 148,
),
      itemBuilder: (_, i) => SponsorTile(
        item: list[i],
        onTap: () => controller.openWebsite(list[i]),
      ),
    );
  }

  Widget _button() => SizedBox(
    height: 56,
    child: ElevatedButton(
      onPressed: () => Get.snackbar(
        'Become a Sponsor',
        'Sponsor registration is coming soon.',
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColor.primary,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Become a Sponsor 2026',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          SizedBox(width: 8),
          Icon(Icons.chevron_right),
        ],
      ),
    ),
  );
}

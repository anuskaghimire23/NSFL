import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:nsfl/widgets/app_bottom_navigation.dart';

import '../routes/app_routes.dart';
import '../utils/app_color.dart';

const _card = Color(0xFF18171B);

class _MoreMenuItem {
  const _MoreMenuItem(this.icon, this.title, [this.route]);

  final IconData icon;
  final String title;
  final String? route;
}

class MoreView extends StatelessWidget {
  const MoreView({super.key});

  // Route names must match app_pages.dart.
  static const _menu = [
    _MoreMenuItem(Icons.bar_chart, 'Season Stats' , AppRoutes.seasonstats),
    _MoreMenuItem(Icons.track_changes, 'Results', AppRoutes.results),
    _MoreMenuItem(Icons.emoji_events_outlined, 'Top Scorers',AppRoutes.scorer),
    _MoreMenuItem(Icons.play_arrow_outlined, 'Match Highlights', AppRoutes.highlights),
    _MoreMenuItem(Icons.favorite_border, 'Partners', AppRoutes.partners),
    _MoreMenuItem(Icons.login, 'Login', AppRoutes.login),
    _MoreMenuItem(Icons.newspaper, 'News', AppRoutes.news),
    _MoreMenuItem(Icons.shield_outlined, 'About NSFL', AppRoutes.about),
    _MoreMenuItem(Icons.swap_horiz, 'Compare Teams', AppRoutes.compareTeams),
    _MoreMenuItem(Icons.notifications_none, 'Alerts & Following', AppRoutes.alerts),
  ];

  // Paste your social links here.
  static const _instagram = 'https://www.instagram.com/tdc.nsfl/';
  static const _whatsapp = '';

  Future<void> _open(String link) async {
    final ok = link.isNotEmpty &&
        await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
    if (!ok) Get.snackbar('Link', 'Link not available.', colorText: Colors.white);
  }

  void _onTab(int index) {
    if (index == 0) Get.until((route) => route.isFirst);
    if (index == 1) Get.offNamed('/fixtures');
    if (index == 2) Get.offNamed('/league-table');
    if (index == 3) Get.offNamed('/teams');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0C0F),
      bottomNavigationBar:
          AppBottomNavigation(selectedIndex: 4, onTap: _onTab),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF250F1A), Color(0xFF0F0C0F)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _title('MORE', 36),
              const SizedBox(height: 16),
              _box(Column(
                children: [
                  for (var i = 0; i < _menu.length; i++) ...[
                    _tile(_menu[i]),
                    if (i < _menu.length - 1)
                      const Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: Colors.white10),
                  ],
                ],
              )),
              const SizedBox(height: 24),
              _title('CONTACT US', 22),
              const SizedBox(height: 12),
              _contact(),
              const SizedBox(height: 20),
              Text(
                '© ${DateTime.now().year} Nepal School Football League. '
                'All rights reserved.\nDeveloped with ❤️ by 1or8',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColor.grey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _title(String text, double size) => Text(text,
      style: TextStyle(
          color: Colors.white,
          fontFamily: 'BarlowCondensed',
          fontSize: size,
          fontWeight: FontWeight.w800));

  Widget _box(Widget child) => Material(
        color: _card,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: child,
      );

  Widget _tile(_MoreMenuItem item) => ListTile(
        onTap: item.route == null ? null : () => Get.toNamed(item.route!),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: const Color(0xFF3A1528),
          child: Icon(item.icon, color: AppColor.primary),
        ),
        title: Text(item.title,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right, color: AppColor.grey),
      );

  Widget _contact() => _box(Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _info(Icons.location_on_outlined, 'Dhapakhel, Lalitpur, Nepal'),
            _info(Icons.phone_outlined, '+977 9801973985 / +977 9801973992'),
            _info(Icons.mail_outline, 'events@thunderbolts.com.np'),
            const Text('FOLLOW US',
                style: TextStyle(
                    color: AppColor.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              children: [
                ActionChip(
                    label: const Text('Instagram'),
                    onPressed: () => _open(_instagram)),
                ActionChip(
                    label: const Text('WhatsApp'),
                    onPressed: () => _open(_whatsapp)),
              ],
            ),
          ],
        ),
      ));

  Widget _info(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Icon(icon, color: AppColor.primary, size: 22),
            const SizedBox(width: 12),
            Expanded(
                child: Text(text, style: const TextStyle(color: Colors.white70))),
          ],
        ),
      );
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nsfl/utils/dio_connector.dart';
import 'package:nsfl/widgets/app_bottom_navigation.dart';

class TeamUi {
  static const pink = Color.fromARGB(255, 225, 88, 156);
  static const card = Color(0xFF19161C);
  static const border = Color(0xFF2E2933);
  static const grey = Color(0xFF9C95A3);

  static TextStyle heading(double size, [Color color = Colors.white]) =>
      GoogleFonts.barlowCondensed(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle body(
    double size, [
    Color color = Colors.white,
    FontWeight weight = FontWeight.w500,
  ]) =>
      GoogleFonts.barlow(fontSize: size, fontWeight: weight, color: color);

   static String imageUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.startsWith('http')) return url;

    var path = url.startsWith('/') ? url.substring(1) : url;
    // Same /storage/ folder that the League Table uses.
    if (!path.startsWith('storage/') && !path.startsWith('api/')) {
      path = 'storage/$path';
    }
    return Uri.parse(DioConnector.dio.options.baseUrl)
        .resolve('/$path')
        .toString();
  }

  static String initials(String? name) {
    final words =
        (name ?? '').split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) return words.first[0].toUpperCase();
    if (words.first.length == 2 && words.first == words.first.toUpperCase()) {
      return words.first;
    }
    return '${words[words.length - 2][0]}${words.last[0]}'.toUpperCase();
  }

  // People: first letters of the first two names, e.g. "SN"
  static String personInitials(String? name) {
    final words =
        (name ?? '').split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    return words.take(2).map((w) => w[0]).join().toUpperCase();
  }

  static void comingSoon(String feature) {
    Get.snackbar(
      feature,
      '$feature is coming soon.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: card,
      colorText: Colors.white,
      margin: const EdgeInsets.all(12),
    );
  }
}

class Avatar extends StatelessWidget {
  final String? name;
  final String? url;
  final double size;
  final Color color;
  final Color textColor;
  final bool border;
  final bool person;

  const Avatar({
    super.key,
    required this.name,
    this.url,
    this.size = 70,
    this.color = const Color(0xFF1E3A8A),
    this.textColor = Colors.white,
    this.border = true,
    this.person = false,
  });

  @override
  Widget build(BuildContext context) {
    final link = TeamUi.imageUrl(url);
    final text = Center(
      child: Text(
        person ? TeamUi.personInitials(name) : TeamUi.initials(name),
        style: TeamUi.heading(size * 0.36, textColor),
      ),
    );
        // Player and staff photos: no circle, head kept, soft fade at the bottom.
    if (person && link.isNotEmpty) {
      return SizedBox(
        width: size * 1.15,
        height: size * 1.4,
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.white, Colors.transparent],
            stops: [0.0, 0.7, 1.0],
          ).createShader(bounds),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              link,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, __, ___) =>
                  CircleAvatar(backgroundColor: color, child: text),
            ),
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      foregroundDecoration: border
          ? BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            )
          : null,
      child: link.isEmpty
          ? text
          :  Padding(
              padding: EdgeInsets.all(person ? 0 : 3),
              child: Image.network(
                link,
                fit: person ? BoxFit.cover : BoxFit.contain,
                errorBuilder: (_, __, ___) => text,
              ),
            ),
    );
  }
}

class TeamPage extends StatelessWidget {
  final Widget child;

  const TeamPage({super.key, required this.child});

  void _onTap(int index) {
    if (index == 0) {
      Get.until((route) => route.isFirst);
    } else if (index == 1) {
      Get.toNamed('fixtures');
    } else if (index == 2) {
      Get.toNamed('/league-table');
    } else if (index == 3) {
      Get.until((route) => route.settings.name == '/teams' || route.isFirst);
      if (Get.currentRoute != '/teams') Get.toNamed('/teams');
    } else {
      TeamUi.comingSoon(AppBottomNavigation.labels[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.center,
            colors: [Color(0xFF260F1D), Color(0xFF0F0C11)],
          ),
        ),
        child: SafeArea(child: child),
      ),
      bottomNavigationBar: AppBottomNavigation(
        selectedIndex: 3,
        onTap: _onTap,
      ),
    );
  }
}

class BackHeader extends StatelessWidget {
  final String title;

  const BackHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          IconButton(
            onPressed: Get.back,
            style: IconButton.styleFrom(backgroundColor: TeamUi.card),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: TeamUi.heading(28))),
        ],
      ),
    );
  }
}

class Pill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const Pill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? TeamUi.pink : TeamUi.card,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? TeamUi.pink : TeamUi.border,
          ),
        ),
        child: Text(
          label,
          style: TeamUi.body(14, Colors.white, FontWeight.w600),
        ),
      ),
    );
  }
}

class TabTitle extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const TabTitle({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 28),
        padding: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? TeamUi.pink : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          label,
          style: TeamUi.heading(22, selected ? TeamUi.pink : TeamUi.grey),
        ),
      ),
    );
  }
}

class StateMessage extends StatelessWidget {
  final bool loading;
  final String message;
  final VoidCallback onRetry;

  const StateMessage({
    super.key,
    required this.loading,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: TeamUi.pink),
      );
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: TeamUi.body(15)),
          TextButton(
            onPressed: onRetry,
            child: Text('Retry', style: TeamUi.body(15, TeamUi.pink)),
          ),
        ],
      ),
    );
  }
}
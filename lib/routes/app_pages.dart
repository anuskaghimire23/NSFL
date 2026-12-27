import 'package:get/get.dart';
import 'package:nsfl/binding/fixture_binding.dart';
import 'package:nsfl/binding/home_bindings.dart';
import 'package:nsfl/binding/onboarding_binding.dart';
import 'package:nsfl/binding/result_binding.dart';
import 'package:nsfl/binding/season_stats_binding.dart';
import 'package:nsfl/binding/sponsor_binding.dart';
import 'package:nsfl/binding/team_bindings.dart';
import 'package:nsfl/view/about_view.dart';
import 'package:nsfl/view/alert_view.dart';
import 'package:nsfl/view/compare_view.dart';
import 'package:nsfl/view/highlight_view.dart';
import 'package:nsfl/view/login_view.dart';
import 'package:nsfl/view/news_view.dart';
import 'package:nsfl/view/onboarding_view.dart';
import 'package:nsfl/view/home_view.dart';
import 'package:nsfl/view/fixture_view.dart';
import 'package:nsfl/view/league_table_view.dart';
import 'package:nsfl/view/player_view.dart';
import 'package:nsfl/view/result_view.dart';

import 'package:nsfl/view/more_view.dart';
import 'package:nsfl/view/sponsor_view.dart';
import 'package:nsfl/view/team_detail_view.dart';
import 'package:nsfl/view/teams_view.dart';
import 'package:nsfl/view/top_scorer_view.dart';

import '../view/season_stats_view .dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.results,
      page: () => const ResultsView(),
      binding: ResultsBinding(),
    ),

    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
    ),

    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),

    GetPage(name: AppRoutes.leagueTable, page: () => const LeagueTableView()),

    GetPage(name: AppRoutes.fixtures, page: () => const FixturesView()),

    GetPage(
      name: '/fixtures',
      page: () => const FixturesView(),
      binding: FixturesBinding(),
    ),

    GetPage(name: AppRoutes.more, page: () => const MoreView()),

    GetPage(
      name: '/teams',
      page: () => const TeamsView(),
      binding: TeamsBinding(),
    ),
    GetPage(
      name: '/team-detail',
      page: () => const TeamDetailView(),
      binding: TeamDetailBinding(),
    ),
    GetPage(
      name: '/player',
      page: () => const PlayerView(),
      binding: PlayerBinding(),
    ),
    GetPage(
      name: '/scorer',
      page: () => const TopScorerView(),
      binding: PlayerBinding(),
    ),

    GetPage(
      name: '/more',
      page: () => const MoreView(),
      // binding: PlayerBinding(),
    ),
    GetPage(
      name: '/season-stats',
      page: () => SeasonStatsView(),
      binding: SeasonStatsBinding(),
    ),

    GetPage(name: AppRoutes.highlights, page: () => HighlightView()),
GetPage(name: AppRoutes.partners, page: () =>SponsorView(), binding: SponsorBinding()),
GetPage(name: AppRoutes.news, page: () =>NewsView()),
GetPage(name: AppRoutes.about, page: () => AboutView()),
GetPage(name: AppRoutes.compareTeams, page: () => CompareView()),
GetPage(name: AppRoutes.alerts, page: () => AlertView()),
GetPage(name: AppRoutes.login, page: () => LoginView()),

  ];
}

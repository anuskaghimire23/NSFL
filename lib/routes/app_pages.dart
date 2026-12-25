import 'package:get/get.dart';
import 'package:nsfl/binding/fixture_binding.dart';
import 'package:nsfl/binding/home_bindings.dart';
import 'package:nsfl/binding/onboarding_binding.dart';
import 'package:nsfl/binding/result_binding.dart';
import 'package:nsfl/binding/team_bindings.dart';
import 'package:nsfl/view/onboarding_view.dart';
import 'package:nsfl/view/home_view.dart';
import 'package:nsfl/view/fixture_view.dart';
import 'package:nsfl/view/league_table_view.dart';
import 'package:nsfl/view/player_view.dart';
import 'package:nsfl/view/result_view.dart';

import 'package:nsfl/view/more_view.dart';
import 'package:nsfl/view/team_detail_view.dart';
import 'package:nsfl/view/teams_view.dart';
import 'package:nsfl/view/top_scorer_view.dart';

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

    GetPage(
      name: AppRoutes.leagueTable,
      page: () => const LeagueTableView(),
    ),

    GetPage(
      name: AppRoutes.fixtures,
      page: () => const FixturesView(),
    ),

     GetPage(
        name: '/fixtures',
      page: () => const FixturesView(),
      binding: FixturesBinding(),
    ),

    GetPage(
      name: AppRoutes.more,
      page: () => const MoreView(),
    ),

GetPage(
  name: '/teams',
  page: () => const TeamsView(),
  binding: TeamsBinding(),
),
GetPage(
  name: '/team-detail',
  page: () => const  TeamDetailView(),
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
  ];
}
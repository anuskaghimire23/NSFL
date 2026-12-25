import 'package:get/get.dart';
import 'package:nsfl/model/player_model.dart';
import 'package:nsfl/service/team_service.dart';

class PlayerController extends GetxController {
  // -1 means no valid id was passed. Stays non-null for your view.
  int playerId = -1;

  final player = Rxn<Doc>();
  final isLoading = false.obs;
  final error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _readArguments();
    getPlayer();
  }

  // Accepts an id (int or String) or a whole player object.
  void _readArguments() {
    final args = Get.arguments;

    if (args is Doc) {
      player.value = args; // show it at once, then refresh
      playerId = args.id ?? -1;
    } else if (args is int) {
      playerId = args;
    } else if (args is String) {
      playerId = int.tryParse(args) ?? -1;
    }
  }

  // Reads the players list page by page until this player is found
  Future<void> getPlayer() async {
    error.value = '';

    if (playerId == -1) {
      error.value = 'No player selected';
      return;
    }

    isLoading.value = true;

    try {
      var page = 1;
      var lastPage = 1;

      do {
        final response = await TeamService.getPlayers(page: page);
        final result = PlayerModel.fromJson(response.data);

        for (final item in result.docs) {
          if (item.id == playerId) {
            player.value = item;
            return;
          }
        }

        lastPage = result.meta?.lastPage?.toInt() ?? 1;
        page++;
      } while (page <= lastPage);

      error.value = 'Player not found';
    } catch (e) {
      error.value = 'Could not load this player';
      print('Player Error: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
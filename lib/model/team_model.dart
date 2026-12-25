class TeamModel {
    TeamModel({
        required this.success,
        required this.docs,
        required this.message,
    });

    final bool? success;
    final List<Doc> docs;
    final String? message;

    factory TeamModel.fromJson(Map<String, dynamic> json){ 
        return TeamModel(
            success: json["success"],
            docs: json["docs"] == null ? [] : List<Doc>.from(json["docs"]!.map((x) => Doc.fromJson(x))),
            message: json["message"],
        );
    }

}

class Doc {
    Doc({
        required this.id,
        required this.teamName,
        required this.teamDetails,
        required this.stadium,
        required this.teamManager,
        required this.foundedYear,
        required this.teamLogo,
        required this.players,
    });

    final int? id;
    final String? teamName;
    final String? teamDetails;
    final String? stadium;
    final String? teamManager;
    final String? foundedYear;
    final TeamLogo? teamLogo;
    final List<Player> players;

    factory Doc.fromJson(Map<String, dynamic> json){ 
        return Doc(
            id: json["id"],
            teamName: json["team_name"],
            teamDetails: json["team_details"],
            stadium: json["stadium"],
            teamManager: json["team_manager"],
            foundedYear: json["foundedYear"],
            teamLogo: json["team_logo"] == null ? null : TeamLogo.fromJson(json["team_logo"]),
            players: json["players"] == null ? [] : List<Player>.from(json["players"]!.map((x) => Player.fromJson(x))),
        );
    }

}

class Player {
    Player({
        required this.id,
        required this.name,
        required this.position,
        required this.nationality,
        required this.dateofbirth,
        required this.jersey,
        required this.height,
        required this.weight,
        required this.img,
        required this.goals,
        required this.cleansheet,
        required this.appearance,
        required this.yellowcards,
        required this.redcards,
    });

    final int? id;
    final String? name;
    final String? position;
    final String? nationality;
    final DateTime? dateofbirth;
    final num? jersey;
    final Height? height;
    final Weight? weight;
    final Img? img;
    final num? goals;
    final num? cleansheet;
    final num? appearance;
    final num? yellowcards;
    final num? redcards;

    factory Player.fromJson(Map<String, dynamic> json){ 
        return Player(
            id: json["id"],
            name: json["name"],
            position: json["position"],
            nationality: json["nationality"],
            dateofbirth: DateTime.tryParse(json["dateofbirth"] ?? ""),
            jersey: json["jersey"],
            height: json["height"] == null ? null : Height.fromJson(json["height"]),
            weight: json["weight"] == null ? null : Weight.fromJson(json["weight"]),
            img: json["img"] == null ? null : Img.fromJson(json["img"]),
            goals: json["goals"],
            cleansheet: json["cleansheet"],
            appearance: json["appearance"],
            yellowcards: json["yellowcards"],
            redcards: json["redcards"],
        );
    }

}

class Height {
    Height({
        required this.feet,
        required this.inches,
    });

    final num? feet;
    final num? inches;

    factory Height.fromJson(Map<String, dynamic> json){ 
        return Height(
            feet: json["feet"],
            inches: json["inches"],
        );
    }

}

class Img {
    Img({
        required this.url,
        required this.alt,
    });

    final String? url;
    final String? alt;

    factory Img.fromJson(Map<String, dynamic> json){ 
        return Img(
            url: json["url"],
            alt: json["alt"],
        );
    }

}

class Weight {
    Weight({
        required this.value,
    });

    final num? value;

    factory Weight.fromJson(Map<String, dynamic> json){ 
        return Weight(
            value: json["value"],
        );
    }

}

class TeamLogo {
    TeamLogo({
        required this.url,
        required this.alt,
        required this.createdAt,
        required this.updatedAt,
    });

    final String? url;
    final String? alt;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    factory TeamLogo.fromJson(Map<String, dynamic> json){ 
        return TeamLogo(
            url: json["url"],
            alt: json["alt"],
            createdAt: DateTime.tryParse(json["createdAt"] ?? ""),
            updatedAt: DateTime.tryParse(json["updatedAt"] ?? ""),
        );
    }

}

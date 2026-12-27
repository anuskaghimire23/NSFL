class PlayerModel {
    PlayerModel({
        required this.docs,
        required this.meta,
    });

    final List<Doc> docs;
    final Meta? meta;

    factory PlayerModel.fromJson(Map<String, dynamic> json){ 
        return PlayerModel(
            docs: json["docs"] == null ? [] : List<Doc>.from(json["docs"]!.map((x) => Doc.fromJson(x))),
            meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
        );
    }

}

class Doc {
    Doc({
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
        required this.team,
    });

    final dynamic id;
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
    final Team? team;

    factory Doc.fromJson(Map<String, dynamic> json){ 
        return Doc(
            id: json["id"],
            name: json["name"],
            position: json["position"],
            nationality: json["nationality"],
            dateofbirth: DateTime.tryParse(json["dateofbirth"] ?? ""),
            jersey: json["jersey"],
            height: json["height"] == null ? null : Height.fromJson(json["height"]),
            weight: json["weight"] == null ? null : Weight.fromJson(json["weight"]),
                       img: json["img"] is Map
                ? Img.fromJson(json["img"])
                : json["image"] is String
                    ? Img(url: json["image"], alt: null)
                    : null,
            goals: json["goals"],
            cleansheet: json["cleansheet"],
            appearance: json["appearance"],
            yellowcards: json["yellowcards"],
            redcards: json["redcards"],
            team: json["team"] == null ? null : Team.fromJson(json["team"]),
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

class Team {
    Team({
        required this.id,
        required this.teamName,
        required this.teamLogo,
    });

    final int? id;
    final String? teamName;
    final TeamLogo? teamLogo;

    factory Team.fromJson(Map<String, dynamic> json){ 
        return Team(
            id: json["id"],
            teamName: json["team_name"],
            teamLogo: json["team_logo"] == null ? null : TeamLogo.fromJson(json["team_logo"]),
        );
    }

}

class TeamLogo {
    TeamLogo({
        required this.url,
    });

    final String? url;

    factory TeamLogo.fromJson(Map<String, dynamic> json){ 
        return TeamLogo(
            url: json["url"],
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

class Meta {
    Meta({
        required this.total,
        required this.currentPage,
        required this.lastPage,
    });

    final num? total;
    final num? currentPage;
    final num? lastPage;

    factory Meta.fromJson(Map<String, dynamic> json){ 
        return Meta(
            total: json["total"],
            currentPage: json["current_page"],
            lastPage: json["last_page"],
        );
    }

}

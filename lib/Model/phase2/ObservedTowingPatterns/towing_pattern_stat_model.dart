import 'dart:convert';
/// status : true
/// city : "Houston"
/// stats : {"high":"5","medium":"5","low":"5","total":15}

TowingPatternStatModel towingPatternStatModelFromJson(String str) => TowingPatternStatModel.fromJson(json.decode(str));
String towingPatternStatModelToJson(TowingPatternStatModel data) => json.encode(data.toJson());
class TowingPatternStatModel {
  TowingPatternStatModel({
      this.status, 
      this.city, 
      this.stats,});

  TowingPatternStatModel.fromJson(dynamic json) {
    status = json['status'];
    city = json['city'];
    stats = json['stats'] != null ? Stats.fromJson(json['stats']) : null;
  }
  bool? status;
  String? city;
  Stats? stats;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status'] = status;
    map['city'] = city;
    if (stats != null) {
      map['stats'] = stats?.toJson();
    }
    return map;
  }

}

/// high : "5"
/// medium : "5"
/// low : "5"
/// total : 15

Stats statsFromJson(String str) => Stats.fromJson(json.decode(str));
String statsToJson(Stats data) => json.encode(data.toJson());
class Stats {
  Stats({
      this.high, 
      this.medium, 
      this.low, 
      this.total,});

  Stats.fromJson(dynamic json) {
    high = json['high'];
    medium = json['medium'];
    low = json['low'];
    total = json['total'];
  }
  String? high;
  String? medium;
  String? low;
  num? total;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['high'] = high;
    map['medium'] = medium;
    map['low'] = low;
    map['total'] = total;
    return map;
  }

}
import 'dart:convert';
/// status : true
/// message : "Towing patterns retrieved successfully"
/// city : "Houston"
/// last_updated : "2026-02-21T14:03:14.000000Z"
/// patterns : [{"zip_code":"77002","intensity":"high","boundary":null},{"zip_code":"77036","intensity":"high","boundary":null},{"zip_code":"77099","intensity":"high","boundary":null},{"zip_code":"77057","intensity":"high","boundary":null},{"zip_code":"77019","intensity":"high","boundary":null},{"zip_code":"77004","intensity":"medium","boundary":null},{"zip_code":"77006","intensity":"medium","boundary":null},{"zip_code":"77088","intensity":"medium","boundary":null},{"zip_code":"77061","intensity":"medium","boundary":null},{"zip_code":"77023","intensity":"medium","boundary":null},{"zip_code":"77007","intensity":"low","boundary":null},{"zip_code":"77024","intensity":"low","boundary":null},{"zip_code":"77034","intensity":"low","boundary":null},{"zip_code":"77070","intensity":"low","boundary":null},{"zip_code":"77339","intensity":"low","boundary":null}]

TowingPatternsModel towingPatternsModelFromJson(String str) => TowingPatternsModel.fromJson(json.decode(str));
String towingPatternsModelToJson(TowingPatternsModel data) => json.encode(data.toJson());
class TowingPatternsModel {
  TowingPatternsModel({
      this.status, 
      this.message, 
      this.city, 
      this.lastUpdated, 
      this.patterns,});

  TowingPatternsModel.fromJson(dynamic json) {
    status = json['status'];
    message = json['message'];
    city = json['city'];
    lastUpdated = json['last_updated'];
    if (json['patterns'] != null) {
      patterns = [];
      json['patterns'].forEach((v) {
        patterns?.add(Patterns.fromJson(v));
      });
    }
  }
  bool? status;
  String? message;
  String? city;
  String? lastUpdated;
  List<Patterns>? patterns;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status'] = status;
    map['message'] = message;
    map['city'] = city;
    map['last_updated'] = lastUpdated;
    if (patterns != null) {
      map['patterns'] = patterns?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// zip_code : "77002"
/// intensity : "high"
/// boundary : null

Patterns patternsFromJson(String str) => Patterns.fromJson(json.decode(str));
String patternsToJson(Patterns data) => json.encode(data.toJson());
class Patterns {
  Patterns({
    this.zipCode,
    this.intensity,
    this.boundary,
    this.reportCount,
    this.communityReportCount,
    this.publicReportCount,
    this.peakPeriod,
    this.windowDays,
  });

  Patterns.fromJson(dynamic json) {
    zipCode = json['zip_code'];
    intensity = json['intensity'];
    boundary = json['boundary'];
    reportCount = _toInt(json['report_count']);
    communityReportCount = _toInt(json['community_report_count']);
    publicReportCount = _toInt(json['public_report_count']);
    peakPeriod = json['peak_period'];
    windowDays = _toInt(json['window_days']);
  }

  String? zipCode;
  String? intensity;
  dynamic boundary;
  int? reportCount;
  int? communityReportCount;
  int? publicReportCount;
  String? peakPeriod;
  int? windowDays;

  Map<String, dynamic> toJson() => {
        'zip_code': zipCode,
        'intensity': intensity,
        'boundary': boundary,
        'report_count': reportCount,
        'community_report_count': communityReportCount,
        'public_report_count': publicReportCount,
        'peak_period': peakPeriod,
        'window_days': windowDays,
      };

  int? _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}

import 'dart:convert';
/// status : true
/// message : "Favorites retrieved successfully"
/// count : 2
/// data : [{"id":2,"user_id":"77","latitude":29.7604,"longitude":-95.3698,"location_name":"910 Bagby St, Houston, TX 77002, USA","street_name":"Main St","note":"Good for quick stops","visibility":"public","created_at":"2026-02-25T21:10:51.000000Z","updated_at":"2026-02-25T21:11:42.000000Z"},{"id":1,"user_id":"77","latitude":29.7604,"longitude":-95.3698,"location_name":"Reinerman St, Houston","street_name":"Reinerman St","note":"Free parking on Sundays","visibility":"private","created_at":"2026-02-25T21:10:45.000000Z","updated_at":"2026-02-25T21:10:45.000000Z"}]

FavoritesSpotsModel favoritesSpotsModelFromJson(String str) => FavoritesSpotsModel.fromJson(json.decode(str));
String favoritesSpotsModelToJson(FavoritesSpotsModel data) => json.encode(data.toJson());
class FavoritesSpotsModel {
  FavoritesSpotsModel({
      this.status, 
      this.message, 
      this.count, 
      this.data,});

  FavoritesSpotsModel.fromJson(dynamic json) {
    status = json['status'];
    message = json['message'];
    count = json['count'];
    if (json['data'] != null) {
      data = [];
      json['data'].forEach((v) {
        data?.add(FavoriteSpotData.fromJson(v));
      });
    }
  }
  bool? status;
  String? message;
  num? count;
  List<FavoriteSpotData>? data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status'] = status;
    map['message'] = message;
    map['count'] = count;
    if (data != null) {
      map['data'] = data?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// id : 2
/// user_id : "77"
/// latitude : 29.7604
/// longitude : -95.3698
/// location_name : "910 Bagby St, Houston, TX 77002, USA"
/// street_name : "Main St"
/// note : "Good for quick stops"
/// visibility : "public"
/// created_at : "2026-02-25T21:10:51.000000Z"
/// updated_at : "2026-02-25T21:11:42.000000Z"

FavoriteSpotData dataFromJson(String str) => FavoriteSpotData.fromJson(json.decode(str));
String dataToJson(FavoriteSpotData data) => json.encode(data.toJson());
class FavoriteSpotData {
  FavoriteSpotData({
      this.id, 
      this.userId, 
      this.latitude, 
      this.longitude, 
      this.locationName, 
      this.streetName, 
      this.note, 
      this.visibility, 
      this.createdAt, 
      this.updatedAt,});

  FavoriteSpotData.fromJson(dynamic json) {
    id = json['id'];
    userId = json['user_id'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    locationName = json['location_name'];
    streetName = json['street_name'];
    note = json['note'];
    visibility = json['visibility'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
  num? id;
  String? userId;
  num? latitude;
  num? longitude;
  String? locationName;
  String? streetName;
  String? note;
  String? visibility;
  String? createdAt;
  String? updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['user_id'] = userId;
    map['latitude'] = latitude;
    map['longitude'] = longitude;
    map['location_name'] = locationName;
    map['street_name'] = streetName;
    map['note'] = note;
    map['visibility'] = visibility;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    return map;
  }

}
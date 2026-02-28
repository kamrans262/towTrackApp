import 'dart:convert';
/// status : true
/// message : "Private parking spot retrieved successfully"
/// data : {"id":6,"latitude":31.40211757,"longitude":73.11819188,"location_name":"C428+QXW, Shadman Colony Muhammad Nagar, Faisalabad, 38000, Pakistan","street_name":null,"note":"testing from mobile","visibility":"private","created_at":"2026-02-27T21:51:04.000000Z","updated_at":"2026-02-27T21:55:35.000000Z"}

FavoriteSpotDetailModel favoriteSpotDetailModelFromJson(String str) => FavoriteSpotDetailModel.fromJson(json.decode(str));
String favoriteSpotDetailModelToJson(FavoriteSpotDetailModel data) => json.encode(data.toJson());
class FavoriteSpotDetailModel {
  FavoriteSpotDetailModel({
      this.status, 
      this.message, 
      this.data,});

  FavoriteSpotDetailModel.fromJson(dynamic json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }
  bool? status;
  String? message;
  Data? data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status'] = status;
    map['message'] = message;
    if (data != null) {
      map['data'] = data?.toJson();
    }
    return map;
  }

}

/// id : 6
/// latitude : 31.40211757
/// longitude : 73.11819188
/// location_name : "C428+QXW, Shadman Colony Muhammad Nagar, Faisalabad, 38000, Pakistan"
/// street_name : null
/// note : "testing from mobile"
/// visibility : "private"
/// created_at : "2026-02-27T21:51:04.000000Z"
/// updated_at : "2026-02-27T21:55:35.000000Z"

Data dataFromJson(String str) => Data.fromJson(json.decode(str));
String dataToJson(Data data) => json.encode(data.toJson());
class Data {
  Data({
      this.id, 
      this.latitude, 
      this.longitude, 
      this.locationName, 
      this.streetName, 
      this.note, 
      this.visibility, 
      this.createdAt, 
      this.updatedAt,});

  Data.fromJson(dynamic json) {
    id = json['id'];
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
  num? latitude;
  num? longitude;
  String? locationName;
  dynamic streetName;
  String? note;
  String? visibility;
  String? createdAt;
  String? updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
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
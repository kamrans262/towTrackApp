import 'dart:convert';
/// status : true
/// message : "Public spots retrieved successfully"
/// count : 1
/// radius_km : "5"
/// data : [{"id":2,"latitude":29.7604,"longitude":-95.3698,"location_name":"910 Bagby St, Houston, TX 77002, USA","street_name":"Main St","note":"Good for quick stops","distance":0,"created_at":"2026-02-25T21:10:51.000000Z"}]

PublicSpotsModel publicSpotsModelFromJson(String str) => PublicSpotsModel.fromJson(json.decode(str));
String publicSpotsModelToJson(PublicSpotsModel data) => json.encode(data.toJson());
class PublicSpotsModel {
  PublicSpotsModel({
      this.status, 
      this.message, 
      this.count, 
      this.radiusKm, 
      this.data,});

  PublicSpotsModel.fromJson(dynamic json) {
    status = json['status'];
    message = json['message'];
    count = json['count'];
    radiusKm = json['radius_km'];
    if (json['data'] != null) {
      data = [];
      json['data'].forEach((v) {
        data?.add(PublicSpotData.fromJson(v));
      });
    }
  }
  bool? status;
  String? message;
  num? count;
  String? radiusKm;
  List<PublicSpotData>? data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status'] = status;
    map['message'] = message;
    map['count'] = count;
    map['radius_km'] = radiusKm;
    if (data != null) {
      map['data'] = data?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

/// id : 2
/// latitude : 29.7604
/// longitude : -95.3698
/// location_name : "910 Bagby St, Houston, TX 77002, USA"
/// street_name : "Main St"
/// note : "Good for quick stops"
/// distance : 0
/// created_at : "2026-02-25T21:10:51.000000Z"

PublicSpotData dataFromJson(String str) => PublicSpotData.fromJson(json.decode(str));
String dataToJson(PublicSpotData data) => json.encode(data.toJson());
class PublicSpotData {
  PublicSpotData({
      this.id, 
      this.latitude, 
      this.longitude, 
      this.locationName, 
      this.streetName, 
      this.note, 
      this.distance, 
      this.createdAt,});

  PublicSpotData.fromJson(dynamic json) {
    id = json['id'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    locationName = json['location_name'];
    streetName = json['street_name'];
    note = json['note'];
    distance = json['distance'];
    createdAt = json['created_at'];
  }
  num? id;
  num? latitude;
  num? longitude;
  String? locationName;
  String? streetName;
  String? note;
  num? distance;
  String? createdAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['latitude'] = latitude;
    map['longitude'] = longitude;
    map['location_name'] = locationName;
    map['street_name'] = streetName;
    map['note'] = note;
    map['distance'] = distance;
    map['created_at'] = createdAt;
    return map;
  }

}
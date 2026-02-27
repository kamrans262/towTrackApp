import 'dart:convert';
/// status : true
/// message : "Parking spot saved successfully"
/// data : {"latitude":29.7604,"longitude":-97.3698,"location_name":"Reinerman St, Houston","street_name":"Reinerman St","note":"Free parking on Sundays","visibility":"private","user_id":77,"updated_at":"2026-02-27T18:31:45.000000Z","created_at":"2026-02-27T18:31:45.000000Z","id":3}

ParkingSpotModel parkingSpotModelFromJson(String str) => ParkingSpotModel.fromJson(json.decode(str));
String parkingSpotModelToJson(ParkingSpotModel data) => json.encode(data.toJson());
class ParkingSpotModel {
  ParkingSpotModel({
      this.status, 
      this.message, 
      this.data,});

  ParkingSpotModel.fromJson(dynamic json) {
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

/// latitude : 29.7604
/// longitude : -97.3698
/// location_name : "Reinerman St, Houston"
/// street_name : "Reinerman St"
/// note : "Free parking on Sundays"
/// visibility : "private"
/// user_id : 77
/// updated_at : "2026-02-27T18:31:45.000000Z"
/// created_at : "2026-02-27T18:31:45.000000Z"
/// id : 3

Data dataFromJson(String str) => Data.fromJson(json.decode(str));
String dataToJson(Data data) => json.encode(data.toJson());
class Data {
  Data({
      this.latitude, 
      this.longitude, 
      this.locationName, 
      this.streetName, 
      this.note, 
      this.visibility, 
      this.userId, 
      this.updatedAt, 
      this.createdAt, 
      this.id,});

  Data.fromJson(dynamic json) {
    latitude = json['latitude'];
    longitude = json['longitude'];
    locationName = json['location_name'];
    streetName = json['street_name'];
    note = json['note'];
    visibility = json['visibility'];
    userId = json['user_id'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
  }
  num? latitude;
  num? longitude;
  String? locationName;
  String? streetName;
  String? note;
  String? visibility;
  num? userId;
  String? updatedAt;
  String? createdAt;
  num? id;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['latitude'] = latitude;
    map['longitude'] = longitude;
    map['location_name'] = locationName;
    map['street_name'] = streetName;
    map['note'] = note;
    map['visibility'] = visibility;
    map['user_id'] = userId;
    map['updated_at'] = updatedAt;
    map['created_at'] = createdAt;
    map['id'] = id;
    return map;
  }

}
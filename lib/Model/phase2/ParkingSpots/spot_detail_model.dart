import 'dart:convert';
/// status : true
/// message : "Parking spot retrieved successfully"
/// data : {"id":2,"latitude":29.7604,"longitude":-95.3698,"location_name":"910 Bagby St, Houston, TX 77002, USA","street_name":"Main St","note":"Good for quick stops","visibility":"public","is_mine":false,"created_at":"2026-02-25T21:10:51.000000Z","updated_at":"2026-02-25T21:11:42.000000Z"}

SpotDetailModel spotDetailModelFromJson(String str) => SpotDetailModel.fromJson(json.decode(str));
String spotDetailModelToJson(SpotDetailModel data) => json.encode(data.toJson());
class SpotDetailModel {
  SpotDetailModel({
      this.status, 
      this.message, 
      this.data,});

  SpotDetailModel.fromJson(dynamic json) {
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

/// id : 2
/// latitude : 29.7604
/// longitude : -95.3698
/// location_name : "910 Bagby St, Houston, TX 77002, USA"
/// street_name : "Main St"
/// note : "Good for quick stops"
/// visibility : "public"
/// is_mine : false
/// created_at : "2026-02-25T21:10:51.000000Z"
/// updated_at : "2026-02-25T21:11:42.000000Z"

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
      this.isMine, 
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
    isMine = json['is_mine'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
  num? id;
  num? latitude;
  num? longitude;
  String? locationName;
  String? streetName;
  String? note;
  String? visibility;
  bool? isMine;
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
    map['is_mine'] = isMine;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    return map;
  }

}
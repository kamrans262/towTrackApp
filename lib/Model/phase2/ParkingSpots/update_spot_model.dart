import 'dart:convert';
/// status : true
/// message : "Parking spot updated successfully"
/// data : {"id":2,"user_id":"77","latitude":29.7604,"longitude":-95.3698,"location_name":"910 Bagby St, Houston, TX 77002, USA","street_name":"Main St","note":"Good for quick stops, Good","visibility":"public","created_at":"2026-02-25T21:10:51.000000Z","updated_at":"2026-02-27T18:45:30.000000Z"}

UpdateSpotModel updateSpotModelFromJson(String str) => UpdateSpotModel.fromJson(json.decode(str));
String updateSpotModelToJson(UpdateSpotModel data) => json.encode(data.toJson());
class UpdateSpotModel {
  UpdateSpotModel({
      this.status, 
      this.message, 
      this.data,});

  UpdateSpotModel.fromJson(dynamic json) {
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
/// user_id : "77"
/// latitude : 29.7604
/// longitude : -95.3698
/// location_name : "910 Bagby St, Houston, TX 77002, USA"
/// street_name : "Main St"
/// note : "Good for quick stops, Good"
/// visibility : "public"
/// created_at : "2026-02-25T21:10:51.000000Z"
/// updated_at : "2026-02-27T18:45:30.000000Z"

Data dataFromJson(String str) => Data.fromJson(json.decode(str));
String dataToJson(Data data) => json.encode(data.toJson());
class Data {
  Data({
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

  Data.fromJson(dynamic json) {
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
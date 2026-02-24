import 'dart:convert';
/// status : true
/// message : "Explanation generated successfully"
/// data : {"id":5,"explanation":"There is no parking sign or information provided in the image. As a result, I can't provide an explanation for a specific parking sign. If you can provide an image of a parking sign or describe it to me, I'd be happy to help interpret it for you. Please check nearby signage for parking restrictions and information.","disclaimer":"Advice provided by AI and not guaranteed for accuracy. Please verify local rules.","image_path":"https://towtrackwhiz.s3.us-central-1.ionoscloud.com/alaZmzReuTDMPCbshsXF1771884547.jpg","created_at":"2026-02-23T22:09:08.000000Z"}

ExplainSignModel explainSignModelFromJson(String str) => ExplainSignModel.fromJson(json.decode(str));
String explainSignModelToJson(ExplainSignModel data) => json.encode(data.toJson());
class ExplainSignModel {
  ExplainSignModel({
      this.status, 
      this.message, 
      this.data,});

  ExplainSignModel.fromJson(dynamic json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? ExplainSignData.fromJson(json['data']) : null;
  }
  bool? status;
  String? message;
  ExplainSignData? data;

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

/// id : 5
/// explanation : "There is no parking sign or information provided in the image. As a result, I can't provide an explanation for a specific parking sign. If you can provide an image of a parking sign or describe it to me, I'd be happy to help interpret it for you. Please check nearby signage for parking restrictions and information."
/// disclaimer : "Advice provided by AI and not guaranteed for accuracy. Please verify local rules."
/// image_path : "https://towtrackwhiz.s3.us-central-1.ionoscloud.com/alaZmzReuTDMPCbshsXF1771884547.jpg"
/// created_at : "2026-02-23T22:09:08.000000Z"

ExplainSignData dataFromJson(String str) => ExplainSignData.fromJson(json.decode(str));
String dataToJson(ExplainSignData data) => json.encode(data.toJson());
class ExplainSignData {
  ExplainSignData({
      this.id, 
      this.explanation, 
      this.disclaimer, 
      this.imagePath, 
      this.createdAt,});

  ExplainSignData.fromJson(dynamic json) {
    id = json['id'];
    explanation = json['explanation'];
    disclaimer = json['disclaimer'];
    imagePath = json['image_path'];
    createdAt = json['created_at'];
  }
  num? id;
  String? explanation;
  String? disclaimer;
  String? imagePath;
  String? createdAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['explanation'] = explanation;
    map['disclaimer'] = disclaimer;
    map['image_path'] = imagePath;
    map['created_at'] = createdAt;
    return map;
  }

}
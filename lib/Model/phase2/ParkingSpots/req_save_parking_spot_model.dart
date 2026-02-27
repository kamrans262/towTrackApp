class ReqSaveParkingSpotModel {
  String? latitude;
  String? longitude;
  String? locationName;
  String? note;
  String? visibility;

  ReqSaveParkingSpotModel({
    this.latitude,
    this.longitude,
    this.locationName,
    this.note,
    this.visibility,
  });

  ReqSaveParkingSpotModel.fromJson(Map<String, dynamic> json) {
    latitude = json['latitude'];
    longitude = json['longitude'];
    locationName = json['location_name'];
    note = json['note'];
    visibility = json['visibility'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['location_name'] = locationName;
    data['note'] = note;
    data['visibility'] = visibility;
    return data;
  }
}
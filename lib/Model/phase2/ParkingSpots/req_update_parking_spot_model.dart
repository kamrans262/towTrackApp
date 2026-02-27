class ReqUpdateParkingSpotModel {
  String? note;
  String? visibility;

  ReqUpdateParkingSpotModel({
    this.note,
    this.visibility,
  });

  ReqUpdateParkingSpotModel.fromJson(Map<String, dynamic> json) {
    note = json['note'];
    visibility = json['visibility'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['note'] = note;
    data['visibility'] = visibility;
    return data;
  }
}
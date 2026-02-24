class ReqExplainSignModel {
  String? image;
  String? question;

  ReqExplainSignModel({
    this.image,
    this.question,
  });

  ReqExplainSignModel.fromJson(Map<String, dynamic> json) {
    image = json['image'];
    question = json['question'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['image'] = image;
    data['question'] = question;
    return data;
  }
}
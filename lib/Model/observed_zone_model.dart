import 'package:towtrackwhiz/Controller/Dashboard/home_controller.dart';

class ObservedZoneModel {
  final String zip;
  final TowingIntensity intensity;

  ObservedZoneModel({
    required this.zip,
    required this.intensity,
  });

  factory ObservedZoneModel.fromJson(Map<String, dynamic> json) {
    return ObservedZoneModel(
      zip: json['zip'],
      intensity: TowingIntensity.values.firstWhere(
            (e) => e.name == json['intensity'],
      ),
    );
  }
}

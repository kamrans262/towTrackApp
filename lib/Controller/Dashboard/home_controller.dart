import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Model/Alerts/location_model.dart';
import 'package:towtrackwhiz/Model/phase2/ObservedTowingPatterns/towing_pattern_stat_model.dart';
import 'package:towtrackwhiz/Model/phase2/ObservedTowingPatterns/towing_patterns_model.dart';
import 'package:towtrackwhiz/Model/phase2/ParkingSpots/favorite_spot_detail_model.dart';
import 'package:towtrackwhiz/Model/phase2/ParkingSpots/favorites_spots_model.dart';
import 'package:towtrackwhiz/Model/phase2/ParkingSpots/public_spots_model.dart';
import 'package:towtrackwhiz/Model/phase2/ParkingSpots/req_save_parking_spot_model.dart';
import 'package:towtrackwhiz/Model/phase2/ParkingSpots/req_update_parking_spot_model.dart';
import 'package:towtrackwhiz/Model/phase2/ParkingSpots/spot_detail_model.dart';
import 'package:towtrackwhiz/Repository/dashboard_repo.dart';

import '../../Core/Common/Widgets/app_button.dart';
import '../../Core/Common/Widgets/toasts.dart';
import '../../Core/Common/Widgets/towtrack_overlay_widgets.dart';
import '../../Core/Common/helper.dart';
import '../../Core/Constants/app_strings.dart';
import '../../Core/Utils/log_util.dart';
import '../../Model/Alerts/community_alert_res_model.dart';
import '../../Model/Alerts/map_picker_screen.dart';
import '../../Model/Alerts/report_tow_req_model.dart';
import '../../Model/Vehicle/vehicle_list_model.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class HomeController extends GetxController {
  final TextEditingController commentController = TextEditingController();
  var currentIndex = 0.obs;
  final List<String> towTypes = TowEvent.values.map((e) => e.label).toList();
  RxString imagePath = Strings.attachFile.obs;
  var selectedVehicle = Rxn<VehiclesListModel>();
  var selectedType = Rxn<TowEvent>();
  RxBool isTypeValid = true.obs;
  RxBool isVehicleSelected = true.obs;
  RxBool isLocationPicked = true.obs;
  final RxBool isSubmittingTow = false.obs;
  final RxString reportTowError = ''.obs;
  DashboardRepo? dashboardRepo;
  RxBool isGetLocLoading = false.obs;
  RxBool isHeatMapLoading = false.obs;

  /// NOTE: Keep initial values 0.0 but ensure we don't call map with them.
  RxDouble initialLat = (0.0).obs;
  RxDouble initialLong = (0.0).obs;

  bool get hasDeviceLocation =>
      !(initialLat.value == 0.0 && initialLong.value == 0.0) &&
      initialLat.value >= -90 &&
      initialLat.value <= 90 &&
      initialLong.value >= -180 &&
      initialLong.value <= 180;

  RxList<VehiclesListModel> vehiclesList = <VehiclesListModel>[].obs;
  RxList<CommunityAlertsModel> allAlertsList = <CommunityAlertsModel>[].obs;
  RxList<Patterns> towingPatternsList = <Patterns>[].obs;

  ////////////Map Items////////////////
  final Completer<GoogleMapController> mapController =
  Completer<GoogleMapController>();
  final Completer<GoogleMapController> mapController1 =
  Completer<GoogleMapController>();

  Rxn<LatLng> pickedLocation = Rxn<LatLng>(); // confirmed location
  Rxn<LatLng> tempLocation = Rxn<LatLng>(); // temporary preview marker
  RxString pickedAddress = "Tap on map to get location".obs;
  RxString showPickedAddressOnMap = "Tap on map to get location address".obs;

  /// Preview marker only
  // void previewMarker(LatLng latLng) {
  //   tempLocation.value = latLng;
  // }

  /// Preview marker only (with reverse geocoding)
  void previewMarker(LatLng latLng) async {
    tempLocation.value = latLng;
    showPickedAddressOnMap.value = "Fetching address...";

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latLng.latitude,
        latLng.longitude,
      );
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        showPickedAddressOnMap.value =
        "${p.street ?? ''}, ${p.locality ?? ''}, ${p.administrativeArea ??
            ''}, ${p.country ?? ''}";
      } else {
        showPickedAddressOnMap.value = "No address found";
      }
    } catch (e) {
      showPickedAddressOnMap.value = "Failed to get address";
    }
  }

  ////////////////////////////////////

  @override
  void onInit() {
    dashboardRepo = DashboardRepo();
    loadObservedZones();
    getAllParkingSpots();
    super.onInit();
  }

  /// First-call helper — ensures we have a location before doing heavy work.
  Future<void> firstApiCall() async {
    Log.i('Dashboard startup', 'Waiting for a location fix');
    await _ensureLocationAvailable(timeout: const Duration(seconds: 8));
    Log.i('Dashboard startup', 'Refreshing map data');
    await refreshZones();
    Log.i('Dashboard startup', 'Map data refresh finished');
  }

  /// Improved clustering with non-overlapping zones
  List<HeatZone> clusterAlerts(List<CommunityAlertsModel> alerts) {
    const double clusterRadius = 1.6; // km
    final List<HeatZone> clusters = [];
    final Set<CommunityAlertsModel> assignedAlerts = {};

    for (final alert in alerts) {
      if (assignedAlerts.contains(alert)) continue;

      final latStr = alert.latitude;
      final lngStr = alert.longitude;
      if (latStr == null || lngStr == null) continue;

      double? lat;
      double? lng;
      try {
        lat = double.parse(latStr);
        lng = double.parse(lngStr);
      } catch (_) {
        continue;
      }

      if (lat == 0.0 && lng == 0.0) continue;

      // Find nearby alerts within cluster radius
      final nearbyAlerts = <CommunityAlertsModel>[];
      final currentPoint = LatLng(lat, lng);

      for (final otherAlert in alerts) {
        if (assignedAlerts.contains(otherAlert)) continue;

        final otherLatStr = otherAlert.latitude;
        final otherLngStr = otherAlert.longitude;
        if (otherLatStr == null || otherLngStr == null) continue;

        double? otherLat;
        double? otherLng;
        try {
          otherLat = double.parse(otherLatStr);
          otherLng = double.parse(otherLngStr);
        } catch (_) {
          continue;
        }

        final otherPoint = LatLng(otherLat, otherLng);
        final distance = _calculateDistance(currentPoint, otherPoint);

        if (distance <= clusterRadius) {
          nearbyAlerts.add(otherAlert);
          assignedAlerts.add(otherAlert);
        }
      }

      // Calculate cluster center as centroid of all points
      if (nearbyAlerts.isNotEmpty) {
        double avgLat = 0;
        double avgLng = 0;

        for (final alert in nearbyAlerts) {
          avgLat += double.parse(alert.latitude!);
          avgLng += double.parse(alert.longitude!);
        }

        avgLat /= nearbyAlerts.length;
        avgLng /= nearbyAlerts.length;

        final score = nearbyAlerts.length;
        final alertCount = nearbyAlerts.length;
        final lastUpdated = nearbyAlerts
            .map((e) => DateTime.tryParse(e.createdAt ?? '') ?? DateTime.now())
            .reduce((a, b) => a.isAfter(b) ? a : b);

        clusters.add(
          HeatZone(
            id: 'cluster_${clusters.length}',
            center: LatLng(avgLat, avgLng),
            alerts: nearbyAlerts,
            score: score,
            alertCount: alertCount,
            lastUpdated: lastUpdated,
          ),
        );
      }
    }

    return clusters;
  }

  /// Calculate distance between two points in km
  double _calculateDistance(LatLng point1, LatLng point2) {
    const double earthRadius = 6371; // Earth's radius in km

    final double dLat = (point2.latitude - point1.latitude) * pi / 180;
    final double dLng = (point2.longitude - point1.longitude) * pi / 180;

    final double a =
        sin(dLat / 2) * sin(dLat / 2) +
            cos(point1.latitude * pi / 180) *
                cos(point2.latitude * pi / 180) *
                sin(dLng / 2) *
                sin(dLng / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  /// Improved polygon building with better visual properties
  void buildPolygons() {
    final set = <Polygon>{};
    for (final zone in zones) {
      final color = _colorFromCategory(
        zone.colorCategory,
      ).withValues(alpha: 0.3);
      final strokeColor = _colorFromCategory(zone.colorCategory);

      set.add(
        Polygon(
          polygonId: PolygonId(zone.id),
          points: zone.polygon,
          fillColor: color,
          strokeColor: strokeColor,
          strokeWidth: 2,
          // strokePattern: [2, 5], // Dashed pattern for better visibility
          consumeTapEvents: true,
          geodesic: true,
          // Follow earth's curvature
          onTap: () => _onZoneTapped(zone),
        ),
      );
    }
    polygons.clear();
    polygons.addAll(set);
  }

  Set<Marker> getMarkers() {
    final Set<Marker> markers = {};

    for (final spot in displayedSpots) {
      markers.add(
        Marker(
          markerId: MarkerId(spot.id.toString()),
          position: LatLng(spot.latitude, spot.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            spot.visibility == 'private'
                ? BitmapDescriptor.hueRose
                : BitmapDescriptor.hueCyan,
          ),
          onTap: () async {
            spot.visibility == 'private'
                ? await getFavoriteSpotDetail(id: spot.id.toString())
                : await getParkingSpotDetail(id: spot.id.toString());

            final detail = spotDetailModel.value;
            final favoriteDetail = favoriteSpotDetailModel.value;
            noteController.text = spot.visibility == 'private'
                ? favoriteDetail.data!.note.toString()
                : detail.data!.note.toString();
            isPublicSpot.value = spot.visibility == 'private'
                ? favoriteDetail.data?.visibility == "private"
                : detail.data?.visibility == "private";

            showParkingBottomSheet(
              position: LatLng(spot.latitude, spot.longitude),
              spotId: spot.id.toString(),
              spotLocation: spot.locationName.toString(),
            );
          },
        ),
      );
    }

    // Community reports are shown on the Live Alerts map. The Towing Patterns
    // map uses ObservedMapWidget and does not call this method.
    for (var index = 0; index < allAlertsList.length; index++) {
      final alert = allAlertsList[index];
      final lat = double.tryParse(alert.latitude ?? '');
      final lng = double.tryParse(alert.longitude ?? '');
      if (lat == null ||
          lng == null ||
          !lat.isFinite ||
          !lng.isFinite ||
          lat < -90 ||
          lat > 90 ||
          lng < -180 ||
          lng > 180 ||
          (lat == 0 && lng == 0)) {
        continue;
      }

      final rawType = alert.alertType?.trim();
      final alertTitle = rawType == null || rawType.isEmpty
          ? 'Community alert'
          : rawType
              .replaceAll('_', ' ')
              .replaceAll('-', ' ')
              .split(' ')
              .where((word) => word.isNotEmpty)
              .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
              .join(' ');
      final location = alert.location?.trim();
      final comment = alert.comments?.trim();
      final snippet = location != null && location.isNotEmpty
          ? location
          : (comment != null && comment.isNotEmpty ? comment : 'Tap for details');

      markers.add(
        Marker(
          markerId: MarkerId('community_alert_${alert.id ?? index}'),
          position: LatLng(lat, lng),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueCyan,
          ),
          zIndexInt: 2,
          infoWindow: InfoWindow(title: alertTitle, snippet: snippet),
        ),
      );
    }

    return markers;
  }

  /// ---------------- COMMUNITY ALERTS ----------------
  Future<void> getMapAlertList() async {
    try {
      // Do not clear earlier list until successful fetch to avoid UI flicker
      // But show loading state
      // isHeatMapLoading.value = true;

      // Ensure we have a valid location (try quickly)
      await _ensureLocationAvailable(timeout: const Duration(seconds: 6));

      // If still zero, call API without coords (or you may decide to bail)
      final lat = initialLat.value;
      final lng = initialLong.value;

      final result = await dashboardRepo?.getAllAlertListForMap(
        latitude: lat,
        longitude: lng,
      );

      if (result != null) {
        // Defensive: ensure parsed alerts are valid
        final fetched = result.alerts ?? [];
        allAlertsList.value = fetched;
      }
    } catch (e) {
      Log.d("getCommunityAlertList - Home Controller", e.toString());
    }
  }

  void resetDialogData() {
    isTypeValid.value = true;
    isVehicleSelected.value = true;
    isLocationPicked.value = true;
    commentController.clear();
    pickedLocation.value = null;
    tempLocation.value = null;
    pickedAddress.value = "Tap on map to get location";
    selectedVehicle.value = null;
    selectedType.value = null;
    imagePath.value = Strings.attachFile;
    isSubmittingTow.value = false;
    reportTowError.value = '';
  }

  /// Use the real GPS marker already shown on the home map when starting a report.
  /// The user can still tap the location field to choose a different spot.
  Future<void> prefillReportLocation() async {
    final position = currentMarker.value ??
        ((initialLat.value != 0 && initialLong.value != 0)
            ? LatLng(initialLat.value, initialLong.value)
            : null);
    if (position == null ||
        position.latitude == 0 || position.longitude == 0) return;

    pickedLocation.value = position;
    pickedAddress.value = 'Current location (tap to change)';
    isLocationPicked.value = true;
    try {
      final marks = await placemarkFromCoordinates(
        position.latitude, position.longitude,
      );
      if (pickedLocation.value != position || marks.isEmpty) return;
      final place = marks.first;
      final parts = [
        place.street, place.locality,
        place.administrativeArea, place.country,
      ].whereType<String>().where((value) => value.trim().isNotEmpty).toSet();
      if (parts.isNotEmpty) pickedAddress.value = parts.join(', ');
    } catch (_) {
      // GPS coordinates remain selected even if reverse geocoding is offline.
    }
  }

  /// Confirm and set marker
  Future<void> setMarker() async {
    if (tempLocation.value == null) return;

    pickedLocation.value = tempLocation.value;
    try {
      pickedAddress.value = showPickedAddressOnMap.value;
    } catch (e) {
      pickedAddress.value = "No address found";
    }
  }

  Future<void> navigateToPickLoc() async {
    tempLocation.value = null;

    // Opening the picker must not wait for GPS. iOS may deny or delay a
    // location request, but the user can still choose a point on the map.
    final picked = pickedLocation.value;
    final hasCurrentLocation = initialLat.value != 0 && initialLong.value != 0;
    final target = picked ??
        (hasCurrentLocation
            ? LatLng(initialLat.value, initialLong.value)
            : null);

    if (target != null) {
      tempLocation.value = target;
    }

    isGetLocLoading.value = false;
    Get.to(
      () => MapPickerScreen(
        initialCameraPos: target == null
            ? null
            : CameraPosition(target: target, zoom: 12),
      ),
    );
  }

  Future<List<VehiclesListModel>> getVehicleList() async {
    try {
      vehiclesList.value = [];
      final result = await dashboardRepo?.getMyVehicleList();
      if (result != null) {
        vehiclesList.value = result.vehicles ?? [];
      }
    } catch (e) {
      Log.d("getVehicleList - ProfileController", e.toString());
    }
    return vehiclesList;
  }

  Future<void> reportTow() async {
    if (isSubmittingTow.value) return;

    reportTowError.value = '';
    final location = pickedLocation.value;
    isTypeValid.value = selectedType.value != null;
    isLocationPicked.value = location != null &&
        location.latitude != 0 && location.longitude != 0;

    if (!isTypeValid.value || !isLocationPicked.value) {
      reportTowError.value = !isTypeValid.value && !isLocationPicked.value
          ? 'Choose a tow type and location to submit your report.'
          : !isTypeValid.value
              ? 'Please choose the type of towing activity.'
              : 'Please select a location on the map.';
      return;
    }

    final photoPath = imagePath.value;
    final hasPhoto = photoPath.isNotEmpty && photoPath != Strings.attachFile;
    if (hasPhoto) {
      try {
        if (await File(photoPath).length() > 5 * 1024 * 1024) {
          reportTowError.value = 'Photo is too large (maximum 5 MB). Please choose a smaller photo, or submit without one.';
          return;
        }
      } catch (_) {
        reportTowError.value = 'Could not read the attached photo. Please choose it again.';
        return;
      }
    }

    isSubmittingTow.value = true;
    try {
      final report = ReportTowReqModel(
        image: hasPhoto ? photoPath : null,
        latitude: location!.latitude.toString(),
        longitude: location.longitude.toString(),
        location: pickedAddress.value,
        date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
        alertType: selectedType.value!.apiValue,
        comments: commentController.text.trim(),
        vehicleId: selectedVehicle.value?.id,
      );
      final result = await dashboardRepo?.reportTowApi(model: report);
      if (result == null ||
          result.status != true ||
          result.data?.id == null) {
        throw ClientException(
          result?.message ?? 'The server did not confirm that the report was saved.',
        );
      }

      if (Get.isDialogOpen == true) Get.back();
      ToastAndDialog.showCustomSnackBar(
        result.message ?? 'Tow report created successfully',
      );
      unawaited(refreshZones());
    } catch (e) {
      reportTowError.value = e is ClientException
          ? e.message
          : 'Could not save the report. Please check your connection and try again.';
      Log.d('reportTow - HomeController', e.toString());
    } finally {
      isSubmittingTow.value = false;
    }
  }

  Future<void> pickImageFromSource(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        imageQuality: 70,
      );

      if (picked != null) {
        final file = await Helper.compressMedia(picked);
        imagePath.value = file!.path;
      }
    } catch (e) {
      if (Get.isDialogOpen == true) {
        Get.back();
      }
      ToastAndDialog.errorDialog(e);
    }
  }

  ///<<<<<<<<<<<<<::::::::::::::::::::::::::::::::HEAT MAP WIDGET::::::::::::::::::::::::::::::::::::::::>>>>>>>>>>>>>>>///

  RxBool isLocServiceEnabled = true.obs;
  RxBool isLocPermissionGranted = true.obs;

  GoogleMapController? heatMapController;
  double heatMapZoom = 13.0;
  double observedMapCameraZoom = 12.0;

  final polygons = <Polygon>{}.obs;
  final zones = <HeatZone>[].obs;
  HeatZone? _lastAlertedZone;
  final currentMarker = Rxn<LatLng>();
  final isCheckingLocation = false.obs;

  Timer? _refreshTimer;
  StreamSubscription<Position>? _positionSub;
  bool _isStartingLocationWatch = false;
  bool _hasCenteredOnDeviceLocation = false;

  static const refreshInterval = Duration(minutes: 5);

  // these will be assigned from widget (not constructor)
  // Future<List<CommunityAlertsModel>> Function()? onRefreshZones;
  bool smartAlertsEnabled = true;

  @override
  void onClose() {
    _refreshTimer?.cancel();
    _positionSub?.cancel();
    super.onClose();
  }

  Color _colorFromCategory(String cat) {
    switch (cat) {
      case 'red':
        return Colors.red;
      case 'yellow':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  void _onZoneTapped(HeatZone zone) {
    Get.bottomSheet(_zoneDetailsSheet(zone));
  }

  Widget _zoneDetailsSheet(HeatZone zone) {
    final formatter = DateFormat.yMMMd().add_jm();
    final zoneColor = _colorFromCategory(zone.colorCategory);

    return TowTrackSheetShell(
      title: "${zone.colorCategory.toUpperCase()} zone",
      subtitle: "Recent towing activity in this area",
      icon: Icons.warning_amber_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              color: zoneColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Row(
              children: [
                Container(
                  width: 16.w,
                  height: 16.w,
                  decoration: BoxDecoration(
                    color: zoneColor,
                    borderRadius: BorderRadius.circular(5.r),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    "${zone.score} activity points",
                    style: TextStyle(
                      color: AppColors.black,
                      fontSize: AppTypography.bodySize.sp,
                      fontWeight: AppTypography.semibold,
                    ),
                  ),
                ),
                Text(
                  "${zone.alertCount} alerts",
                  style: TextStyle(
                    color: AppColors.black,
                    fontSize: AppTypography.bodySize.sp,
                    fontWeight: AppTypography.semibold,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          _buildSheetInfoRow(
            icon: Icons.notifications_active_outlined,
            label: "Recent alerts",
            value: "${zone.alertCount}",
          ),
          SizedBox(height: 10.h),
          _buildSheetInfoRow(
            icon: Icons.schedule_rounded,
            label: "Last updated",
            value: formatter.format(zone.lastUpdated),
          ),
          SizedBox(height: 12.h),
          Text(
            "Patterns based on past reports and public data. Not real-time.",
            style: TextStyle(
              color: AppColors.hintColor,
              fontSize: AppTypography.captionSize.sp,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSheetInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 34.w,
          height: 34.w,
          decoration: BoxDecoration(
            color: AppColors.lightPrimary,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary, size: 18.sp),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.hintColor,
              fontSize: AppTypography.supportingSize.sp,
              fontWeight: AppTypography.semibold,
            ),
          ),
        ),
        Text(
          value,
          textAlign: TextAlign.right,
          style: TextStyle(
            color: AppColors.black,
            fontSize: AppTypography.bodySize.sp,
            fontWeight: AppTypography.semibold,
          ),
        ),
      ],
    );
  }

  ///<<<<<<<<<<<<<::::::::::::::::::::::::::::::::Observed MAP WIDGET::::::::::::::::::::::::::::::::::::::::>>>>>>>>>>>>>>>///

  GoogleMapController? observedMapController;
  final RxSet<Polygon> observedPolygons = <Polygon>{}.obs;
  final RxBool isObservedPatternsLoading = false.obs;
  final RxString observedPatternsError = ''.obs;
  final RxString observedCity = ''.obs;
  final RxString observedPatternsLastUpdated = ''.obs;
  final RxMap<String, String> zipRiskMap = <String, String>{}.obs;
  final RxDouble zoom = 12.0.obs;
  Rx<TowingPatternStatModel> towingPatternStatModel = TowingPatternStatModel()
      .obs;

  Future<void> loadObservedZones() async {
    isObservedPatternsLoading.value = true;
    observedPatternsError.value = '';
    try {
      if (initialLat.value == 0 || initialLong.value == 0) {
        observedPolygons.clear();
        observedPatternsError.value = 'Location is not available yet.';
        return;
      }

      String? city;
      try {
        final places = await placemarkFromCoordinates(
          initialLat.value,
          initialLong.value,
        );
        final place = places.isNotEmpty ? places.first : null;
        city = place?.locality?.trim().isNotEmpty == true
            ? place!.locality!.trim()
            : place?.subAdministrativeArea?.trim();
      } catch (e) {
        // GPS still gives us coordinates if the platform geocoder is unavailable.
        Log.d('loadObservedZones - reverse geocoding', e.toString());
      }

      // iOS Simulator and some devices can return a placemark without a city.
      // Keep the Multan simulator workflow testable using its known city bounds.
      if (city == null || city.isEmpty) {
        final latitude = initialLat.value;
        final longitude = initialLong.value;
        if (latitude >= 29.8 &&
            latitude <= 30.6 &&
            longitude >= 71.1 &&
            longitude <= 72.1) {
          city = 'Multan';
        }
      }

      if (city == null || city.isEmpty) {
        observedPolygons.clear();
        observedPatternsError.value = 'Could not identify your city.';
        return;
      }

      observedCity.value = city;
      final result = await dashboardRepo?.getAllTowingPatterns(city: city);
      observedPatternsLastUpdated.value = result?.lastUpdated ?? '';
      towingPatternsList.value = result?.patterns ?? [];
      final Set<Polygon> polygons = {};

      for (final pattern in towingPatternsList) {
        final boundary = pattern.boundary;
        if (boundary is! List) continue;
        final points = <LatLng>[];
        for (final coordinate in boundary) {
          if (coordinate is! List || coordinate.length < 2) continue;
          final latitude = _parseMapCoordinate(coordinate[0]);
          final longitude = _parseMapCoordinate(coordinate[1]);
          if (latitude == null || longitude == null) continue;
          points.add(LatLng(latitude, longitude));
        }
        if (points.length < 3) continue;
        polygons.add(Polygon(
          polygonId: PolygonId(pattern.zipCode ?? ''),
          points: points,
          fillColor: getRiskColor(pattern.intensity),
          strokeColor: Colors.black,
          strokeWidth: 1,
          consumeTapEvents: true,
          onTap: () => _showObservedPatternDetails(pattern, city!),
        ));
      }

      observedPolygons.clear();
      observedPolygons.addAll(polygons);
      if (polygons.isEmpty) {
        observedPatternsError.value = 'Towing patterns are not available for $city yet.';
      }
    } catch (e) {
      observedPolygons.clear();
      observedPatternsError.value = 'Could not load towing patterns. Tap to retry.';
      Log.d("loadObservedZones", e.toString());
    } finally {
      isObservedPatternsLoading.value = false;
    }
  }

  void _showObservedPatternDetails(Patterns pattern, String city) {
    final intensity = pattern.intensity?.toLowerCase() ?? 'unknown';
    final reportCount = pattern.reportCount ?? 0;
    final windowDays = pattern.windowDays ?? 90;
    final color = switch (intensity) {
      'high' => Colors.red,
      'medium' => Colors.orange,
      'low' => Colors.green,
      _ => Colors.grey,
    };
    final updatedAt = DateTime.tryParse(observedPatternsLastUpdated.value);
    final updatedLabel = updatedAt == null
        ? 'Update time unavailable'
        : 'Updated ${DateFormat('MMM d, yyyy').format(updatedAt.toLocal())}';

    Get.bottomSheet(
      SafeArea(
        top: false,
        child: Container(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 22.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD5DEDF),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(height: 18.h),
              Row(
                children: [
                  Icon(Icons.location_on_outlined, color: color, size: 24.sp),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'Towing pattern zone',
                      style: TextStyle(
                        color: const Color(0xFF102C3E),
                        fontSize: AppTypography.cardTitleSize.sp,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: Get.back,
                    icon: const Icon(Icons.close_rounded),
                    tooltip: 'Close',
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  '${intensity[0].toUpperCase()}${intensity.substring(1)} activity',
                  style: TextStyle(
                    color: color,
                    fontSize: AppTypography.bodySize.sp,
                    fontWeight: AppTypography.bold,
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                'City: $city',
                style: TextStyle(
                  color: const Color(0xFF102C3E),
                  fontSize: AppTypography.bodySize.sp,
                ),
              ),
              SizedBox(height: 5.h),
              Text(
                'ZIP code: ${pattern.zipCode?.isNotEmpty == true ? pattern.zipCode : 'Not provided'}',
                style: TextStyle(
                  color: const Color(0xFF102C3E),
                  fontSize: AppTypography.bodySize.sp,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                '$reportCount tow reports in the last $windowDays days',
                style: TextStyle(
                  color: const Color(0xFF102C3E),
                  fontSize: AppTypography.bodySize.sp,
                  fontWeight: AppTypography.bold,
                ),
              ),
              if (pattern.peakPeriod?.isNotEmpty == true) ...[
                SizedBox(height: 5.h),
                Text(
                  'Most common: ${pattern.peakPeriod}',
                  style: TextStyle(
                    color: const Color(0xFF102C3E),
                    fontSize: AppTypography.bodySize.sp,
                  ),
                ),
              ],
              SizedBox(height: 10.h),
              Text(
                updatedLabel,
                style: TextStyle(
                  color: AppColors.hintColor,
                  fontSize: AppTypography.supportingSize.sp,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                'Patterns based on past reports and public data. Not real-time.',
                style: TextStyle(
                  color: AppColors.hintColor,
                  fontSize: AppTypography.supportingSize.sp,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  double? _parseMapCoordinate(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  Color getRiskColor(String? intensity) {
    switch (intensity?.toLowerCase()) {
      case "high":
        return Colors.red.withAlpha(128);
      case "medium":
        return Colors.orange.withAlpha(128);
      case "low":
        return Colors.green.withAlpha(128);
      default:
        return Colors.grey.withAlpha(128);
    }
  }

  Future<void> zoomInHeatmap() async {
    final mapController = heatMapController;
    if (mapController == null) return;

    heatMapZoom = (heatMapZoom + 1).clamp(2.0, 21.0).toDouble();
    try {
      await mapController.animateCamera(
        CameraUpdate.zoomTo(heatMapZoom),
      );
    } catch (e) {
      Log.d("zoomInHeatmap", e.toString());
    }
  }

  Future<void> zoomOutHeatmap() async {
    final mapController = heatMapController;
    if (mapController == null) return;

    heatMapZoom = (heatMapZoom - 1).clamp(2.0, 21.0).toDouble();
    try {
      await mapController.animateCamera(
        CameraUpdate.zoomTo(heatMapZoom),
      );
    } catch (e) {
      Log.d("zoomOutHeatmap", e.toString());
    }
  }

  Future<void> zoomInObserved() async {
    final mapController = observedMapController;
    if (mapController == null) return;

    observedMapCameraZoom =
        (observedMapCameraZoom + 1).clamp(2.0, 21.0).toDouble();
    zoom.value = observedMapCameraZoom;
    try {
      await mapController.animateCamera(
        CameraUpdate.zoomTo(observedMapCameraZoom),
      );
    } catch (e) {
      Log.d("zoomInObserved", e.toString());
    }
  }

  Future<void> zoomOutObserved() async {
    final mapController = observedMapController;
    if (mapController == null) return;

    observedMapCameraZoom =
        (observedMapCameraZoom - 1).clamp(2.0, 21.0).toDouble();
    zoom.value = observedMapCameraZoom;
    try {
      await mapController.animateCamera(
        CameraUpdate.zoomTo(observedMapCameraZoom),
      );
    } catch (e) {
      Log.d("zoomOutObserved", e.toString());
    }
  }

  Future<void> getTowingPatternStats() async {
    try {
      ToastAndDialog.progressIndicator();
      final result = await dashboardRepo?.getTowingPatternsStats(city: observedCity.value);
      towingPatternStatModel.value = result!;
    } catch (e, s) {
      Log.d("getTowingPatternStats - HomeController", '$e & $s');
    }
    finally {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    }
  }

  /// ---------------- LOCATION WATCH ----------------
  Future<void> _startLocationWatch() async {
    if (_positionSub != null || _isStartingLocationWatch) return;
    _isStartingLocationWatch = true;
    try {
      final posStream = await Helper.getCurrentLocationStream();
      if (posStream == null) {
        Log.e('HomeLocation', 'Could not create the device location stream.');
        return;
      }

      _positionSub = posStream.listen(
        (pos) {
          final point = LatLng(pos.latitude, pos.longitude);
          _applyDeviceLocation(point, source: 'location stream');
          if (hasDeviceLocation && smartAlertsEnabled) {
            _onLocationUpdate(point);
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          Log.e('HomeLocation', 'Location stream error: $error');
          Log.e('HomeLocation', stackTrace.toString());
        },
        cancelOnError: false,
      );
      Log.i('HomeLocation', 'Device location stream subscribed.');
    } catch (error, stackTrace) {
      Log.e('HomeLocation', 'Could not start location stream: $error');
      Log.e('HomeLocation', stackTrace.toString());
    } finally {
      _isStartingLocationWatch = false;
    }
  }

  void _applyDeviceLocation(LatLng point, {required String source}) {
    if (point.latitude == 0.0 && point.longitude == 0.0) {
      Log.w('HomeLocation', 'Ignoring invalid 0,0 position from $source.');
      return;
    }
    initialLat.value = point.latitude;
    initialLong.value = point.longitude;
    animateMarker(point);
    Log.i(
      'HomeLocation',
      'Device position from $source: ${point.latitude}, ${point.longitude}',
    );
    if (!_hasCenteredOnDeviceLocation) {
      unawaited(_centerHomeMapOnDevice(point));
    }
  }

  void onHomeMapCreated(GoogleMapController controller) {
    heatMapController = controller;
    Log.i('HomeLocation', 'Home Google Map controller is ready.');
    if (hasDeviceLocation && !_hasCenteredOnDeviceLocation) {
      unawaited(
        _centerHomeMapOnDevice(LatLng(initialLat.value, initialLong.value)),
      );
    } else if (!hasDeviceLocation) {
      Log.i('HomeLocation', 'Map is ready; waiting for a device GPS fix.');
    }
  }

  LatLng? oldPosition;

  Future<void> animateMarker(LatLng newPosition) async {
    if (oldPosition == null) {
      oldPosition = newPosition;
      currentMarker.value = newPosition;
      return;
    }

    final startLat = oldPosition!.latitude;
    final startLng = oldPosition!.longitude;
    final endLat = newPosition.latitude;
    final endLng = newPosition.longitude;

    const duration = Duration(seconds: 1);
    final tick = 20; // 20 fps
    final step = duration.inMilliseconds ~/ tick;
    int elapsed = 0;

    Timer.periodic(Duration(milliseconds: step), (timer) {
      elapsed += step;
      final t = (elapsed / duration.inMilliseconds).clamp(0.0, 1.0);

      final lat = startLat + (endLat - startLat) * t;
      final lng = startLng + (endLng - startLng) * t;

      currentMarker.value = LatLng(lat, lng);

      if (t >= 1.0) {
        timer.cancel();
        oldPosition = newPosition;
      }
    });
  }

  Future<void> _centerHomeMapOnDevice(LatLng pos) async {
    if (_hasCenteredOnDeviceLocation) return;
    final controller = heatMapController;
    if (controller == null) {
      Log.i('HomeLocation', 'GPS fix received; map is not ready yet.');
      return;
    }
    try {
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(CameraPosition(target: pos, zoom: 13)),
      );
      _hasCenteredOnDeviceLocation = true;
      Log.i('HomeLocation', 'Home map centered on device GPS.');
    } catch (error, stackTrace) {
      Log.e('HomeLocation', 'Could not center Home map on device GPS: $error');
      Log.e('HomeLocation', stackTrace.toString());
    }
  }

  void _onLocationUpdate(LatLng point) {
    if (isCheckingLocation.value) return;
    isCheckingLocation.value = true;

    try {
      for (final zone in zones) {
        if (zone.score >= 15 && zone.containsPoint(point)) {
          // ✅ only alert if it's a different zone
          if (_lastAlertedZone == null || _lastAlertedZone!.id != zone.id) {
            _showImmediateAlert(zone);
            _lastAlertedZone = zone;
          }
          break;
        }
      }

      // ✅ reset when user leaves all red zones
      final insideAnyZone = zones.any(
            (z) => z.score >= 15 && z.containsPoint(point),
      );
      if (!insideAnyZone) {
        _lastAlertedZone = null;
      }
    } finally {
      Future.delayed(
        const Duration(seconds: 3),
            () => isCheckingLocation.value = false,
      );
    }
  }

  void _showImmediateAlert(HeatZone zone) {
    if (Get.isDialogOpen ?? false) return;
    Get.dialog(
      AlertDialog(
        title: const Text('⚠️ High towing risk'),
        backgroundColor: AppColors.white,
        surfaceTintColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
        content: Text('${zone.alertCount} alerts recently. Park with caution.'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Dismiss')),
        ],
      ),
    );
  }

  /// ---------------- REFRESH ZONES ----------------
  Future<void> refreshZones() async {
    try {
      // The map widgets are rebuilt while loading; discard their old platform
      // controllers so zoom/location actions wait for the new map instances.
      heatMapController = null;
      observedMapController = null;
      isHeatMapLoading.value = true;
      isLocServiceEnabled.value = await Geolocator.isLocationServiceEnabled();
      LocationPermission locPermission = await Geolocator.checkPermission();
      isLocPermissionGranted.value =
          locPermission == LocationPermission.always ||
              locPermission == LocationPermission.whileInUse;

      // cancel and restart timer if requested
      _refreshTimer?.cancel();
      _refreshTimer = Timer.periodic(refreshInterval, (_) => refreshZones());

      // Always fetch new alerts from API (make sure location is available)
      Log.i('Dashboard startup', 'Fetching live alerts');
      await getMapAlertList();
      Log.i('Dashboard startup', 'Fetching towing patterns');
      await loadObservedZones();
      Log.i('Dashboard startup', 'Fetching public parking spots');
      await getAllParkingSpots();
      Log.i('Dashboard startup', 'All startup data requests finished');

      // Build clusters & polygons defensively
      zones.assignAll(clusterAlerts(allAlertsList));
      buildPolygons();
    } catch (e) {
      debugPrint("❌ Failed to refresh zones: $e");
    } finally {
      isHeatMapLoading.value = false;
    }
  }

  /// Ensure we have a valid location if possible. If we can't get a live stream,
  /// try single-shot. This prevents calling APIs with 0,0.
  Future<void> _ensureLocationAvailable({
    Duration timeout = const Duration(seconds: 6),
  }) async {
    if (hasDeviceLocation) {
      Log.i('HomeLocation', 'Using existing device fix.');
      if (!_hasCenteredOnDeviceLocation) {
        unawaited(
          _centerHomeMapOnDevice(LatLng(initialLat.value, initialLong.value)),
        );
      }
      unawaited(_startLocationWatch());
      return;
    }

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      Log.i('HomeLocation', 'Location services enabled: $serviceEnabled');
      if (!serviceEnabled) {
        Log.e('HomeLocation', 'Device location services are disabled.');
        return;
      }

      var permission = await Geolocator.checkPermission();
      Log.i('HomeLocation', 'Location permission: $permission');
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        Log.i('HomeLocation', 'Location permission after request: $permission');
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        Log.e(
          'HomeLocation',
          'Cannot get device GPS: permission is $permission.',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: timeout,
        ),
      );
      _applyDeviceLocation(
        LatLng(position.latitude, position.longitude),
        source: 'one-time GPS request',
      );
      unawaited(_startLocationWatch());
    } catch (error, stackTrace) {
      Log.e('HomeLocation', 'Could not get current device GPS: $error');
      Log.e('HomeLocation', stackTrace.toString());
      unawaited(_startLocationWatch());
    }
  }

  /// ---------------- PARKING NOTES ----------------
  Rx<PublicSpotsModel> publicSpotsModel = PublicSpotsModel().obs;
  Rx<FavoritesSpotsModel> favoritesSpotsModel = FavoritesSpotsModel().obs;
  Rx<SpotDetailModel> spotDetailModel = SpotDetailModel().obs;
  Rx<FavoriteSpotDetailModel> favoriteSpotDetailModel = FavoriteSpotDetailModel().obs;
  RxBool isShowingFavorites = false.obs;
  RxList<MapSpot> displayedSpots = <MapSpot>[].obs;
  final TextEditingController noteController = TextEditingController();
  RxBool isPublicSpot = false.obs;

  Future<void> getAllParkingSpots() async {
    try {
      isHeatMapLoading.value = true;

      final result = await dashboardRepo?.getAllPublicSpots();
      if (result != null) {
        publicSpotsModel.value = result;
        displayedSpots.value =
            convertPublicToMapSpots(result.data);
        isShowingFavorites.value = false;
      }
    } catch (e, s) {
      Log.d("getAllParkingSpots - HomeController", '$e & $s');
    } finally {
      isHeatMapLoading.value = false;
    }
  }

  Future<void> getMyFavouritesSpots() async {
    try {
      ToastAndDialog.progressIndicator();
      isHeatMapLoading.value = true;

      final result = await dashboardRepo?.getMyFavouritesSpots();
      if (result != null) {
        favoritesSpotsModel.value = result;
        displayedSpots.value =
            convertFavoritesToMapSpots(result.data);
        isShowingFavorites.value = true;
      }
    } catch (e, s) {
      Log.d("getMyFavouritesSpots - HomeController", '$e & $s');
    } finally {
      isHeatMapLoading.value = false;
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    }
  }

  Future<void> getParkingSpotDetail({required String id}) async {
    try {
      ToastAndDialog.progressIndicator();
      final result = await dashboardRepo?.getParkingSpotDetail(id: id);
      spotDetailModel.value = result!;
    } catch (e, s) {
      Log.d("getParkingSpotDetail - HomeController", '$e & $s');
    } finally {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    }
  }

  Future<void> getFavoriteSpotDetail({required String id}) async {
    try {
      ToastAndDialog.progressIndicator();
      final result = await dashboardRepo?.getFavoriteSpotDetail(id: id);
      favoriteSpotDetailModel.value = result!;
    } catch (e, s) {
      Log.d("getFavoriteSpotDetail - HomeController", '$e & $s');
    } finally {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    }
  }

  Future<void> saveParkingSpot({required LatLng position}) async {
    try {
      ToastAndDialog.progressIndicator();
      ReqSaveParkingSpotModel reqSaveParkingSpotModel = ReqSaveParkingSpotModel();
      reqSaveParkingSpotModel.latitude = position.latitude.toString();
      reqSaveParkingSpotModel.longitude = position.longitude.toString();
      reqSaveParkingSpotModel.note = noteController.text;
      reqSaveParkingSpotModel.visibility =
      isPublicSpot.value ? "private" : "public";
      await dashboardRepo?.saveParkingSpot(model: reqSaveParkingSpotModel);
      if (isShowingFavorites.value) {
        await getMyFavouritesSpots();
      } else {
        await getAllParkingSpots();
      }
    } catch (e, s) {
      Log.d("saveParkingSpot - HomeController", '$e & $s');
    } finally {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    }
  }

  Future<void> updateParkingSpot({required String id}) async {
    try {
      ToastAndDialog.progressIndicator();
      ReqUpdateParkingSpotModel reqUpdateParkingSpotModel = ReqUpdateParkingSpotModel();
      reqUpdateParkingSpotModel.note = noteController.text;
      reqUpdateParkingSpotModel.visibility =
      isPublicSpot.value ? "private" : "public";
      await dashboardRepo?.updateParkingSpot(
        id: id,
        model: reqUpdateParkingSpotModel,
      );
      if (isShowingFavorites.value) {
        await getMyFavouritesSpots();
      } else {
        await getAllParkingSpots();
      }
    } catch (e, s) {
      Log.d("updateParkingSpot - HomeController", '$e & $s');
    } finally {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    }
  }

  Future<void> deleteParkingSpot({required String id}) async {
    try {
      ToastAndDialog.progressIndicator();
      final result = await dashboardRepo?.deleteParkingSpot(id: id);
      if (result != null) {
        displayedSpots.removeWhere((element) => element.id.toString() == id);
        displayedSpots.refresh();
        ToastAndDialog.showCustomSnackBar(result);
      }
    } catch (e, s) {
      if (e is ClientException) {
        ToastAndDialog.showCustomSnackBar(e.message);
      } else {
        ToastAndDialog.showCustomSnackBar(e.toString());
      }
      Log.d("deleteParkingSpot - ExplainSignController", '$e & $s');
    } finally {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    }
  }

  void showParkingBottomSheet({
    required LatLng position,
    String? spotId,
    String? spotLocation,
  }) {
    if (spotId == null) {
      noteController.clear();
      isPublicSpot.value = false;
    }

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setStateSheet) {
          final isEditing = spotId != null;

          return TowTrackSheetShell(
            title: isEditing ? spotLocation ?? "Parking Spot" : "Add Parking Spot",
            subtitle: isEditing
                ? "Update the details for this saved location"
                : "Save a useful location for quick access",
            icon: isEditing
                ? Icons.edit_location_alt_outlined
                : Icons.add_location_alt_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Obx(
                  () => TowTrackActionTile(
                    icon: isPublicSpot.value
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    title: isPublicSpot.value
                        ? "Saved as favorite"
                        : "Save as favorite",
                    subtitle: isPublicSpot.value
                        ? "This location is in your favorites"
                        : "Keep this location available for later",
                    onTap: () {
                      isPublicSpot.value = !isPublicSpot.value;
                    },
                  ),
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: noteController,
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: "Add a note (optional)",
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 28.h),
                      child: Icon(
                        Icons.notes_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    filled: true,
                    fillColor: AppColors.scaffoldBgColor,
                    hintStyle: TextStyle(
                      color: AppColors.hintColor,
                      fontSize: AppTypography.bodySize.sp,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: const BorderSide(color: Color(0xFFE4ECEB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: const BorderSide(color: Color(0xFFE4ECEB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: BorderSide(
                        color: AppColors.primary,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Obx(
                  () => Material(
                    color: AppColors.scaffoldBgColor,
                    borderRadius: BorderRadius.circular(14.r),
                    child: SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.symmetric(horizontal: 12.w),
                      value: isPublicSpot.value,
                      activeTrackColor: AppColors.primary,
                      title: Text(
                        "Private spot",
                        style: TextStyle(
                          color: AppColors.black,
                          fontSize: AppTypography.bodySize.sp,
                          fontWeight: AppTypography.semibold,
                        ),
                      ),
                      subtitle: Text(
                        "Only you can view this saved location",
                        style: TextStyle(
                          color: AppColors.hintColor,
                          fontSize: AppTypography.captionSize.sp,
                        ),
                      ),
                      onChanged: (value) {
                        isPublicSpot.value = value;
                      },
                    ),
                  ),
                ),
                SizedBox(height: 18.h),
                if (isEditing)
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          onPressed: () async {
                            await updateParkingSpot(id: spotId);
                            Get.back();
                            await refreshZones();
                          },
                          title: "Update",
                          width: double.infinity,
                          height: 48.h,
                          cornerRadius: 14.r,
                          btnColor: AppColors.primary,
                          textColor: AppColors.white,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: AppButton(
                          onPressed: () async {
                            await deleteParkingSpot(id: spotId);
                            Get.back();
                            await refreshZones();
                          },
                          title: "Delete",
                          width: double.infinity,
                          height: 48.h,
                          cornerRadius: 14.r,
                          btnColor: AppColors.redColor,
                          textColor: AppColors.white,
                        ),
                      ),
                    ],
                  )
                else
                  AppButton(
                    onPressed: () async {
                      await saveParkingSpot(position: position);
                      Get.back();
                      await refreshZones();
                    },
                    title: "Save Spot",
                    width: double.infinity,
                    height: 50.h,
                    cornerRadius: 15.r,
                    btnColor: AppColors.primary,
                    textColor: AppColors.white,
                  ),
              ],
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }

  List<MapSpot> convertPublicToMapSpots(List<PublicSpotData>? list) {
    if (list == null) return [];

    return list.map((spot) {
      return MapSpot(
        id: spot.id!.toInt(),
        latitude: spot.latitude!.toDouble(),
        longitude: spot.longitude!.toDouble(),
        locationName: spot.locationName,
        streetName: spot.streetName,
        note: spot.note,
        visibility: "public",
        isFavorite: false,
      );
    }).toList();
  }

  List<MapSpot> convertFavoritesToMapSpots(List<FavoriteSpotData>? list) {
    if (list == null) return [];

    return list.map((spot) {
      return MapSpot(
        id: spot.id!.toInt(),
        latitude: spot.latitude!.toDouble(),
        longitude: spot.longitude!.toDouble(),
        locationName: spot.locationName,
        streetName: spot.streetName,
        note: spot.note,
        visibility: spot.visibility ?? "private",
        isFavorite: true,
      );
    }).toList();
  }
}

class MapSpot {
  final int id;
  final double latitude;
  final double longitude;
  final String? locationName;
  final String? streetName;
  final String? note;
  final String visibility;
  final bool isFavorite;

  MapSpot({
    required this.id,
    required this.latitude,
    required this.longitude,
    this.locationName,
    this.streetName,
    this.note,
    required this.visibility,
    required this.isFavorite,
  });
}

class HeatZone {
  final String id;
  final LatLng center;
  final List<CommunityAlertsModel> alerts;
  final int score;
  final int alertCount;
  final DateTime lastUpdated;

  HeatZone({
    required this.id,
    required this.center,
    required this.alerts,
    required this.score,
    required this.alertCount,
    required this.lastUpdated,
  });

  /// Create circular polygon with 1.6 km radius
  List<LatLng> get polygon {
    const double radius = 1.6; // 1.6 km
    const int points = 36; // Number of points for smooth circle
    final List<LatLng> polygonPoints = [];

    // Convert km to degrees (approximate)
    // 1° latitude ≈ 111 km, 1° longitude ≈ 111 km * cos(latitude)
    final double latRadius = radius / 111.0;
    final double lngRadius = radius / (111.0 * cos(center.latitude * pi / 180));

    for (int i = 0; i < points; i++) {
      final double angle = 2 * pi * i / points;
      final double lat = center.latitude + latRadius * sin(angle);
      final double lng = center.longitude + lngRadius * cos(angle);
      polygonPoints.add(LatLng(lat, lng));
    }

    return polygonPoints;
  }

  String get colorCategory {
    if (score >= 15) return 'red';
    if (score >= 5) return 'yellow';
    return 'green';
  }

  /// Improved point-in-polygon check using ray casting algorithm
  bool containsPoint(LatLng point) {
    final List<LatLng> poly = polygon;
    int i,
        j = poly.length - 1;
    bool inside = false;

    for (i = 0; i < poly.length; i++) {
      if ((poly[i].longitude < point.longitude &&
          poly[j].longitude >= point.longitude) ||
          (poly[j].longitude < point.longitude &&
              poly[i].longitude >= point.longitude)) {
        if (poly[i].latitude +
            (point.longitude - poly[i].longitude) /
                (poly[j].longitude - poly[i].longitude) *
                (poly[j].latitude - poly[i].latitude) <
            point.latitude) {
          inside = !inside;
        }
      }
      j = i;
    }

    return inside;
  }

  /// Calculate distance between zone center and point in km
  double distanceTo(LatLng point) {
    const double earthRadius = 6371; // Earth's radius in km

    final double dLat = (point.latitude - center.latitude) * pi / 180;
    final double dLng = (point.longitude - center.longitude) * pi / 180;

    final double a =
        sin(dLat / 2) * sin(dLat / 2) +
            cos(center.latitude * pi / 180) *
                cos(point.latitude * pi / 180) *
                sin(dLng / 2) *
                sin(dLng / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }
}

// class HomeController extends GetxController {
//   final TextEditingController commentController = TextEditingController();
//   var currentIndex = 0.obs;
//   final List<String> towTypes = TowEvent.values.map((e) => e.label).toList();
//   RxString imagePath = Strings.attachFile.obs;
//   var selectedVehicle = Rxn<VehiclesListModel>();
//   var selectedType = Rxn<TowEvent>();
//   RxBool isTypeValid = true.obs;
//   RxBool isVehicleSelected = true.obs;
//   RxBool isLocationPicked = true.obs;
//   DashboardRepo? dashboardRepo;
//   RxBool isGetLocLoading = false.obs;
//   RxBool isHeatMapLoading = false.obs;
//
//   /// NOTE: Keep initial values 0.0 but ensure we don't call map with them.
//   RxDouble initialLat = (0.0).obs;
//   RxDouble initialLong = (0.0).obs;
//
//   RxList<VehiclesListModel> vehiclesList = <VehiclesListModel>[].obs;
//   RxList<CommunityAlertsModel> allAlertsList = <CommunityAlertsModel>[].obs;
//
//   ////////////Map Items////////////////
//   final Completer<GoogleMapController> mapController =
//       Completer<GoogleMapController>();
//   final Completer<GoogleMapController> mapController1 =
//       Completer<GoogleMapController>();
//
//   Rxn<LatLng> pickedLocation = Rxn<LatLng>(); // confirmed location
//   Rxn<LatLng> tempLocation = Rxn<LatLng>(); // temporary preview marker
//   RxString pickedAddress = "Tap on map to get location".obs;
//   RxString showPickedAddressOnMap = "Tap on map to get location address".obs;
//
//   /// Preview marker only
//   // void previewMarker(LatLng latLng) {
//   //   tempLocation.value = latLng;
//   // }
//
//   /// Preview marker only (with reverse geocoding)
//   void previewMarker(LatLng latLng) async {
//     tempLocation.value = latLng;
//     showPickedAddressOnMap.value = "Fetching address...";
//
//     try {
//       List<Placemark> placemarks = await placemarkFromCoordinates(
//         latLng.latitude,
//         latLng.longitude,
//       );
//       if (placemarks.isNotEmpty) {
//         final p = placemarks.first;
//         showPickedAddressOnMap.value =
//             "${p.street ?? ''}, ${p.locality ?? ''}, ${p.administrativeArea ?? ''}, ${p.country ?? ''}";
//       } else {
//         showPickedAddressOnMap.value = "No address found";
//       }
//     } catch (e) {
//       showPickedAddressOnMap.value = "Failed to get address";
//     }
//   }
//
//   ////////////////////////////////////
//
//   @override
//   void onInit() {
//     dashboardRepo = DashboardRepo();
//     super.onInit();
//   }
//
//   /// First-call helper — ensures we have a location before doing heavy work.
//   Future<void> firstApiCall() async {
//     await _ensureLocationAvailable(timeout: const Duration(seconds: 8));
//     await refreshZones();
//   }
//
//   /// ---------------- COMMUNITY ALERTS ----------------
//   Future<void> getCommunityAlertList() async {
//     try {
//       // Do not clear earlier list until successful fetch to avoid UI flicker
//       // But show loading state
//       // isHeatMapLoading.value = true;
//
//       // Ensure we have a valid location (try quickly)
//       await _ensureLocationAvailable(timeout: const Duration(seconds: 6));
//
//       // If still zero, call API without coords (or you may decide to bail)
//       final lat = initialLat.value;
//       final lng = initialLong.value;
//
//       final result = await dashboardRepo?.getCommunityAlertList(
//         latitude: lat,
//         longitude: lng,
//       );
//
//       if (result != null) {
//         // Defensive: ensure parsed alerts are valid
//         final fetched = result.alerts ?? [];
//         allAlertsList.value = fetched;
//       }
//     } catch (e) {
//       Log.d("getCommunityAlertList - Home Controller", e.toString());
//     }
//   }
//
//   void resetDialogData() {
//     isTypeValid.value = true;
//     isVehicleSelected.value = true;
//     isLocationPicked.value = true;
//     commentController.clear();
//     pickedLocation.value = null;
//     selectedVehicle = Rxn<VehiclesListModel>();
//     selectedType = Rxn<TowEvent>();
//     imagePath.value = Strings.attachFile;
//   }
//
//   /// Confirm and set marker
//   Future<void> setMarker() async {
//     if (tempLocation.value == null) return;
//
//     pickedLocation.value = tempLocation.value;
//     try {
//       pickedAddress.value = showPickedAddressOnMap.value;
//       // List<Placemark> placemarks = await placemarkFromCoordinates(
//       //   tempLocation.value!.latitude,
//       //   tempLocation.value!.longitude,
//       // );
//       // if (placemarks.isNotEmpty) {
//       //   final p = placemarks.first;
//       //   pickedAddress.value =
//       //       "${p.street ?? ''}, ${p.locality ?? ''}, ${p.administrativeArea ?? ''}, ${p.country ?? ''}";
//       // }
//     } catch (e) {
//       pickedAddress.value = "No address found";
//     }
//   }
//
//   Future<void> navigateToPickLoc() async {
//     tempLocation.value = null;
//     isGetLocLoading.value = true;
//
//     LocationModel? pos;
//
//     if (pickedLocation.value != null) {
//       pos = LocationModel(
//         latitude: pickedLocation.value!.latitude,
//         longitude: pickedLocation.value!.longitude,
//       );
//       // pre-fill preview marker
//       tempLocation.value = pickedLocation.value;
//     } else if (initialLat.value == 0.0 || initialLong.value == 0.0) {
//       // Try to get a single current location if initial is zero
//       final loc = await Helper.getCurrentLocation();
//       if (loc != null) {
//         pos = loc;
//       } else {
//         // fallback to some sensible default (e.g., center of city) if you want.
//         pos = LocationModel(latitude: 0.0, longitude: 0.0);
//       }
//     } else {
//       pos = LocationModel(
//         latitude: initialLat.value,
//         longitude: initialLong.value,
//       );
//     }
//
//     Get.to(
//       () => MapPickerScreen(
//         initialCameraPos: CameraPosition(
//           target: LatLng(pos!.latitude!, pos.longitude!),
//           zoom: 12,
//         ),
//       ),
//     );
//
//     isGetLocLoading.value = false;
//   }
//
//   Future<List<VehiclesListModel>> getVehicleList() async {
//     try {
//       vehiclesList.value = [];
//       final result = await dashboardRepo?.getMyVehicleList();
//       if (result != null) {
//         vehiclesList.value = result.vehicles ?? [];
//       }
//     } catch (e) {
//       Log.d("getVehicleList - ProfileController", e.toString());
//     }
//     return vehiclesList;
//   }
//
//   Future<void> reportTow() async {
//     try {
//       // Reset all validations to true
//       isTypeValid.value = true;
//       isLocationPicked.value = true;
//
//       if (pickedLocation.value == null ||
//           pickedLocation.value?.latitude == null ||
//           pickedLocation.value?.longitude == null) {
//         isLocationPicked.value = false;
//       }
//       if (selectedType.value == null) {
//         isTypeValid.value = false;
//       }
//
//       if (!isTypeValid.value || !isLocationPicked.value) {
//         return ToastAndDialog.showCustomSnackBar("Please select all fields");
//       }
//
//       ToastAndDialog.progressIndicator();
//       ReportTowReqModel reportTowReqModel = ReportTowReqModel();
//       if (imagePath.value != Strings.attachFile) {
//         reportTowReqModel.image = imagePath.value;
//       }
//       if (pickedLocation.value != null &&
//           pickedLocation.value?.latitude != null &&
//           pickedLocation.value?.longitude != null) {
//         reportTowReqModel.latitude = pickedLocation.value?.latitude.toString();
//         reportTowReqModel.longitude =
//             pickedLocation.value?.longitude.toString();
//         reportTowReqModel.location = pickedAddress.value;
//       }
//       reportTowReqModel.date = DateFormat("yyyy-MM-dd").format(DateTime.now());
//       if (selectedType.value != null) {
//         reportTowReqModel.alertType = selectedType.value?.name;
//       }
//       reportTowReqModel.comments = commentController.text.trim();
//       reportTowReqModel.vehicleId = selectedVehicle.value?.id;
//       final result = await dashboardRepo?.reportTowApi(
//         model: reportTowReqModel,
//       );
//       if (Get.isDialogOpen ?? false) {
//         Get.close(2);
//       }
//       if (result != null) {
//         ToastAndDialog.showCustomSnackBar(result.message!);
//       }
//     } catch (e) {
//       if (Get.isDialogOpen ?? false) {
//         Get.back();
//       }
//       if (e is ClientException) {
//         ToastAndDialog.showCustomSnackBar(e.message, title: "Error");
//       } else {
//         ToastAndDialog.showCustomSnackBar(e.toString(), title: "Error");
//       }
//       Log.d("reportTow - DashboardController", e.toString());
//     }
//   }
//
//   Future<void> pickImageFromSource(ImageSource source) async {
//     try {
//       // Permission permission;
//       // String permissionMessage;
//       //
//       // if (source == ImageSource.camera) {
//       //   permission = Permission.camera;
//       //   permissionMessage = ToastMsg.allowCameraAccess;
//       // } else {
//       //   permission = Permission.photos;
//       //   permissionMessage = ToastMsg.allowGalleryAccess;
//       // }
//
//       // final status = await Helper.requestPermission(
//       //   permission,
//       //   message: permissionMessage,
//       // );
//       // if (!status.isGranted) return;
//
//       final picked = await ImagePicker().pickImage(
//         source: source,
//         imageQuality: 70,
//       );
//
//       if (picked != null) {
//         final file = await Helper.compressMedia(picked);
//         imagePath.value = file!.path;
//       }
//     } catch (e) {
//       if (Get.isDialogOpen == true) {
//         Get.back();
//       }
//       ToastAndDialog.errorDialog(e);
//     }
//   }
//
//   ///<<<<<<<<<<<<<::::::::::::::::::::::::::::::::HEAT MAP WIDGET::::::::::::::::::::::::::::::::::::::::>>>>>>>>>>>>>>>///
//
//   RxBool isLocServiceEnabled = true.obs;
//   RxBool isLocPermissionGranted = true.obs;
//
//   final heatMapControllerCompleter = Completer<GoogleMapController>();
//
//   final polygons = <Polygon>{}.obs;
//   final zones = <HeatZone>[].obs;
//   HeatZone? _lastAlertedZone;
//   final currentMarker = Rxn<LatLng>();
//   final isCheckingLocation = false.obs;
//
//   Timer? _refreshTimer;
//   StreamSubscription<Position>? _positionSub;
//
//   static const refreshInterval = Duration(minutes: 30);
//
//   // these will be assigned from widget (not constructor)
//   // Future<List<CommunityAlertsModel>> Function()? onRefreshZones;
//   bool smartAlertsEnabled = true;
//
//   @override
//   void onClose() {
//     _refreshTimer?.cancel();
//     _positionSub?.cancel();
//     super.onClose();
//   }
//
//   void buildPolygons() {
//     final set = <Polygon>{};
//     for (final zone in zones) {
//       final color = _colorFromCategory(
//         zone.colorCategory,
//       ).withValues(alpha: 0.45);
//       set.add(
//         Polygon(
//           polygonId: PolygonId(zone.id),
//           points: zone.polygon,
//           fillColor: color,
//           strokeColor: _colorFromCategory(zone.colorCategory),
//           strokeWidth: 2,
//           consumeTapEvents: true,
//           onTap: () => _onZoneTapped(zone),
//         ),
//       );
//     }
//     polygons.value = set;
//   }
//
//   Color _colorFromCategory(String cat) {
//     switch (cat) {
//       case 'red':
//         return Colors.red;
//       case 'yellow':
//         return Colors.orange;
//       default:
//         return Colors.green;
//     }
//   }
//
//   void _onZoneTapped(HeatZone zone) {
//     Get.bottomSheet(_zoneDetailsSheet(zone));
//   }
//
//   Widget _zoneDetailsSheet(HeatZone zone) {
//     final formatter = DateFormat.yMMMd().add_jm();
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: const BoxDecoration(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
//         color: Colors.white,
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 12,
//                 height: 12,
//                 color: _colorFromCategory(zone.colorCategory),
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 '${zone.colorCategory.toUpperCase()} • ${zone.score} pts',
//                 style: const TextStyle(fontWeight: AppTypography.bold),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           Text('${zone.alertCount} alerts reported recently'),
//           const SizedBox(height: 4),
//           Text(
//             'Last updated: ${formatter.format(zone.lastUpdated)}',
//             style: const TextStyle(fontSize: 12, color: Colors.black54),
//           ),
//         ],
//       ),
//     );
//   }
//
//   /// ---------------- LOCATION WATCH ----------------
//   Future<void> _startLocationWatch() async {
//     // ensure we don't register duplicate streams
//     _positionSub?.cancel();
//
//     final posStream = await Helper.getCurrentLocationStream();
//     if (posStream == null) {
//       // fallback: get single shot location
//       final loc = await Helper.getCurrentLocation();
//       if (loc != null) {
//         initialLat.value = loc.latitude!;
//         initialLong.value = loc.longitude!;
//         final newPoint = LatLng(initialLat.value, initialLong.value);
//         currentMarker.value = newPoint;
//         // animate map if ready
//         // animateTo(newPoint);
//       }
//       return;
//     }
//
//     // slight delay to avoid subscribe storms
//     await 2.seconds.delay();
//
//     _positionSub = posStream.listen((pos) {
//       if (pos == null) return;
//       initialLat.value = pos.latitude;
//       initialLong.value = pos.longitude;
//       Log.i(
//         ":::::Current Location:::::",
//         "${initialLat.value}, ${initialLong.value}",
//       );
//       final newPoint = LatLng(initialLat.value, initialLong.value);
//       animateMarker(newPoint);
//
//       // animate camera once map is ready
//       // animateTo(newPoint);
//
//       if (smartAlertsEnabled) {
//         _onLocationUpdate(newPoint);
//       }
//     });
//   }
//
//   LatLng? oldPosition;
//
//   Future<void> animateMarker(LatLng newPosition) async {
//     if (oldPosition == null) {
//       oldPosition = newPosition;
//       currentMarker.value = newPosition;
//       return;
//     }
//
//     final startLat = oldPosition!.latitude;
//     final startLng = oldPosition!.longitude;
//     final endLat = newPosition.latitude;
//     final endLng = newPosition.longitude;
//
//     const duration = Duration(seconds: 1);
//     final tick = 20; // 20 fps
//     final step = duration.inMilliseconds ~/ tick;
//     int elapsed = 0;
//
//     Timer.periodic(Duration(milliseconds: step), (timer) {
//       elapsed += step;
//       final t = (elapsed / duration.inMilliseconds).clamp(0.0, 1.0);
//
//       final lat = startLat + (endLat - startLat) * t;
//       final lng = startLng + (endLng - startLng) * t;
//
//       currentMarker.value = LatLng(lat, lng);
//
//       if (t >= 1.0) {
//         timer.cancel();
//         oldPosition = newPosition;
//       }
//     });
//   }
//
//   Future<void> animateTo(LatLng pos) async {
//     // If map controller is not completed, try to wait a short while then return
//     if (!heatMapControllerCompleter.isCompleted) return;
//     try {
//       final controller = await heatMapControllerCompleter.future;
//       controller.animateCamera(CameraUpdate.newLatLng(pos));
//     } catch (e) {
//       Log.d("animateTo", e.toString());
//     }
//   }
//
//   // void _onLocationUpdate(LatLng point) {
//   //   if (isCheckingLocation.value) return;
//   //   isCheckingLocation.value = true;
//   //   try {
//   //     for (final zone in zones) {
//   //       if (zone.score >= 15 && zone.containsPoint(point)) {
//   //         _showImmediateAlert(zone);
//   //         break;
//   //       }
//   //     }
//   //   } finally {
//   //     Future.delayed(
//   //       const Duration(seconds: 3),
//   //       () => isCheckingLocation.value = false,
//   //     );
//   //   }
//   // }
//
//   void _onLocationUpdate(LatLng point) {
//     if (isCheckingLocation.value) return;
//     isCheckingLocation.value = true;
//
//     try {
//       for (final zone in zones) {
//         if (zone.score >= 15 && zone.containsPoint(point)) {
//           // ✅ only alert if it's a different zone
//           if (_lastAlertedZone == null || _lastAlertedZone!.id != zone.id) {
//             _showImmediateAlert(zone);
//             _lastAlertedZone = zone;
//           }
//           break;
//         }
//       }
//
//       // ✅ reset when user leaves all red zones
//       final insideAnyZone = zones.any(
//         (z) => z.score >= 15 && z.containsPoint(point),
//       );
//       if (!insideAnyZone) {
//         _lastAlertedZone = null;
//       }
//     } finally {
//       Future.delayed(
//         const Duration(seconds: 3),
//         () => isCheckingLocation.value = false,
//       );
//     }
//   }
//
//   void _showImmediateAlert(HeatZone zone) {
//     if (Get.isDialogOpen ?? false) return;
//     Get.dialog(
//       AlertDialog(
//         title: const Text('⚠️ High towing risk'),
//         backgroundColor: AppColors.white,
//         surfaceTintColor: AppColors.white,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(10.r),
//         ),
//         content: Text('${zone.alertCount} alerts recently. Park with caution.'),
//         actions: [
//           TextButton(onPressed: () => Get.back(), child: const Text('Dismiss')),
//         ],
//       ),
//     );
//   }
//
//   /// ---------------- REFRESH ZONES ----------------
//   Future<void> refreshZones() async {
//     try {
//       isHeatMapLoading.value = true;
//       isLocServiceEnabled.value = await Geolocator.isLocationServiceEnabled();
//       LocationPermission locPermission = await Geolocator.checkPermission();
//       isLocPermissionGranted.value =
//           locPermission == LocationPermission.always ||
//           locPermission == LocationPermission.whileInUse;
//
//       // cancel and restart timer if requested
//       _refreshTimer?.cancel();
//       _refreshTimer = Timer.periodic(refreshInterval, (_) => refreshZones());
//
//       // Always fetch new alerts from API (make sure location is available)
//       await getCommunityAlertList();
//
//       // Build clusters & polygons defensively
//       zones.assignAll(clusterAlerts(allAlertsList));
//       buildPolygons();
//     } catch (e) {
//       debugPrint("❌ Failed to refresh zones: $e");
//     } finally {
//       isHeatMapLoading.value = false;
//     }
//   }
//
//   List<HeatZone> clusterAlerts(List<CommunityAlertsModel> alerts) {
//     const double gridSize = 0.02; // ≈ 2km grouping
//     final Map<String, List<CommunityAlertsModel>> buckets = {};
//
//     for (final alert in alerts) {
//       // defensive parsing - many APIs return lat/lng as strings
//       final latStr = alert.latitude;
//       final lngStr = alert.longitude;
//       if (latStr == null || lngStr == null) continue;
//       double? lat;
//       double? lng;
//       try {
//         lat = double.parse(latStr);
//         lng = double.parse(lngStr);
//       } catch (_) {
//         continue;
//       }
//
//       // skip invalid coordinates
//       if (lat == 0.0 && lng == 0.0) continue;
//
//       final latKey = (lat / gridSize).floor();
//       final lngKey = (lng / gridSize).floor();
//       final key = '$latKey:$lngKey';
//
//       buckets.putIfAbsent(key, () => []).add(alert);
//     }
//
//     final clusters = <HeatZone>[];
//     buckets.forEach((key, list) {
//       final avgLat =
//           list.map((e) => double.parse(e.latitude!)).reduce((a, b) => a + b) /
//           list.length;
//       final avgLng =
//           list.map((e) => double.parse(e.longitude!)).reduce((a, b) => a + b) /
//           list.length;
//
//       final score = list.length;
//       final alertCount = list.length;
//       final lastUpdated = list
//           .map((e) => DateTime.tryParse(e.createdAt ?? '') ?? DateTime.now())
//           .reduce((a, b) => a.isAfter(b) ? a : b);
//
//       clusters.add(
//         HeatZone(
//           id: key,
//           center: LatLng(avgLat, avgLng),
//           alerts: list,
//           score: score,
//           alertCount: alertCount,
//           lastUpdated: lastUpdated,
//         ),
//       );
//     });
//
//     return clusters;
//   }
//
//   /// Ensure we have a valid location if possible. If we can't get a live stream,
//   /// try single-shot. This prevents calling APIs with 0,0.
//   Future<void> _ensureLocationAvailable({
//     Duration timeout = const Duration(seconds: 6),
//   }) async {
//     if (initialLat.value != 0.0 && initialLong.value != 0.0) return;
//
//     // Try to get a single-shot location first
//     try {
//       final single = await Helper.getCurrentLocation();
//       if (single != null &&
//           single.latitude != null &&
//           single.longitude != null) {
//         initialLat.value = single.latitude!;
//         initialLong.value = single.longitude!;
//         final newPoint = LatLng(initialLat.value, initialLong.value);
//         currentMarker.value = newPoint;
//         // animate map if ready
//         // animateTo(newPoint);
//         // also start watch for continuous updates
//         _startLocationWatch();
//         return;
//       }
//     } catch (_) {
//       // ignore
//     }
//
//     // If not obtained, start watch and wait for first event up to timeout
//     try {
//       await _startLocationWatch(); // this registers the stream
//       final completer = Completer<void>();
//       final sub = _positionSub;
//       final timer = Timer(timeout, () {
//         if (!completer.isCompleted) completer.complete();
//       });
//
//       // If subscription already has value via listen, we should return quickly.
//       // Wait until initialLat/Long updated or timeout.
//       void check() {
//         if (initialLat.value != 0.0 && initialLong.value != 0.0) {
//           if (!completer.isCompleted) completer.complete();
//         }
//       }
//
//       // poll small interval to detect update
//       final poll = Timer.periodic(const Duration(milliseconds: 200), (_) {
//         check();
//         // if (initialLat.value != 0.0 && initialLong.value != 0.0) {
//         //   poll.cancel();
//         // }
//       });
//
//       await completer.future;
//       timer.cancel();
//       poll.cancel();
//       sub; // avoid analyzer unused
//     } catch (_) {
//       // ignore - if still not available we'll proceed with zeros but avoid calling API earlier
//     }
//   }
// }
//
// class HeatZone {
//   final String id;
//   final LatLng center;
//   final List<CommunityAlertsModel> alerts;
//   final int score;
//   final int alertCount;
//   final DateTime lastUpdated;
//
//   HeatZone({
//     required this.id,
//     required this.center,
//     required this.alerts,
//     required this.score,
//     required this.alertCount,
//     required this.lastUpdated,
//   });
//
//   /// Build square polygon box around cluster
//   List<LatLng> get polygon {
//     const double boxSize = 0.01; // ≈ 1km
//     return [
//       LatLng(center.latitude - boxSize, center.longitude - boxSize),
//       LatLng(center.latitude - boxSize, center.longitude + boxSize),
//       LatLng(center.latitude + boxSize, center.longitude + boxSize),
//       LatLng(center.latitude + boxSize, center.longitude - boxSize),
//     ];
//   }
//
//   String get colorCategory {
//     if (score >= 10) return 'red';
//     if (score >= 5) return 'yellow';
//     return 'green';
//   }
//
//   bool containsPoint(LatLng p) {
//     const double boxSize = 0.01;
//     return p.latitude >= center.latitude - boxSize &&
//         p.latitude <= center.latitude + boxSize &&
//         p.longitude >= center.longitude - boxSize &&
//         p.longitude <= center.longitude + boxSize;
//   }
// }
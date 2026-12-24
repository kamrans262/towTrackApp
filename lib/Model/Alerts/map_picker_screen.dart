import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:towtrackwhiz/Controller/Dashboard/home_controller.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_button.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';

class MapPickerScreen extends StatefulWidget {
  final CameraPosition? initialCameraPos;

  const MapPickerScreen({this.initialCameraPos, super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  static const _googleMapsApiKey =
      'AIzaSyACK8pAU_lTs9qnMVD7UgH2xVNeS7A2AZs';

  final HomeController controller = Get.find<HomeController>();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  Timer? _searchDebounce;
  bool _isSearchOpen = false;
  bool _isSearching = false;
  List<Map<String, String>> _suggestions = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = widget.initialCameraPos?.target;
      if (target != null && target.latitude != 0 && target.longitude != 0) {
        controller.previewMarker(target);
      }
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return BaseScaffold(
      bodyPadding: EdgeInsets.zero,
      body: Obx(() {
        if (controller.isGetLocLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: GoogleMap(
                initialCameraPosition:
                    widget.initialCameraPos ??
                    const CameraPosition(
                      target: LatLng(31.5204, 74.3587),
                      zoom: 12,
                    ),
                onMapCreated: (mapCtrl) {
                  if (!controller.mapController1.isCompleted) {
                    controller.mapController1.complete(mapCtrl);
                  }
                  if (widget.initialCameraPos != null) {
                    mapCtrl.animateCamera(
                      CameraUpdate.newCameraPosition(widget.initialCameraPos!),
                    );
                  }
                },
                markers: {
                  if (controller.tempLocation.value != null)
                    Marker(
                      markerId: const MarkerId("preview"),
                      position: controller.tempLocation.value!,
                    ),
                  if (controller.pickedLocation.value != null)
                    Marker(
                      markerId: const MarkerId("picked"),
                      position: controller.pickedLocation.value!,
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        BitmapDescriptor.hueOrange,
                      ),
                    ),
                },
                onTap: controller.previewMarker,
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                zoomControlsEnabled: false,
                compassEnabled: false,
              ),
            ),
            Positioned(
              top: topInset + 12.h,
              left: 16.w,
              right: 16.w,
              child: _buildHeader(),
            ),
            if (_isSearchOpen && _suggestions.isNotEmpty)
              Positioned(
                top: topInset + 78.h,
                left: 16.w,
                right: 16.w,
                child: _buildSuggestions(),
              ),
            if (controller.tempLocation.value != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildSelectedLocationCard(context),
              ),
          ],
        );
      }),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 58.h,
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(30.r),
        border: Border.all(color: const Color(0xFFE4ECEB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x260C5157),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 42.w,
            height: 42.w,
            child: IconButton(
              onPressed: () => Get.back(),
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.black,
                size: 21.sp,
              ),
              tooltip: "Back",
            ),
          ),
          Expanded(
            child: _isSearchOpen
                ? TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    autofocus: true,
                    onChanged: _onSearchChanged,
                    textInputAction: TextInputAction.search,
                    style: TextStyle(
                      color: const Color(0xFF102C3E),
                      fontSize: AppTypography.cardTitleSize.sp,
                    ),
                    decoration: InputDecoration(
                      hintText: "Search a location",
                      hintStyle: TextStyle(
                        color: AppColors.hintColor,
                        fontSize: AppTypography.cardTitleSize.sp,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  )
                : Text(
                    "Pick Location",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.black,
                      fontSize: AppTypography.sectionTitleSize.sp,
                      fontWeight: AppTypography.bold,
                      letterSpacing: -0.2,
                    ),
                  ),
          ),
          SizedBox(
            width: 42.w,
            height: 42.w,
            child: _isSearchOpen
                ? IconButton(
                    onPressed: _closeSearch,
                    padding: EdgeInsets.zero,
                    icon: _isSearching
                        ? SizedBox(
                            width: 18.w,
                            height: 18.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          )
                        : Icon(
                            Icons.close_rounded,
                            color: AppColors.black,
                            size: 22.sp,
                          ),
                    tooltip: "Close search",
                  )
                : IconButton(
                    onPressed: _openSearch,
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.search_rounded,
                      color: AppColors.black,
                      size: 22.sp,
                    ),
                    tooltip: "Search location",
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18.r),
      elevation: 5,
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: 260.h),
        child: ListView.separated(
          shrinkWrap: true,
          padding: EdgeInsets.symmetric(vertical: 6.h),
          itemCount: _suggestions.length,
          separatorBuilder: (_, __) => Divider(
            height: 1,
            indent: 50.w,
            endIndent: 14.w,
            color: const Color(0xFFE8EEEE),
          ),
          itemBuilder: (context, index) {
            final suggestion = _suggestions[index];
            return ListTile(
              dense: true,
              leading: Icon(
                Icons.location_on_outlined,
                color: AppColors.primary,
                size: 21.sp,
              ),
              title: Text(
                suggestion["description"] ?? "",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: const Color(0xFF102C3E),
                  fontSize: AppTypography.bodySize.sp,
                  fontWeight: AppTypography.semibold,
                ),
              ),
              onTap: () => _selectSuggestion(suggestion),
            );
          },
        ),
      ),
    );
  }

  void _openSearch() {
    setState(() => _isSearchOpen = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocusNode.requestFocus();
    });
  }

  void _closeSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _isSearchOpen = false;
      _isSearching = false;
      _suggestions = [];
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    if (value.trim().length < 2) {
      setState(() {
        _isSearching = false;
        _suggestions = [];
      });
      return;
    }

    _searchDebounce = Timer(
      const Duration(milliseconds: 350),
      () => _searchPlaces(value.trim()),
    );
  }

  Future<void> _searchPlaces(String query) async {
    if (!mounted) return;
    setState(() => _isSearching = true);

    try {
      final uri = Uri.https(
        "maps.googleapis.com",
        "/maps/api/place/autocomplete/json",
        {
          "input": query,
          "key": _googleMapsApiKey,
          "language": "en",
        },
      );
      final response = await http.get(uri);
      if (response.statusCode != 200) return;

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final predictions = body["predictions"] as List<dynamic>? ?? [];
      if (!mounted) return;
      setState(() {
        _suggestions = predictions
            .map(
              (item) => <String, String>{
                "description": item["description"]?.toString() ?? "",
                "placeId": item["place_id"]?.toString() ?? "",
              },
            )
            .where((item) => item["description"]!.isNotEmpty)
            .toList();
      });
    } catch (_) {
      if (mounted) setState(() => _suggestions = []);
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _selectSuggestion(Map<String, String> suggestion) async {
    final placeId = suggestion["placeId"];
    if (placeId == null || placeId.isEmpty) return;

    setState(() => _isSearching = true);
    try {
      final uri = Uri.https(
        "maps.googleapis.com",
        "/maps/api/place/details/json",
        {
          "place_id": placeId,
          "fields": "geometry,formatted_address",
          "key": _googleMapsApiKey,
        },
      );
      final response = await http.get(uri);
      if (response.statusCode != 200) return;

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final result = body["result"] as Map<String, dynamic>?;
      final geometry = result?["geometry"] as Map<String, dynamic>?;
      final location = geometry?["location"] as Map<String, dynamic>?;
      final lat = (location?["lat"] as num?)?.toDouble();
      final lng = (location?["lng"] as num?)?.toDouble();
      if (lat == null || lng == null) return;

      final target = LatLng(lat, lng);
      controller.tempLocation.value = target;
      controller.showPickedAddressOnMap.value =
          result?["formatted_address"]?.toString() ??
          suggestion["description"] ??
          "Selected location";

      if (controller.mapController1.isCompleted) {
        final mapController = await controller.mapController1.future;
        await mapController.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: target, zoom: 16),
          ),
        );
      }

      _searchController.text = suggestion["description"] ?? "";
      _searchFocusNode.unfocus();
      if (!mounted) return;
      setState(() {
        _isSearchOpen = false;
        _suggestions = [];
      });
    } catch (_) {
      // Keep the map and current selection usable if Places is unavailable.
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Widget _buildSelectedLocationCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20.w,
        12.h,
        20.w,
        MediaQuery.paddingOf(context).bottom + 12.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 42.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFFD4DEDE),
                borderRadius: BorderRadius.circular(99.r),
              ),
            ),
          ),
          SizedBox(height: 14.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58.w,
                height: 58.w,
                decoration: BoxDecoration(
                  color: AppColors.lightPrimary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_on_rounded,
                  color: AppColors.primary,
                  size: 31.sp,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Selected location",
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: AppTypography.bodySize.sp,
                        fontWeight: AppTypography.medium,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      controller.showPickedAddressOnMap.value,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFF102C3E),
                        fontSize: AppTypography.cardTitleSize.sp,
                        height: 1.22,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          AppButton(
            onPressed: () async {
              await controller.setMarker();
              Get.back();
            },
            title: "Set Location",
            width: double.infinity,
            height: 48.h,
            cornerRadius: 24.r,
            btnColor: AppColors.primary,
            textColor: AppColors.white,
            fontSize: AppTypography.cardTitleSize.sp,
          ),
        ],
      ),
    );
  }
}

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:towtrackwhiz/Controller/Auth/auth_controller.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_button.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/common_app_bar.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Repository/dashboard_repo.dart';
import 'package:towtrackwhiz/Core/Theme/app_typography.dart';
import 'package:towtrackwhiz/Core/Notify/notification_service.dart';

class CanIParkHereScreen extends StatefulWidget {
  const CanIParkHereScreen({super.key});
  @override
  State<CanIParkHereScreen> createState() => _CanIParkHereScreenState();
}

class _CanIParkHereScreenState extends State<CanIParkHereScreen> {
  final _picker = ImagePicker();
  final _repo = DashboardRepo();
  final _city = TextEditingController();
  final _followUp = TextEditingController();
  int? _feedback;
  final List<XFile> _photos = [];
  int? _stayMinutes = 120;
  bool _loading = false;
  bool _feedbackLoading = false;
  int? _feedbackSubmittingValue;
  DateTime? _parkingReminderAt;
  int? _parkingReminderNotificationId;
  String? _error;
  Map<String, dynamic>? _result;
  GoogleMapController? _mapController;
  LatLng _mapCenter = const LatLng(0, 0);
  String _mapCityLabel = 'Choose city';
  Timer? _citySearchTimer;
  int _citySearchRevision = 0;
  int _reverseGeocodeRevision = 0;
  bool _isCitySearchLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCity();
  }

  Future<void> _loadCity() async {
    String? cityName;
    LatLng? location;

    try {
      if (await Geolocator.isLocationServiceEnabled()) {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission != LocationPermission.denied &&
            permission != LocationPermission.deniedForever) {
          final position = await Geolocator.getCurrentPosition();
          location = LatLng(position.latitude, position.longitude);
          final places = await placemarkFromCoordinates(
            position.latitude,
            position.longitude,
          );
          final place = places.isEmpty
              ? null
              : (places.first.locality ?? places.first.subAdministrativeArea);
          if (place != null && place.trim().isNotEmpty) {
            cityName = place.trim();
          }
        }
      }
    } catch (_) {
      // Try the signed-in user's saved location below.
    }

    if (location == null && Get.isRegistered<AuthController>()) {
      final user = Get.find<AuthController>().authInfo?.user;
      final savedLocation = [
        user?.location?.toString() ?? '',
        user?.streetAddress?.toString() ?? '',
      ].map((value) => value.trim()).firstWhere(
            (value) => value.isNotEmpty,
            orElse: () => '',
          );
      if (savedLocation.isNotEmpty) {
        try {
          final matches = await locationFromAddress(savedLocation);
          if (matches.isNotEmpty) {
            location = LatLng(matches.first.latitude, matches.first.longitude);
            cityName = savedLocation;
          }
        } catch (_) {
          // The user can still enter a city manually.
        }
      }
    }

    if (!mounted) return;
    if (location == null) {
      setState(() {
        _mapCityLabel = 'Choose city';
        _error = 'Could not detect your location. Enter a city or tap the map.';
      });
      return;
    }

    setState(() {
      _mapCenter = location!;
      if (cityName != null && cityName!.isNotEmpty) {
        _mapCityLabel = cityName!;
        if (_city.text.isEmpty) _city.text = cityName!;
      }
      _error = null;
    });
    await _mapController?.animateCamera(
      CameraUpdate.newLatLng(_mapCenter),
    );
  }

  Future<void> _selectMapLocation(LatLng location) async {
    _citySearchTimer?.cancel();
    _citySearchRevision++;
    if (_isCitySearchLoading) {
      setState(() => _isCitySearchLoading = false);
    }
    _mapCenter = location;
    await _mapController?.animateCamera(CameraUpdate.newLatLng(location));
    await _updateCityFromMap();
  }

  Future<void> _moveMapToCity(String city, {int? revision}) async {
    final query = city.trim();
    if (query.length < 2) return;
    final requestRevision = revision ?? ++_citySearchRevision;
    if (mounted) setState(() => _isCitySearchLoading = true);
    try {
      final matches = await locationFromAddress(query);
      if (!mounted || requestRevision != _citySearchRevision) return;
      if (matches.isEmpty) {
        setState(() => _error = 'Could not find that city. Try another name.');
        return;
      }
      final location = LatLng(matches.first.latitude, matches.first.longitude);
      _mapCenter = location;
      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(location, 13),
      );
    } catch (_) {
      if (mounted && requestRevision == _citySearchRevision) {
        setState(() => _error = 'Could not find that city. Try another name.');
      }
    } finally {
      if (mounted && requestRevision == _citySearchRevision) {
        setState(() => _isCitySearchLoading = false);
      }
    }
  }

  Future<void> _updateCityFromMap() async {
    final revision = ++_reverseGeocodeRevision;
    final center = _mapCenter;
    try {
      final places = await placemarkFromCoordinates(
        center.latitude,
        center.longitude,
      );
      if (!mounted || places.isEmpty || revision != _reverseGeocodeRevision) {
        return;
      }
      final place = places.first.locality ??
          places.first.subAdministrativeArea ??
          places.first.administrativeArea;
      if (place == null || place.trim().isEmpty) return;
      setState(() {
        _mapCityLabel = place.trim();
        _city.text = place.trim();
        _error = null;
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _city.dispose();
    _followUp.dispose();
    _citySearchTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _addPhoto(ImageSource source) async {
    try {
      if (source == ImageSource.gallery) {
        final picked = await _picker.pickMultiImage(imageQuality: 80);
        if (picked.isNotEmpty) {
          setState(() => _photos.addAll(picked.take(3 - _photos.length)));
        }
      } else if (_photos.length < 3) {
        final picked = await _picker.pickImage(source: source, imageQuality: 80);
        if (picked != null) setState(() => _photos.add(picked));
      }
    } catch (_) {
      setState(() => _error = 'Could not open photos. Please try again.');
    }
  }

  Future<void> _check({bool isFollowUp = false}) async {
    final previousResult = isFollowUp ? _result : null;
    FocusScope.of(context).unfocus();
    if (_photos.isEmpty) {
      setState(() => _error = 'Add at least one clear photo of the parking signs.');
      return;
    }
    if (_city.text.trim().isEmpty) {
      setState(() => _error = 'Enter the city to include local context.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      if (!isFollowUp) {
        _result = null;
        _feedback = null;
      }
    });
    try {
      final response = await _repo.checkParkingSigns(
        fields: {
          'city': _city.text.trim(),
          'observed_at': DateFormat('EEEE, MMMM d, yyyy h:mm a Z').format(DateTime.now()),
          'stay_minutes': _stayMinutes,
          'question': _followUp.text.trim().isEmpty ? null : _followUp.text.trim(),
        },
        filePaths: {for (var i = 0; i < _photos.length; i++) 'images[$i]': _photos[i].path},
      );
      if (mounted) {
        var receivedResult = false;
        setState(() {
          final data = response?['data'];
          if (data is Map) {
            _feedback = null;
            _result = Map<String, dynamic>.from(data);
            receivedResult = true;
          } else if (!isFollowUp) {
            _result = null;
            _feedback = null;
          }
          final requestId = response?['request_id']?.toString();
          if (_result != null && requestId != null && receivedResult) {
            _result!['request_id'] = requestId;
          }
          if (_result == null || !receivedResult) {
            _error = 'Could not confirm the sign rules. Please try again.';
          }
        });
        if (receivedResult && _result != null) {
          await _showResultPopup();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e is http.ClientException
              ? e.message
              : 'Could not check these signs right now. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        if (isFollowUp && previousResult != null && _error != null) {
          await _showResultPopup();
        }
      }
    }
  }

  Future<void> _showResultPopup() async {
    final result = _result;
    if (!mounted || result == null) return;

    final verdict = result['verdict']?.toString() ?? 'unclear';
    final color = verdict == 'likely_ok'
        ? const Color(0xFF27864A)
        : verdict == 'likely_restricted'
            ? AppColors.redColor
            : AppColors.warningColor;
    final label = verdict == 'likely_ok'
        ? 'Likely OK'
        : verdict == 'likely_restricted'
            ? 'Likely Restricted'
            : 'Unclear — check signs';

    await Get.bottomSheet<void>(
      StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final signs = result['signs'];
          return Container(
            margin: EdgeInsets.only(top: 18.h),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(26.r),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x260C5157),
                  blurRadius: 20,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: Get.height * 0.86),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(18.w, 10.h, 18.w, 18.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 42.w,
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD5DEDF),
                            borderRadius: BorderRadius.circular(99.r),
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                      children: [
                        Container(
                          width: 42.w,
                          height: 42.w,
                          decoration: BoxDecoration(
                            color: AppColors.lightPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.local_parking_rounded,
                            color: AppColors.primary,
                            size: 23.sp,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            'Parking rule result',
                            style: TextStyle(
                              color: const Color(0xFF102C3E),
                              fontSize: AppTypography.cardTitleSize.sp,
                              fontWeight: AppTypography.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          icon: Icon(Icons.close_rounded, color: AppColors.black),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: .11),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: color,
                          fontWeight: AppTypography.bold,
                          fontSize: AppTypography.bodySize.sp,
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      result['right_now']?.toString() ?? '',
                      style: TextStyle(
                        color: AppColors.black,
                        fontSize: AppTypography.cardTitleSize.sp,
                        height: 1.45,
                      ),
                    ),
                    if (result['valid_until'] != null)
                      Padding(
                        padding: EdgeInsets.only(top: 7.h),
                        child: Text(
                          'Status changes: ${result['valid_until']}',
                          style: TextStyle(
                            color: AppColors.hintColor,
                            fontSize: AppTypography.supportingSize.sp,
                          ),
                        ),
                      ),
                    if (signs is List)
                      for (final sign in signs)
                        if (sign is Map)
                          Container(
                            width: double.infinity,
                            margin: EdgeInsets.only(top: 10.h),
                            padding: EdgeInsets.all(11.w),
                            decoration: BoxDecoration(
                              color: AppColors.lightPrimary,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Text(
                              [sign['text'], sign['meaning'], sign['arrow']]
                                  .where((value) =>
                                      value != null && value.toString().isNotEmpty)
                                  .join('\n'),
                              style: TextStyle(
                                color: AppColors.black,
                                fontSize: AppTypography.supportingSize.sp,
                                height: 1.4,
                              ),
                            ),
                          ),
                    SizedBox(height: 12.h),
                    Text(
                      result['disclaimer']?.toString() ??
                          'TowTrackWhiz helps explain parking signs. It is not a legal guarantee. Always check all nearby signs, curb markings, and posted notices.',
                      style: TextStyle(
                        color: AppColors.hintColor,
                        fontSize: AppTypography.captionSize.sp,
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _feedback == null
                                ? 'Was this helpful?'
                                : 'Thanks for your feedback',
                            style: TextStyle(
                              color: AppColors.black,
                              fontSize: AppTypography.supportingSize.sp,
                              fontWeight: AppTypography.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Helpful',
                          onPressed: _feedbackLoading
                              ? null
                              : () async {
                                  setDialogState(() {
                                    _feedbackSubmittingValue = 1;
                                    _feedbackLoading = true;
                                  });
                                  await _submitFeedback(1);
                                  if (dialogContext.mounted) {
                                    setDialogState(() {});
                                  }
                                },
                          icon: _feedbackSubmittingValue == 1 && _feedbackLoading
                              ? SizedBox(
                                  width: 18.w,
                                  height: 18.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primary,
                                  ),
                                )
                              : Icon(
                                  _feedback == 1
                                      ? Icons.thumb_up_alt_rounded
                                      : Icons.thumb_up_alt_outlined,
                                  color: _feedback == 1
                                      ? AppColors.primary
                                      : AppColors.hintColor,
                                ),
                        ),
                        IconButton(
                          tooltip: 'Not helpful',
                          onPressed: _feedbackLoading
                              ? null
                              : () async {
                                  setDialogState(() {
                                    _feedbackSubmittingValue = -1;
                                    _feedbackLoading = true;
                                  });
                                  await _submitFeedback(-1);
                                  if (dialogContext.mounted) {
                                    setDialogState(() {});
                                  }
                                },
                          icon: _feedbackSubmittingValue == -1 && _feedbackLoading
                              ? SizedBox(
                                  width: 18.w,
                                  height: 18.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primary,
                                  ),
                                )
                              : Icon(
                                  _feedback == -1
                                      ? Icons.thumb_down_alt_rounded
                                      : Icons.thumb_down_alt_outlined,
                                  color: _feedback == -1
                                      ? AppColors.primary
                                      : AppColors.hintColor,
                                ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _stayMinutes == null
                            ? null
                            : () async {
                                await _scheduleParkingReminder();
                                if (dialogContext.mounted) {
                                  setDialogState(() {});
                                }
                              },
                        icon: Icon(
                          _parkingReminderAt == null
                              ? Icons.notifications_active_outlined
                              : Icons.notifications_active_rounded,
                          color: AppColors.primary,
                          size: 18.w,
                        ),
                        label: Text(
                          _parkingReminderAt == null
                              ? 'Remind me when my stay ends'
                              : 'Reminder set for ${DateFormat('h:mm a').format(_parkingReminderAt!)}',
                          style: TextStyle(
                            color: const Color(0xFF102C3E),
                            fontSize: AppTypography.captionSize.sp,
                            fontWeight: AppTypography.semibold,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: BorderSide(
                            color: AppColors.primary.withValues(alpha: 0.42),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 10.h),
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      SizedBox(height: 10.h),
                      Text(
                        _error!,
                        style: TextStyle(
                          color: AppColors.redColor,
                          fontSize: AppTypography.captionSize.sp,
                        ),
                      ),
                    ],
                    SizedBox(height: 12.h),
                    SizedBox(
                      width: double.infinity,
                      child: AppButton(
                        title: 'Done',
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        height: 44.h,
                        cornerRadius: 999.r,
                        fontSize: AppTypography.buttonSize.sp,
                      ),
                    ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
    );
  }

  Future<void> _scheduleParkingReminder() async {
    final durationMinutes = _stayMinutes;
    if (durationMinutes == null || durationMinutes <= 0) {
      setState(() => _error = 'Choose a parking duration before setting a reminder.');
      return;
    }

    final reminderAt = DateTime.now().add(Duration(minutes: durationMinutes));
    final reminderId = _parkingReminderNotificationId ??
        DateTime.now().millisecondsSinceEpoch.remainder(2147483647);
    try {
      await NotificationService().scheduleParkingReminder(
        id: reminderId == 0 ? 1 : reminderId,
        scheduledAt: reminderAt,
        title: 'Parking stay reminder',
        body: 'Your planned $durationMinutes-minute parking stay is ending. Check the signs and move your vehicle if needed.',
      );
      if (mounted) {
        setState(() {
          _parkingReminderAt = reminderAt;
          _parkingReminderNotificationId = reminderId == 0 ? 1 : reminderId;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Reminder set for ${DateFormat('h:mm a').format(reminderAt)}.',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'Could not set the reminder. Please check notification permissions and try again.');
      }
    }
  }

  Future<void> _submitFeedback(int value) async {
    final requestId = _result?['request_id']?.toString();
    if (requestId == null || requestId.isEmpty) {
      setState(() => _error = 'Feedback could not be attached to this check. Please run it again.');
      return;
    }

    setState(() {
      _feedbackLoading = true;
      _feedbackSubmittingValue = value;
      _error = null;
    });
    try {
      await _repo.submitParkingSignFeedback(
        requestId: requestId,
        feedback: value,
        verdict: _result?['verdict']?.toString() ?? 'unclear',
      );
      if (mounted) setState(() => _feedback = value);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e is http.ClientException
              ? e.message
              : 'Could not save feedback. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _feedbackLoading = false;
          _feedbackSubmittingValue = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      appBar: profileSectionAppBar('Can I Park Here?'),
      bodyPadding: EdgeInsets.zero,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final sheetHeight = constraints.maxHeight * 0.64;
          final maxSheetHeight = constraints.maxHeight * 0.75;
          final visibleMapHeight = constraints.maxHeight - sheetHeight;
          final markerTop =
              (visibleMapHeight / 2 - 34.h).clamp(16.h, visibleMapHeight).toDouble();
          return Stack(
            fit: StackFit.expand,
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(target: _mapCenter, zoom: 14),
                padding: EdgeInsets.only(bottom: sheetHeight),
                onMapCreated: (controller) {
                  _mapController = controller;
                  controller.animateCamera(CameraUpdate.newLatLng(_mapCenter));
                },
                onCameraMove: (position) => _mapCenter = position.target,
                onCameraIdle: _updateCityFromMap,
                onTap: _selectMapLocation,
                zoomControlsEnabled: false,
                myLocationButtonEnabled: false,
                compassEnabled: false,
                mapToolbarEnabled: false,
                buildingsEnabled: true,
                rotateGesturesEnabled: false,
                tiltGesturesEnabled: false,
              ),
              Positioned(
                top: markerTop,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Icon(
                    Icons.location_on_rounded,
                    color: AppColors.primary,
                    size: 34.sp,
                    shadows: const [
                      Shadow(color: Color(0x55000000), blurRadius: 5, offset: Offset(0, 2)),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: markerTop + 38.h,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: const [
                          BoxShadow(color: Color(0x18000000), blurRadius: 6, offset: Offset(0, 2)),
                        ],
                      ),
                      child: Text(
                        _mapCityLabel,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF102C3E),
                          fontSize: AppTypography.captionSize.sp,
                          fontWeight: AppTypography.semibold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxSheetHeight),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
                  border: const Border(
                    top: BorderSide(color: Color(0x220C5157), width: 1),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x180C5157),
                      blurRadius: 18,
                      offset: Offset(0, -5),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16.w, 9.h, 16.w, 8.h),
                  child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFBEC5C9),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
                SizedBox(height: 22.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        'Photograph every sign that applies to this spot.',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF102C3E),
                          fontSize: AppTypography.pageTitleSize.sp,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 27.sp),
                  ],
                ),
                SizedBox(height: 12.h),
                Text(
                  'Parking signs',
                  style: GoogleFonts.poppins(
                    fontSize: AppTypography.cardTitleSize.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF102C3E),
                  ),
                ),
          SizedBox(height: 4.h),
          Text('Add up to 3 photos, including arrows and nearby signs.', style: TextStyle(fontSize: AppTypography.supportingSize.sp, color: AppColors.hintColor)),
          SizedBox(height: 9.h),
          Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: const Color(0xFFD8E3E2)),
            ),
            child: Column(
              children: [
                _photoActionRow(
                  icon: Icons.photo_camera_rounded,
                  title: 'Take a photo',
                  onTap: _photos.length >= 3 ? null : () => _addPhoto(ImageSource.camera),
                  showDivider: true,
                ),
                _photoActionRow(
                  icon: Icons.photo_library_rounded,
                  title: 'Choose from library',
                  onTap: _photos.length >= 3 ? null : () => _addPhoto(ImageSource.gallery),
                ),
              ],
            ),
          ),
          if (_photos.isNotEmpty) ...[
            SizedBox(height: 10.h),
            Wrap(spacing: 8.w, runSpacing: 8.h, children: [
              for (var i = 0; i < _photos.length; i++)
                Stack(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(12.r), child: Image.file(File(_photos[i].path), width: 68.w, height: 68.w, fit: BoxFit.cover)),
                  Positioned(right: 0, top: 0, child: IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => setState(() => _photos.removeAt(i)),
                    icon: const Icon(Icons.cancel, color: Colors.white),
                  )),
                ]),
            ]),
          ],
          SizedBox(height: 14.h),
          TextField(
            controller: _city,
            keyboardType: TextInputType.streetAddress,
            textInputAction: TextInputAction.search,
            onSubmitted: (value) {
              _citySearchTimer?.cancel();
              _moveMapToCity(value);
            },
            onChanged: (value) {
              _citySearchTimer?.cancel();
              final revision = ++_citySearchRevision;
              if (_isCitySearchLoading || _error != null) {
                setState(() {
                  _isCitySearchLoading = false;
                  _error = null;
                });
              }
              _citySearchTimer = Timer(
                const Duration(milliseconds: 850),
                () => _moveMapToCity(value, revision: revision),
              );
            },
            style: TextStyle(
              color: const Color(0xFF102C3E),
              fontSize: AppTypography.cardTitleSize.sp,
              fontWeight: AppTypography.bold,
            ),
            decoration: InputDecoration(
              hintText: 'Enter city',
              prefixIcon: Icon(Icons.location_on_rounded, color: AppColors.primary, size: 23.sp),
              suffixIcon: _isCitySearchLoading
                  ? Padding(
                      padding: EdgeInsets.all(14.w),
                      child: SizedBox(
                        width: 16.w,
                        height: 16.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : Icon(Icons.search_rounded, color: AppColors.primary, size: 22.sp),
              filled: true,
              fillColor: AppColors.white,
              contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18.r),
                borderSide: const BorderSide(color: Color(0xFFD8E3E2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18.r),
                borderSide: BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
          SizedBox(height: 10.h),
          Text(
                    'How long do you plan to stay?',
                    style: GoogleFonts.poppins(
                      fontSize: AppTypography.cardTitleSize.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF102C3E),
                    ),
                  ),
          SizedBox(height: 6.h),
          Container(
            height: 42.h,
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(color: const Color(0xFFD8E3E2)),
              boxShadow: const [
                BoxShadow(color: Color(0x10000000), blurRadius: 10, offset: Offset(0, 3)),
              ],
            ),
            child: Row(
              children: [
                for (final option in <MapEntry<int, String>>[
                  const MapEntry(30, '30 min'),
                  const MapEntry(120, '2 hours'),
                  const MapEntry(720, 'Overnight'),
                ])
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20.r),
                      onTap: () => setState(
                        () => _stayMinutes =
                            _stayMinutes == option.key ? null : option.key,
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _stayMinutes == option.key
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          option.value,
                          style: TextStyle(
                            color: _stayMinutes == option.key
                                ? Colors.white
                                : AppColors.black,
                            fontSize: AppTypography.bodySize.sp,
                            fontWeight: AppTypography.semibold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: EdgeInsets.only(top: 9.h),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0EF),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.redColor,
                      size: 16.sp,
                    ),
                    SizedBox(width: 7.w),
                    Expanded(
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: AppColors.redColor,
                          fontSize: AppTypography.captionSize.sp,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          SizedBox(height: 12.h),
          if (_loading) const Center(child: CircularProgressIndicator()),
          if (_loading) SizedBox(height: 10.h),
          AppButton(
            title: _loading ? 'Checking signs…' : 'Check Parking Rule',
            onPressed: _loading ? null : _check,
            height: 44.h,
            cornerRadius: 999.r,
            fontSize: AppTypography.buttonSize.sp,
            fitText: false,
          ),
          if (_result != null) ...[
            SizedBox(height: 16.h),
            Text(
              'Ask a follow-up question',
              style: TextStyle(
                color: const Color(0xFF102C3E),
                fontSize: AppTypography.supportingSize.sp,
                fontWeight: AppTypography.bold,
              ),
            ),
            SizedBox(height: 6.h),
            TextField(
              controller: _followUp,
              textInputAction: TextInputAction.send,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (_followUp.text.trim().isNotEmpty) {
                  _check(isFollowUp: true);
                }
              },
              decoration: InputDecoration(
                hintText: 'Ask about the parking rule',
                filled: true,
                fillColor: AppColors.lightPrimary,
                suffixIcon: IconButton(
                  onPressed: _loading || _followUp.text.trim().isEmpty
                      ? null
                      : () => _check(isFollowUp: true),
                  icon: Icon(Icons.send_rounded, color: AppColors.primary),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
                  ],
                ),
              ),
            ),
          ),
        ),
            ],
          );
        },
      ),
    );
  }

  Widget _photoActionRow({
    required IconData icon,
    required String title,
    required VoidCallback? onTap,
    bool showDivider = false,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6.h),
            child: Row(
              children: [
                Container(
                  width: 38.w,
                  height: 38.w,
                  decoration: BoxDecoration(
                    color: AppColors.lightPrimary,
                    borderRadius: BorderRadius.circular(13.r),
                  ),
                  child: Icon(icon, color: AppColors.primary, size: 24.sp),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: const Color(0xFF102C3E),
                      fontSize: AppTypography.bodySize.sp,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 25.sp),
              ],
            ),
          ),
        ),
        if (showDivider)
          Padding(
            padding: EdgeInsets.only(left: 66.w, right: 12.w),
            child: Divider(height: 1, color: const Color(0xFFE3E8EA)),
          ),
      ],
    );
  }

}

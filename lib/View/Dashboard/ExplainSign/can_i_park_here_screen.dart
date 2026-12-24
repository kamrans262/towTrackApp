import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/app_button.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/common_app_bar.dart';
import 'package:towtrackwhiz/Core/Utils/app_colors.dart';
import 'package:towtrackwhiz/Repository/dashboard_repo.dart';

class CanIParkHereScreen extends StatefulWidget {
  const CanIParkHereScreen({super.key});
  @override
  State<CanIParkHereScreen> createState() => _CanIParkHereScreenState();
}

class _CanIParkHereScreenState extends State<CanIParkHereScreen> {
  final _picker = ImagePicker();
  final _repo = DashboardRepo();
  final _city = TextEditingController();
  final List<XFile> _photos = [];
  int? _stayMinutes;
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _result;

  @override
  void dispose() {
    _city.dispose();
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

  Future<void> _check() async {
    FocusScope.of(context).unfocus();
    if (_photos.isEmpty) {
      setState(() => _error = 'Add at least one clear photo of the parking signs.');
      return;
    }
    if (_city.text.trim().isEmpty) {
      setState(() => _error = 'Enter the city to include local context.');
      return;
    }
    setState(() { _loading = true; _error = null; _result = null; });
    try {
      final response = await _repo.checkParkingSigns(
        fields: {
          'city': _city.text.trim(),
          'observed_at': DateFormat('EEEE, MMMM d, yyyy h:mm a Z').format(DateTime.now()),
          'stay_minutes': _stayMinutes,
        },
        filePaths: {for (var i = 0; i < _photos.length; i++) 'images[$i]': _photos[i].path},
      );
      if (mounted) {
        setState(() {
          _result = response?['data'] as Map<String, dynamic>?;
          if (_result == null) _error = 'Could not confirm the sign rules. Please try again.';
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not check these signs right now. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final verdict = _result?['verdict']?.toString() ?? 'unclear';
    final color = verdict == 'likely_ok'
        ? const Color(0xFF27864A)
        : verdict == 'likely_restricted' ? AppColors.redColor : AppColors.warningColor;
    final label = verdict == 'likely_ok'
        ? 'Likely OK'
        : verdict == 'likely_restricted' ? 'Likely Restricted' : 'Unclear — check signs';

    return BaseScaffold(
      appBar: profileSectionAppBar('Can I Park Here?'),
      body: ListView(
        padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 24.h),
        children: [
          Container(
            padding: EdgeInsets.all(15.w),
            decoration: BoxDecoration(color: AppColors.lightPrimary, borderRadius: BorderRadius.circular(18.r)),
            child: Text('Photograph every sign that applies to this spot. We’ll explain the rules for right now.',
                style: TextStyle(color: const Color(0xFF173443), fontSize: 13.sp, height: 1.4)),
          ),
          SizedBox(height: 18.h),
          Text('Parking signs', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800, color: AppColors.black)),
          SizedBox(height: 4.h),
          Text('Add up to 3 photos, including arrows and nearby signs.', style: TextStyle(fontSize: 12.sp, color: AppColors.hintColor)),
          SizedBox(height: 12.h),
          Wrap(spacing: 9.w, runSpacing: 9.h, children: [
            for (var i = 0; i < _photos.length; i++)
              Stack(children: [
                ClipRRect(borderRadius: BorderRadius.circular(13.r), child: Image.file(File(_photos[i].path), width: 82.w, height: 82.w, fit: BoxFit.cover)),
                Positioned(right: 3, top: 3, child: IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() => _photos.removeAt(i)),
                  icon: const Icon(Icons.cancel, color: Colors.white),
                )),
              ]),
          ]),
          SizedBox(height: 10.h),
          OutlinedButton.icon(
            onPressed: _photos.length >= 3 ? null : () => _addPhoto(ImageSource.camera),
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(_photos.isEmpty ? 'Take a photo' : 'Add another photo'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary.withValues(alpha: .55)),
              minimumSize: Size.fromHeight(48.h),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
            ),
          ),
          TextButton.icon(onPressed: _photos.length >= 3 ? null : () => _addPhoto(ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined), label: const Text('Choose from library')),
          SizedBox(height: 12.h),
          Text('City', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700, color: AppColors.black)),
          SizedBox(height: 7.h),
          TextField(
            controller: _city,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'Enter city',
              prefixIcon: const Icon(Icons.location_city_outlined),
              filled: true,
              fillColor: AppColors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14.r)),
            ),
          ),
          SizedBox(height: 15.h),
          Text('How long do you plan to stay?', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700, color: AppColors.black)),
          Wrap(spacing: 7.w, children: [
            for (final option in <MapEntry<int, String>>[
              const MapEntry(30, '30 min'), const MapEntry(120, '2 hours'), const MapEntry(720, 'Overnight'),
            ])
              ChoiceChip(
                label: Text(option.value),
                selected: _stayMinutes == option.key,
                onSelected: (_) => setState(() => _stayMinutes = _stayMinutes == option.key ? null : option.key),
                selectedColor: AppColors.lightPrimary,
                side: BorderSide(color: _stayMinutes == option.key ? AppColors.primary : AppColors.lightGreyColor),
              ),
          ]),
          if (_error != null) Padding(
            padding: EdgeInsets.only(top: 9.h),
            child: Text(_error!, style: TextStyle(color: AppColors.redColor, fontSize: 12.sp)),
          ),
          SizedBox(height: 16.h),
          if (_loading) const Center(child: CircularProgressIndicator()),
          if (_loading) SizedBox(height: 10.h),
          AppButton(title: _loading ? 'Checking signs…' : 'Check parking rules',
              onPressed: _loading ? null : _check, height: 50.h),
          if (_result != null) ...[
            SizedBox(height: 18.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(color: color.withValues(alpha: .35)),
                boxShadow: const [BoxShadow(color: Color(0x10000000), blurRadius: 14, offset: Offset(0, 5))],
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                  decoration: BoxDecoration(color: color.withValues(alpha: .11), borderRadius: BorderRadius.circular(20.r)),
                  child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13.sp)),
                ),
                SizedBox(height: 12.h),
                Text(_result?['right_now']?.toString() ?? '', style: TextStyle(color: AppColors.black, fontSize: 15.sp, height: 1.45, fontWeight: FontWeight.w600)),
                if (_result?['valid_until'] != null)
                  Padding(padding: EdgeInsets.only(top: 7.h), child: Text('Status changes: ' + _result!['valid_until'].toString(), style: TextStyle(color: AppColors.hintColor, fontSize: 12.sp))),
                if (_result?['signs'] is List)
                  for (final sign in _result!['signs'] as List)
                    if (sign is Map)
                      Container(
                        width: double.infinity,
                        margin: EdgeInsets.only(top: 10.h),
                        padding: EdgeInsets.all(11.w),
                        decoration: BoxDecoration(color: AppColors.lightPrimary, borderRadius: BorderRadius.circular(12.r)),
                        child: Text(
                          [sign['text'], sign['meaning'], sign['arrow']].where((v) => v != null && v.toString().isNotEmpty).join('\n'),
                          style: TextStyle(color: AppColors.black, fontSize: 12.sp, height: 1.4),
                        ),
                      ),
                SizedBox(height: 12.h),
                Text(_result?['disclaimer']?.toString() ?? 'TowTrackWhiz helps explain parking signs. It is not a legal guarantee. Always check all nearby signs, curb markings, and posted notices.',
                    style: TextStyle(color: AppColors.hintColor, fontSize: 11.sp, height: 1.35)),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}

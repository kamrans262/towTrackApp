import 'package:get/get.dart';
import 'package:towtrackwhiz/Controller/Auth/auth_controller.dart';
import 'package:towtrackwhiz/Core/Constants/app_strings.dart';
import 'package:towtrackwhiz/Core/Utils/log_util.dart';
import 'package:towtrackwhiz/Model/lookup_res_model.dart';
import 'package:towtrackwhiz/Repository/dashboard_repo.dart';

class LookupController extends GetxController {
  RxBool isLookupLoading = false.obs;
  RxList<LookupResModel> lookupList = <LookupResModel>[].obs;
  Rx<LookupResModel?> selectedCity = Rx<LookupResModel?>(null);

  DashboardRepo? dashboardRepo;

  // Default entry: "Choose your city"
  final LookupResModel defaultCity = LookupResModel(
    cityName: Strings.chooseYourCity,
    cityCode: "",
    lookupUrl: null,
    buttonText: null,
    tips: [],
  );

  @override
  void onInit() {
    dashboardRepo = DashboardRepo();
    lookupList.assignAll([defaultCity]);
    selectedCity.value = defaultCity;
    getLookupData();
    super.onInit();
  }

  Future<void> getLookupData() async {
    try {
      isLookupLoading.value = true;
      final result = await dashboardRepo?.getLookups() ?? [];
      lookupList.assignAll([defaultCity, ...result]);
      if (result.isNotEmpty) {

        final currentName = selectedCity.value?.cityName?.trim().toLowerCase();
        final currentSelection = currentName == null ||
                currentName.isEmpty ||
                currentName == Strings.chooseYourCity.toLowerCase()
            ? null
            : result.where((city) =>
                city.cityName?.trim().toLowerCase() == currentName);
        if (currentSelection != null && currentSelection.isNotEmpty) {
          selectedCity.value = currentSelection.first;
          return;
        }

        final user = Get.isRegistered<AuthController>()
            ? Get.find<AuthController>().authInfo?.user
            : null;
        final locations = <String>[
          user?.location?.toString() ?? '',
          user?.streetAddress?.toString() ?? '',
        ].map((value) => value.trim().toLowerCase()).where((value) => value.isNotEmpty);

        LookupResModel? matchingCity;
        for (final city in result) {
          final name = city.cityName?.trim().toLowerCase() ?? '';
          if (name.isNotEmpty && locations.any((location) => location.contains(name))) {
            matchingCity = city;
            break;
          }
        }
        selectedCity.value = matchingCity ?? result.first;
      } else {
        selectedCity.value = defaultCity;
      }
    } catch (e, s) {
      Log.e("getLookupData - LookupController", "$e\n$s");
    } finally {
      isLookupLoading.value = false;
    }
  }
}

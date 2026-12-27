import 'package:http/http.dart' as http;
import 'package:towtrackwhiz/Core/Network/api_client.dart';
import 'package:towtrackwhiz/Model/Alerts/my_alerts_res_model.dart';
import 'package:towtrackwhiz/Model/Alerts/report_tow_req_model.dart';
import 'package:towtrackwhiz/Model/Alerts/report_tow_res_model.dart';
import 'package:towtrackwhiz/Model/Alerts/submit_vote_res_model.dart';
import 'package:towtrackwhiz/Model/Profile/pay_method_list_res_model.dart';
import 'package:towtrackwhiz/Model/Profile/payout_history_res_model.dart';
import 'package:towtrackwhiz/Model/Profile/submit_payout_res_model.dart';
import 'package:towtrackwhiz/Model/Vehicle/add_vehicle_req_model.dart';
import 'package:towtrackwhiz/Model/Vehicle/add_vehicle_res_model.dart';
import 'package:towtrackwhiz/Model/Vehicle/vehicle_list_res_model.dart';
import 'package:towtrackwhiz/Model/analytics_res_model.dart';
import 'package:towtrackwhiz/Model/earning_res_model.dart';
import 'package:towtrackwhiz/Model/lookup_res_model.dart';
import 'package:towtrackwhiz/Model/phase2/ExplainSign/explain_sign_model.dart';
import 'package:towtrackwhiz/Model/phase2/ExplainSign/explanation_history_model.dart';
import 'package:towtrackwhiz/Model/phase2/ExplainSign/req_explain_sign_model.dart';
import 'package:towtrackwhiz/Model/phase2/ObservedTowingPatterns/towing_pattern_stat_model.dart';
import 'package:towtrackwhiz/Model/phase2/ParkingSpots/favorite_spot_detail_model.dart';
import 'package:towtrackwhiz/Model/phase2/ParkingSpots/favorites_spots_model.dart';
import 'package:towtrackwhiz/Model/phase2/ParkingSpots/parking_spot_model.dart';
import 'package:towtrackwhiz/Model/phase2/ParkingSpots/public_spots_model.dart';
import 'package:towtrackwhiz/Model/phase2/ParkingSpots/req_save_parking_spot_model.dart';
import 'package:towtrackwhiz/Model/phase2/ObservedTowingPatterns/towing_patterns_model.dart';
import 'package:towtrackwhiz/Model/phase2/ParkingSpots/req_update_parking_spot_model.dart';
import 'package:towtrackwhiz/Model/phase2/ParkingSpots/spot_detail_model.dart';
import 'package:towtrackwhiz/Model/phase2/ParkingSpots/update_spot_model.dart';

import '../Core/Utils/log_util.dart';
import '../Model/Alerts/community_alert_res_model.dart';
import '../Model/Profile/submit_payout_request_model.dart';

class DashboardRepo extends ApiClient {
  Future<AnalyticsResModel?> getAnalytics() async {
    try {
      var response = await get("get/analytics");

      AnalyticsResModel? analyticsResModel;
      if (response.data != null) {
        analyticsResModel = AnalyticsResModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return analyticsResModel;
    } catch (e) {
      Log.e("getAnalytics: DashboardRepo- ", e.toString());

      rethrow;
    }
  }

  Future<EarningResModel?> getEarningApi() async {
    try {
      var response = await get("payment");

      EarningResModel? resModel;
      if (response.data != null) {
        resModel = EarningResModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return resModel;
    } catch (e) {
      Log.e("getEarningApi: DashboardRepo- ", e.toString());

      rethrow;
    }
  }

  Future<VehicleListResModel?> getMyVehicleList() async {
    try {
      var response = await get("vehicles/list");

      VehicleListResModel? vehicleListResModel;
      if (response.data != null) {
        vehicleListResModel = VehicleListResModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return vehicleListResModel;
    } catch (e) {
      Log.e("getMyVehicleList: DashboardRepo- ", e.toString());

      rethrow;
    }
  }

  Future<MyAlertsResModel?> getMyAlertsList() async {
    try {
      var response = await get("tow-reports/my/list");

      MyAlertsResModel? myAlertsResModel;
      if (response.data != null) {
        myAlertsResModel = MyAlertsResModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return myAlertsResModel;
    } catch (e) {
      Log.e("getMyAlertsList: DashboardRepo- ", e.toString());

      rethrow;
    }
  }

  Future<CommunityAlertResModel?> getCommunityAlertList({
    double? latitude,
    double? longitude,
    double? radius = 10,
  }) async {
    try {
      var response = await get(
        "tow-reports/all/list?latitude=$latitude&longitude=$longitude&radius=$radius",
      );

      CommunityAlertResModel? resModel;
      if (response.data != null) {
        resModel = CommunityAlertResModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return resModel;
    } catch (e) {
      Log.e("getCommunityAlertList: DashboardRepo- ", e.toString());

      rethrow;
    }
  }

  Future<CommunityAlertResModel?> getAllAlertListForMap({
    double? latitude,
    double? longitude,
  }) async {
    try {
      var response = await get(
        "tow-reports/all/list/map?latitude=$latitude&longitude=$longitude",
      );

      CommunityAlertResModel? resModel;
      if (response.data != null) {
        resModel = CommunityAlertResModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return resModel;
    } catch (e) {
      Log.e("getAllAlertListForMap: DashboardRepo- ", e.toString());

      rethrow;
    }
  }

  Future<AddVehicleResModel?> addVehicle({
    required AddVehicleReqModel model,
  }) async {
    try {
      var response = await post("vehicles/store", body: model);

      AddVehicleResModel? addVehicleResModel;
      if (response.data != null) {
        addVehicleResModel = AddVehicleResModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return addVehicleResModel;
    } catch (e) {
      Log.e("getMyVehicleList: DashboardRepo- ", e.toString());

      rethrow;
    }
  }

  Future<String?> deleteVehicle({required int vId}) async {
    try {
      var response = await delete("vehicles/delete/$vId");

      String? message;
      if (response.statusCode == 200) {
        message = response.data["message"];
      } else {
        throw http.ClientException(response.message!);
      }
      return message;
    } catch (e) {
      Log.e("deleteVehicle: DashboardRepo- ", e.toString());
      rethrow;
    }
  }

  Future<AddVehicleResModel?> updateVehicle({
    required int vId,
    required AddVehicleReqModel model,
  }) async {
    try {
      var response = await post("vehicles/update/$vId", body: model);

      AddVehicleResModel? updateVehicleResModel;
      if (response.data != null) {
        updateVehicleResModel = AddVehicleResModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return updateVehicleResModel;
    } catch (e) {
      Log.e("updateVehicle: DashboardRepo- ", e.toString());
      rethrow;
    }
  }

  Future<SubmitVoteResModel?> submitVote({
    required String voteType,
    required int alertId,
  }) async {
    try {
      var response = await post(
        "varifications/submit",
        body: {"vote_type": voteType, "alert_id": alertId},
      );

      SubmitVoteResModel? resModel;
      if (response.data != null) {
        resModel = SubmitVoteResModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return resModel;
    } catch (e) {
      Log.e("submitVote: DashboardRepo- ", e.toString());
      rethrow;
    }
  }

  Future<ReportTowResModel?> reportTowApi({ReportTowReqModel? model}) async {
    try {
      var response = await multipartPost(
        endpoint: "tow-reports/store",
        imageKeyValue: "image",
        fields: model!.toJson(),
      );

      ReportTowResModel resModel;
      if (response.data != null) {
        resModel = ReportTowResModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return resModel;
    } catch (e) {
      Log.e("reportTowApi: AuthRepo- ", e.toString());

      rethrow;
    }
  }

  Future<List<LookupResModel>?> getLookups() async {
    try {
      var response = await get("lookups");

      List<LookupResModel>? resModel;
      if (response.data != null) {
        resModel =
            (response.data as List)
                .map(
                  (item) =>
                      LookupResModel.fromJson(item as Map<String, dynamic>),
                )
                .toList();
      } else {
        throw http.ClientException(response.message!);
      }
      return resModel;
    } catch (e) {
      Log.e("getLookups: DashboardRepo- ", e.toString());

      rethrow;
    }
  }

  Future<List<PayMethodListResModel>?> getPayMethodApi() async {
    try {
      var response = await get("methods");

      List<PayMethodListResModel>? resModel;
      if (response.data != null) {
        resModel =
            (response.data as List)
                .map(
                  (item) => PayMethodListResModel.fromJson(
                    item as Map<String, dynamic>,
                  ),
                )
                .toList();
      } else {
        throw http.ClientException(response.message!);
      }
      return resModel;
    } catch (e) {
      Log.e("getPayMethodApi: DashboardRepo- ", e.toString());

      rethrow;
    }
  }

  Future<List<PayoutHistoryResModel>?> getPayoutHistoryApi() async {
    try {
      var response = await get("payouts/list");

      List<PayoutHistoryResModel>? resModel;
      if (response.data != null) {
        resModel =
            (response.data as List)
                .map(
                  (item) => PayoutHistoryResModel.fromJson(
                    item as Map<String, dynamic>,
                  ),
                )
                .toList();
      } else {
        throw http.ClientException(response.message!);
      }
      return resModel;
    } catch (e) {
      Log.e("getPayoutHistoryApi: DashboardRepo- ", e.toString());

      rethrow;
    }
  }

  Future<SubmitPayoutResModel?> submitPayoutRequest({
    required SubmitPayoutReqModel model,
  }) async {
    try {
      var response = await post("payouts/submit", body: model);

      SubmitPayoutResModel? resModel;
      if (response.data != null) {
        resModel = SubmitPayoutResModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return resModel;
    } catch (e) {
      Log.e("submitPayoutRequest: DashboardRepo- ", e.toString());

      rethrow;
    }
  }

  Future<Map<String, dynamic>?> checkParkingSigns({
    required Map<String, dynamic> fields,
    required Map<String, String> filePaths,
  }) async {
    try {
      final response = await multipartPost1<Map<String, dynamic>>(
        endpoint: "parking-signs/check",
        fields: fields,
        filePaths: filePaths,
      );
      if (response.data != null) return response.data;
      throw http.ClientException(response.message ?? "Parking check failed");
    } catch (e) {
      Log.e("checkParkingSigns: DashboardRepo- ", e.toString());
      rethrow;
    }
  }

  Future<void> submitParkingSignFeedback({
    required String requestId,
    required int feedback,
    required String verdict,
  }) async {
    try {
      final response = await post(
        "parking-signs/feedback",
        body: {
          "request_id": requestId,
          "feedback": feedback,
          "verdict": verdict,
        },
      );
      if (response.data == null) {
        throw http.ClientException(
          response.message ?? "Could not save parking feedback.",
        );
      }
    } catch (e) {
      Log.e("submitParkingSignFeedback: DashboardRepo- ", e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getDisputeTowContent() async {
    try {
      final response = await get("dispute-tow/config");
      final payload = response.data;
      if (payload is Map && payload['data'] is Map) {
        return Map<String, dynamic>.from(payload['data'] as Map);
      }
      throw http.ClientException(
        response.message ?? "Dispute a Tow content could not be loaded.",
      );
    } catch (e) {
      Log.e("getDisputeTowContent: DashboardRepo- ", e.toString());
      rethrow;
    }
  }

  Future<TowingPatternsModel?> getAllTowingPatterns({String? city}) async {
    try {
      var response = await get("towing-patterns${city == null || city.isEmpty ? "" : "?city=${Uri.encodeQueryComponent(city)}"}");

      TowingPatternsModel? towingPatternsModel;
      if (response.data != null) {
        towingPatternsModel = TowingPatternsModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return towingPatternsModel;
    } catch (e, s) {
      Log.e("getAllTowingPatterns: DashboardRepo- ", '$e, $s');

      rethrow;
    }
  }

  Future<TowingPatternStatModel?> getTowingPatternsStats({String? city}) async {
    try {
      var response = await get("towing-patterns/stats${city == null || city.isEmpty ? "" : "?city=${Uri.encodeQueryComponent(city)}"}");

      TowingPatternStatModel? towingPatternStatModel;
      if (response.data != null) {
        towingPatternStatModel = TowingPatternStatModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return towingPatternStatModel;
    } catch (e, s) {
      Log.e("getTowingPatternsStats: DashboardRepo- ", '$e, $s');

      rethrow;
    }
  }

  Future<ExplainSignModel?> explainSignApi({ReqExplainSignModel? model}) async {
    try {
      var response = await multipartPost(
        endpoint: "parking-signs/explain",
        imageKeyValue: "image",
        fields: model!.toJson(),
      );

      ExplainSignModel explainSignModel;
      if (response.data != null) {
        explainSignModel = ExplainSignModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return explainSignModel;
    } catch (e, s) {
      Log.e("explainSignApi: DashboardRepo- ", '$e & $s');

      rethrow;
    }
  }

  Future<ExplanationHistoryModel?> getExplanationHistory() async {
    try {
      var response = await get("parking-signs/history");

      ExplanationHistoryModel? explanationHistoryModel;
      if (response.data != null) {
        explanationHistoryModel = ExplanationHistoryModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return explanationHistoryModel;
    } catch (e, s) {
      Log.e("getExplanationHistory: DashboardRepo- ", '$e, $s');

      rethrow;
    }
  }

  Future<String?> deleteExplanationHistory({required int id}) async {
    try {
      var response = await delete("parking-signs/history/$id");

      String? message;
      if (response.statusCode == 200) {
        message = response.data["message"];
      } else {
        throw http.ClientException(response.message!);
      }
      return message;
    } catch (e, s) {
      Log.e("deleteExplanationHistory: DashboardRepo- ", '$e, $s');
      rethrow;
    }
  }

  Future<PublicSpotsModel?> getAllPublicSpots() async {
    try {
      var response = await get('parking-spots/public');

      PublicSpotsModel? publicSpotsModel;
      if (response.data != null) {
        publicSpotsModel = PublicSpotsModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return publicSpotsModel;
    } catch (e, s) {
      Log.e("getAllPublicSpots: DashboardRepo- ", '$e, $s');
      rethrow;
    }
  }

  Future<FavoritesSpotsModel?> getMyFavouritesSpots() async {
    try {
      var response = await get('parking-spots/my-favorites');

      FavoritesSpotsModel? favoritesSpotsModel;
      if (response.data != null) {
        favoritesSpotsModel = FavoritesSpotsModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return favoritesSpotsModel;
    } catch (e, s) {
      Log.e("getMyFavouritesSpots: DashboardRepo- ", '$e, $s');

      rethrow;
    }
  }

  Future<SpotDetailModel?> getParkingSpotDetail({required String id}) async {
    try {
      var response = await get('parking-spots/$id');

      SpotDetailModel? spotDetailModel;
      if (response.data != null) {
        spotDetailModel = SpotDetailModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return spotDetailModel;
    } catch (e, s) {
      Log.e("getParkingSpotDetail: DashboardRepo- ", '$e, $s');

      rethrow;
    }
  }

  Future<FavoriteSpotDetailModel?> getFavoriteSpotDetail({required String id}) async {
    try {
      var response = await get('parking-spots/$id/private');

      FavoriteSpotDetailModel? spotDetailModel;
      if (response.data != null) {
        spotDetailModel = FavoriteSpotDetailModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return spotDetailModel;
    } catch (e, s) {
      Log.e("getFavoriteSpotDetail: DashboardRepo- ", '$e, $s');

      rethrow;
    }
  }

  Future<ParkingSpotModel?> saveParkingSpot({
    required ReqSaveParkingSpotModel model,
  }) async {
    try {
      var response = await post("parking-spots/store", body: model);

      ParkingSpotModel? resModel;
      if (response.data != null) {
        resModel = ParkingSpotModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return resModel;
    } catch (e) {
      Log.e("saveParkingSpot: DashboardRepo- ", e.toString());
      rethrow;
    }
  }

  Future<UpdateSpotModel?> updateParkingSpot({
    required String id,
    required ReqUpdateParkingSpotModel model,
  }) async {
    try {
      var response = await post("parking-spots/$id/update", body: model);

      UpdateSpotModel? resModel;
      if (response.data != null) {
        resModel = UpdateSpotModel.fromJson(response.data);
      } else {
        throw http.ClientException(response.message!);
      }
      return resModel;
    } catch (e) {
      Log.e("updateParkingSpot: DashboardRepo- ", e.toString());
      rethrow;
    }
  }

  Future<String?> deleteParkingSpot({required String id}) async {
    try {
      var response = await delete("parking-spots/$id");

      String? message;
      if (response.statusCode == 200) {
        message = response.data["message"];
      } else {
        throw http.ClientException(response.message!);
      }
      return message;
    } catch (e) {
      Log.e("deleteParkingSpot: DashboardRepo- ", e.toString());
      rethrow;
    }
  }
}

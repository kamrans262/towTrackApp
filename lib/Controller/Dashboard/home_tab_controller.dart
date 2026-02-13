import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeTabController extends GetxController with GetSingleTickerProviderStateMixin {
  late TabController tabController;
  RxInt selectedTabIndex = 0.obs;

  @override
  void onInit() {
    tabController = TabController(length: 2, vsync: this);
    tabController.addListener(() {
      selectedTabIndex.value = tabController.index;
    });
    super.onInit();
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

}
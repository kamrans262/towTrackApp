import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/base_scaffold.dart';
import 'package:towtrackwhiz/Core/Common/Widgets/towtrack_dashboard_navigation.dart';
import 'package:towtrackwhiz/Core/Utils/log_util.dart';
import 'package:towtrackwhiz/Controller/Dashboard/dashboard_controller.dart';
import 'package:webview_flutter/webview_flutter.dart';

class AppWebView extends StatefulWidget {
  final String fileUrl;
  final String barTitle;

  const AppWebView({
    super.key,
    required this.fileUrl,
    required this.barTitle,
  });

  @override
  State<AppWebView> createState() => _AppWebViewState();
}

class _AppWebViewState extends State<AppWebView> {
  late WebViewController? webViewController;
  RxBool isPageLoading = true.obs;

  @override
  void initState() {
    super.initState();
    webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onPageStarted: (String url) {
            isPageLoading.value = true;
          },
          onPageFinished: (String url) {
            isPageLoading.value = false;
          },
          onHttpError: (HttpResponseError error) {
            Log.e(
              "AppWebView -- [onHttpError]",
              error.response?.statusCode.toString(),
            );
          },
          onWebResourceError: (WebResourceError error) {
            Log.e("AppWebView -- [onWebResourceError]", error.description);
          },
          onNavigationRequest: (NavigationRequest request) {
            return NavigationDecision.navigate;
          },
        ),
      )
      ..enableZoom(false)
      ..loadRequest(Uri.parse(widget.fileUrl));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, res) async {
        if (didPop) return;
        final canGoBack = await webViewController!.canGoBack();
        if (canGoBack) {
          webViewController!.goBack();
        } else {
          Get.back();
        }
      },
      child: BaseScaffold(
        appBar: const TowTrackDashboardHeader(selectedIndex: 3),
        bodyPadding: EdgeInsets.zero,
        bottomNavigationBar: TowTrackBottomNavigationBar(
          selectedIndex: 3,
          onTap: _handleBottomNavigation,
        ),
        body: Obx(() {
          if (isPageLoading.value) {
            return Center(
              child: CircularProgressIndicator(color: Theme.of(context).primaryColor),
            );
          }
          return WebViewWidget(controller: webViewController!);
        }),
      ),
    );
  }

  void _handleBottomNavigation(int index) {
    if (index == 3) return;

    Get.back();
    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().changeTab(index);
    }
  }
}

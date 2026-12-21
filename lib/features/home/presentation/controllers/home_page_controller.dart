import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:ionicons/ionicons.dart';

import '../../../../core/middlewares/app_role.dart';
import 'home_controller.dart';

class HomePageController extends GetxController {
  HomeController get masterController => Get.find<HomeController>();

  final listMenu = [
    {
      'icon': Ionicons.home_outline,
      'activeIcon': Ionicons.home,
      'label': 'Home',
      'isSelected': true,
    },
    {
      'icon': Ionicons.arrow_undo_circle_outline,
      'activeIcon': Ionicons.arrow_undo_circle,
      'label': 'Retur',
      'isSelected': false,
    },
    {
      'icon': Ionicons.alert_circle_outline,
      'activeIcon': Ionicons.alert_circle,
      'label': 'Kendala',
      'isSelected': false,
    },
    {
      'icon': Ionicons.reader_outline,
      'activeIcon': Ionicons.reader,
      'label': 'Pesanan',
      'isSelected': false,
    },
    {
      'icon': Ionicons.speedometer_outline,
      'activeIcon': Ionicons.speedometer,
      'label': 'Isi BBM',
      'isSelected': false,
    },
    // {
    //   'icon': Ionicons.clipboard_outline,
    //   'activeIcon': Ionicons.clipboard,
    //   'label': 'Kolektor',
    //   'isSelected': false,
    // },
  ].obs;

  @override
  void onInit() {
    super.onInit();

    debugPrint('🟢 HomePageController INIT: $hashCode');
  }

  @override
  void onClose() {
    debugPrint('🔴 HomePageController CLOSE: $hashCode');

    super.onClose();
  }

  void selectMenu(int index) {
    for (var i = 0; i < listMenu.length; i++) {
      listMenu[i]['isSelected'] = i == index;
    }

    // listMenu[index]['isSelected'] = true;
    listMenu.refresh();
    changePage(index);
    // update();
  }

  void changePage(int index) {
    try {
      debugPrint(
        'PageController: ${masterController.pageController.hashCode}, '
        'hasClients=${masterController.pageController.hasClients}, '
        'positions=${masterController.pageController.positions.length}',
      );

      // debugPrint('INDEX: $index');

      if (AppRole.isDriver && (index == 4 || index == 2)) {
        debugPrint(
          'START LOCATION STREAM: ${masterController.locationStreamService.hashCode}',
        );
        if (masterController.homeBbmController.listBbm.isEmpty) {
          masterController.homeBbmController.getBbm();
        }
        masterController.startLocation();
      } else {
        if (masterController.locationStreamService.isTracking.value) {
          debugPrint(
            'STOP LOCATION STREAM: ${masterController.locationStreamService.hashCode}',
          );
          masterController.locationStreamService.stopTracking();
        }
      }

      // if (AppRole.isDriver && index == 1) {
      //   masterController.dialogService.showComingSoonSnackbar();
      //   return;
      // }

      // pageController.jumpToPage(index);
      // _changeStatusBar(index);
      masterController.getCacheSize(index);
      masterController.pageController.jumpToPage(
        index,
        // duration: const Duration(milliseconds: 300),
        // curve: Curves.easeInOut,
      );

      if (AppRole.isChecker2 &&
          index == 1 &&
          masterController.homeTrackingDriverController.listRit.isEmpty) {
        masterController.homeTrackingDriverController.onRefreshTransaction();
      }

      if (AppRole.isChecker2 &&
          index == 2 &&
          masterController.homeRitSisipanController.listRit.isEmpty) {
        masterController.homeRitSisipanController.onRefreshRIT();
      }
    } catch (e, stackTrace) {
      debugPrint('Error button page => ${e.toString()}');
      debugPrint('Error button page stack => ${stackTrace}');
      // masterController.dialogService.defaultDialog(title: 'ERROR', content: );
    }
  }

  void _changeStatusBar(int index) {
    bool isDark = true;

    if ((AppRole.isDriver && index > 2) || (!AppRole.isDriver && index == 1)) {
      isDark = false;
    }

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent, // Untuk Android
        statusBarIconBrightness: isDark ? Brightness.dark : Brightness.light,
        statusBarBrightness: isDark
            ? Brightness.light
            : Brightness.dark, // Untuk iOS
      ),
    );
  }
}

import 'package:cv_rejo/features/home/presentation/controllers/home_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

import '../../core/middlewares/app_role.dart';

class CustomButton {
  /// ===== BASIC BUTTON =====
  static Widget basicButton({
    required String title,
    required VoidCallback onPressed,
    Size? minimumSize,
    Color? color,
    Color? shadowColor,
    Color? textColor,
    BorderSide? side,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        minimumSize: minimumSize,
        foregroundColor: Colors.white,
        backgroundColor: color,
        // shadowColor: shadowColor,
        side: side,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: textColor ?? Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static Widget basicOutlinedButton({
    required String title,
    required VoidCallback onPressed,
    Size? minimumSize,
    Color? color,
    Color? shadowColor,
    Color? textColor,
    BorderSide? side,
  }) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: minimumSize,
        foregroundColor: Colors.white,
        backgroundColor: color,
        // shadowColor: shadowColor,
        side: side,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: textColor ?? Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// ===== DOUBLE BUTTON =====
  static Widget doubleButton({
    required String title1,
    required String title2,
    required Color color1,
    required Color color2,
    required VoidCallback onPressed1,
    required VoidCallback onPressed2,
    bool visible1 = true,
    bool visible2 = true,
    bool visibleSpace = true,
    Size? minimumSize,
    Color? shadowColor,
  }) {
    return Row(
      children: [
        Visibility(
          visible: visible1,
          child: Expanded(
            child: basicButton(
              title: title1,
              color: color1,
              onPressed: onPressed1,
              shadowColor: shadowColor,
              minimumSize: minimumSize,
            ),
          ),
        ),
        Visibility(visible: visibleSpace, child: const SizedBox(width: 10)),
        Visibility(
          visible: visible2,
          child: Expanded(
            child: basicButton(
              title: title2,
              color: color2,
              onPressed: onPressed2,
              shadowColor: shadowColor,
              minimumSize: minimumSize,
            ),
          ),
        ),
      ],
    );
  }

  /// ===== TRIPLE BUTTON =====
  static Widget tripleButton({
    required String title1,
    required String title2,
    required String title3,
    required Color color1,
    required Color color2,
    required Color color3,
    required VoidCallback onPressed1,
    required VoidCallback onPressed2,
    required VoidCallback onPressed3,
    bool isVisible = true,
    Size? minimumSize,
    Size? minimumSize3,
    Color? shadowColor,
  }) {
    return Column(
      children: [
        CustomButton.doubleButton(
          title1: title1,
          title2: title2,
          color1: color1,
          color2: color2,
          onPressed1: onPressed1,
          onPressed2: onPressed2,
          minimumSize: minimumSize,
          shadowColor: shadowColor,
        ),
        Visibility(visible: isVisible, child: const SizedBox(height: 5)),
        Visibility(
          visible: isVisible,
          child: CustomButton.basicButton(
            title: title3,
            color: color3,
            onPressed: onPressed3,
            minimumSize: minimumSize3,
            shadowColor: shadowColor,
          ),
        ),
      ],
    );
  }

  /// ===== BOTTOM BAR STYLE =====
  static Widget bottomBarStyle({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3), // changes position of shadow
          ),
        ],
      ),
      child: child,
    );
  }

  static Widget bottomBarIcon({required HomeController controller}) {
    final pageController = controller.homePageController;

    final List<BottomNavigationBarItem> items = [
      BottomNavigationBarItem(
        icon: Icon(Ionicons.home_outline, color: Color(0xFF8890a0)),
        activeIcon: Icon(Ionicons.home, color: Color(0xFF06823f)),
        label: 'Home',
      ),
      // BottomNavigationBarItem(
      //   icon: Icon(
      //     Ionicons.document_text_outline,
      //     color: Color(0xFF8890a0),
      //   ),
      //   activeIcon: Icon(Ionicons.document_text, color: Color(0xFF06823f)),
      //   label: 'Pesanan',
      // ),
      if (AppRole.isChecker2)
        BottomNavigationBarItem(
          icon: Icon(Ionicons.compass_outline, color: Color(0xFF8890a0)),
          activeIcon: Icon(Ionicons.compass, color: Color(0xFF06823f)),
          label: 'Tracking',
        ),

      if (AppRole.isChecker2)
        BottomNavigationBarItem(
          icon: Icon(Ionicons.git_compare_outline, color: Color(0xFF8890a0)),
          activeIcon: Icon(Ionicons.git_compare, color: Color(0xFF06823f)),
          label: 'Sisipan',
        ),

      if (AppRole.isDriver)
        BottomNavigationBarItem(
          icon: Icon(
            Ionicons.arrow_undo_circle_outline,
            color: Color(0xFF8890a0),
          ),
          activeIcon: Icon(
            Ionicons.arrow_undo_circle,
            color: Color(0xFF06823f),
          ),
          label: 'Retur',
        ),

      if (AppRole.isDriver)
        BottomNavigationBarItem(
          icon: Icon(Ionicons.alert_circle_outline, color: Color(0xFF8890a0)),
          activeIcon: Icon(Ionicons.alert_circle, color: Color(0xFF06823f)),
          label: 'Kendala',
        ),

      if (AppRole.isDriver)
        BottomNavigationBarItem(
          icon: Icon(Ionicons.reader_outline, color: Color(0xFF8890a0)),
          activeIcon: Icon(Ionicons.reader, color: Color(0xFF06823f)),
          label: 'Pesanan',
        ),

      if (AppRole.isDriver)
        BottomNavigationBarItem(
          icon: Icon(Ionicons.clipboard_outline, color: Color(0xFF8890a0)),
          activeIcon: Icon(Ionicons.clipboard, color: Color(0xFF06823f)),
          label: 'Kolektor',
        ),
      BottomNavigationBarItem(
        icon: Icon(Ionicons.person_circle_outline, color: Color(0xFF8890a0)),
        activeIcon: Icon(
          Ionicons.person_circle_sharp,
          color: Color(0xFF06823f),
        ),
        label: 'Profil',
      ),
    ];

    if (items.length < 2) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 60,
      child: BottomNavigationBar(
        // iconSize: 26,
        backgroundColor: Colors.white,
        currentIndex: controller.tabIndex.value,
        selectedItemColor: Color(0xFF06823f),
        unselectedItemColor: Color(0xFFC3C3C3),
        type: BottomNavigationBarType.fixed,
        elevation: 1,
        onTap: (index) {
          pageController.changePage(index);
        },
        items: items,
      ),
    );
  }
}

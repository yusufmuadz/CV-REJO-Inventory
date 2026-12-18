import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SharedHeaderPopup extends StatelessWidget {
  final String title;
  final bool isDisableBack;
  final VoidCallback? onTap;

  const SharedHeaderPopup({
    super.key,
    required this.title,
    this.isDisableBack = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 35),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
        InkWell(
          onTap:
              onTap ??
              () {
                if (isDisableBack) return;
                Get.back();
              },
          child: Container(
            height: 35,
            width: 35,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF3F4F6),
            ),
            child: Icon(Icons.close, size: 20, color: const Color(0xFF4B5563)),
          ),
        ),
      ],
    );
  }
}

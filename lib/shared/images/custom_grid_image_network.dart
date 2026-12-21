import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

import 'custom_image.dart';

class CustomGridImageNetwork extends StatelessWidget {
  final List<String> images;

  const CustomGridImageNetwork({super.key, required this.images});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      itemCount: images.length,
      padding: EdgeInsets.symmetric(horizontal: 16),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final image = images[index];

        if (image.isEmpty) {
          return Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(width: 1, color: Color(0xFFD7C3B4)),
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
            ),
            child: Text('Gambar tidak tersedia', textAlign: TextAlign.center),
          );
        }

        return SizedBox(
          height: 120,
          width: 120,
          child: CustomImage().displayImageNetwork(
            path: image,
            isPreview: true,
            isPadding: false,
          ),
        );
      },
    );
  }
}

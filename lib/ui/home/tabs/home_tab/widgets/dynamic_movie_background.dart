import 'dart:ui';

import 'package:flutter/material.dart';


class DynamicMovieBackground extends StatelessWidget {
  final String? imageUrl;
  final double height;

  const DynamicMovieBackground({
    super.key,
    required this.imageUrl,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final url = imageUrl;
    final hasImage = url != null && url.isNotEmpty;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            switchInCurve: Curves.easeIn,
            switchOutCurve: Curves.easeOut,
            child: hasImage
                ? Image.network(
                    url,
                    
                    key: ValueKey<String>(url),
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: height,
                    errorBuilder: (_, _, _) => Container(
                      color: backgroundColor,
                    ),
                  )
                : Container(
                    color: backgroundColor,
                  ),
          ),

          ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      backgroundColor.withValues(alpha: 0.35),
                      backgroundColor.withValues(alpha: 0.55),
                      backgroundColor,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

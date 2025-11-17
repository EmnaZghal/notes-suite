import 'package:flutter/material.dart';

class TopToast {
  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final overlay = Overlay.of(context);

    if (overlay == null) return;

    final overlayEntry = OverlayEntry(
      builder: (ctx) {
        final media = MediaQuery.maybeOf(ctx);

        final width = media?.size.width ?? 300;

        return Positioned(
          top: 50,
          left: width * 0.05,
          right: width * 0.05,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isError ? Colors.redAccent : Colors.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(overlayEntry);

    Future.delayed(const Duration(seconds: 2), () {
      overlayEntry.remove();
    });
  }
}

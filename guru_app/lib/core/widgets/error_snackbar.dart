import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ErrorSnackbar {
  static void show(BuildContext context, String message, {String? technical}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFD92D20),
        behavior: SnackBarBehavior.floating,
        action: technical != null
            ? SnackBarAction(
                label: 'Copy error',
                textColor: Colors.white,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: technical));
                },
              )
            : null,
      ),
    );
  }

  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF12B76A),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

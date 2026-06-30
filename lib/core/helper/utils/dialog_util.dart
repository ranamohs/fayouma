import 'package:fayouma/core/navigation/navigation.dart';
import 'package:fayouma/core/states/loading_widget.dart';
import 'package:flutter/material.dart';

class DialogUtil {
  static final BuildContext? _context =
      NavigationHelper.navigatorKey.currentContext;
  static void showLoadingDialog(String text) {
    showDialog(
      context: _context!,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LoadingWidget(),
                const SizedBox(height: 20),
                Text(text),
              ],
            ),
          ),
        );
      },
    );
  }

  static void hideLoadingDialog() {
    NavigationHelper.goBack();
  }

  static void showSuccessDialog({
    required String title,
    required String message,
    VoidCallback? onClose,
  }) {
    showDialog(
      context: _context!,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onClose?.call();
                    },
                    icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 80,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    ).then((_) => onClose?.call());
  }
}

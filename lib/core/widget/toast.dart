
import 'package:flutter/material.dart';

import '../../main.dart';
import '../theme/colors.dart';

enum ToastType {
  success,
  error,
  warning,
  info,
}

class Toast {
  static OverlayEntry? _currentToast;

  static void show({
    String? title,
    required String message,
    ToastType type = ToastType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlayState = navigatorKey.currentState?.overlay;

    if (overlayState == null) {
      debugPrint('Overlay not found');
      return;
    }

    _currentToast?.remove();

    final config = _getToastConfig(type);

    final entry = OverlayEntry(
      builder: (_) => _SimpleToast(
        title: title,
        message: message,
        icon: config.icon,
        color: config.color,
      ),
    );

    _currentToast = entry;
    overlayState.insert(entry);

    Future.delayed(duration, () {
      if (_currentToast == entry) {
        entry.remove();
        _currentToast = null;
      }
    });
  }

  static _ToastConfig _getToastConfig(ToastType type) {
    switch (type) {
      case ToastType.success:
        return _ToastConfig(
          color: const Color(0xFF22C55E),
          icon: Icons.check_circle_rounded,
        );

      case ToastType.error:
        return _ToastConfig(
          color: const Color(0xFFEF4444),
          icon: Icons.cancel_rounded,
        );

      case ToastType.warning:
        return _ToastConfig(
          color: const Color(0xFFF59E0B),
          icon: Icons.warning_amber_rounded,
        );

      case ToastType.info:
        return _ToastConfig(
          color: const Color(0xFF3B82F6),
          icon: Icons.info_rounded,
        );
    }
  }
}

class _ToastConfig {
  final Color color;
  final IconData icon;

  _ToastConfig({
    required this.color,
    required this.icon,
  });
}

class _SimpleToast extends StatelessWidget {
  final String? title;
  final String message;
  final Color color;
  final IconData icon;

  const _SimpleToast({
    this.title,
    required this.message,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 12,
      left: 30,
      right: 30,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: primaryAppColor.withValues(alpha: 0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null && title!.trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          title!,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xff111827),
                          ),
                        ),
                      ),

                    Text(
                      message,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                        color: Color(0xff374151),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

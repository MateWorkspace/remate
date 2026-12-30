import 'dart:async';

import 'package:flutter/material.dart';

import '../../theme.dart';

enum RemateToastKind { error, success }

/// Shows a temporary message at the top of the root overlay.
///
/// Only one toast is kept visible at a time; a newer toast replaces the older
/// one. Tap the toast to dismiss it immediately.
abstract final class RemateToast {
  static VoidCallback? _hideActive;

  static void showError(BuildContext context, String message) {
    _show(context: context, message: message, kind: RemateToastKind.error);
  }

  static void showSuccess(BuildContext context, String message) {
    _show(context: context, message: message, kind: RemateToastKind.success);
  }

  static void dismiss() => _hideActive?.call();

  static void _show({
    required BuildContext context,
    required String message,
    required RemateToastKind kind,
  }) {
    if (!context.mounted) return;
    final overlay = Overlay.of(context, rootOverlay: true);
    _hideActive?.call();

    final key = GlobalKey<_RemateToastViewState>();
    late final OverlayEntry entry;
    late final VoidCallback dismiss;
    var closed = false;

    void removeEntry() {
      if (closed) return;
      closed = true;
      if (entry.mounted) entry.remove();
      if (identical(_hideActive, dismiss)) _hideActive = null;
    }

    dismiss = () {
      final state = key.currentState;
      if (state == null) {
        removeEntry();
      } else {
        state.dismiss();
      }
    };

    entry = OverlayEntry(
      builder: (_) => _RemateToastView(
        key: key,
        message: message,
        kind: kind,
        onClosed: removeEntry,
      ),
    );
    _hideActive = dismiss;
    overlay.insert(entry);
  }
}

class _RemateToastView extends StatefulWidget {
  const _RemateToastView({
    super.key,
    required this.message,
    required this.kind,
    required this.onClosed,
  });

  final String message;
  final RemateToastKind kind;
  final VoidCallback onClosed;

  @override
  State<_RemateToastView> createState() => _RemateToastViewState();
}

class _RemateToastViewState extends State<_RemateToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _offset;
  Timer? _timer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _offset = Tween<Offset>(begin: const Offset(0, -0.35), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
        );
    _controller.forward();
    final visibleFor = widget.kind == RemateToastKind.error
        ? const Duration(seconds: 4)
        : const Duration(milliseconds: 2500);
    _timer = Timer(visibleFor, dismiss);
  }

  void dismiss() {
    if (_closing) return;
    _closing = true;
    _timer?.cancel();
    _controller.reverse().whenComplete(() {
      if (mounted) widget.onClosed();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isError = widget.kind == RemateToastKind.error;
    final accent = isError ? RemateColors.powerOff : RemateColors.powerOn;
    final asset = isError
        ? 'lib/presentation/app/shared/assets/surprised.png'
        : 'lib/presentation/app/shared/assets/good.png';

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: SlideTransition(
          position: _offset,
          child: FadeTransition(
            opacity: _controller,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: dismiss,
                      borderRadius: BorderRadius.circular(20),
                      customBorder: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          color: RemateColors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: RemateColors.brown.withValues(alpha: 0.16),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(10, 10, 16, 10),
                          child: Row(
                            children: [
                              _ToastIllustration(
                                asset: asset,
                                width: isError ? 82 : 96,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  widget.message,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: RemateColors.brown,
                                        fontWeight: FontWeight.w600,
                                        height: 1.3,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows only the top half of the character artwork: face, upper body and hand.
class _ToastIllustration extends StatelessWidget {
  const _ToastIllustration({required this.asset, required this.width});

  final String asset;
  final double width;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: 0.5,
        child: Image.asset(
          asset,
          width: width,
          fit: BoxFit.fitWidth,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

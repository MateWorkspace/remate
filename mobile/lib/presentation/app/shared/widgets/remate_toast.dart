import 'dart:async';

import 'package:flutter/material.dart';

import '../../theme.dart';

enum RemateToastKind { error, success }

/// Shows a temporary message at the bottom of the root overlay.
///
/// Only one toast is kept visible at a time; a newer toast replaces the older
/// one. Tap the toast or scroll the page down to dismiss it immediately.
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
    _offset = Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero)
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
      bottom: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        top: false,
        child: SlideTransition(
          position: _offset,
          child: FadeTransition(
            opacity: _controller,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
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
                          border: Border.all(color: accent, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: RemateColors.brown.withValues(alpha: 0.16),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: SizedBox(
                            height: 80,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: isError ? 88 : 108,
                                  child: _ToastIllustration(asset: asset),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      12,
                                      10,
                                      16,
                                      10,
                                    ),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        widget.message,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: RemateColors.brown,
                                              fontWeight: FontWeight.w600,
                                              height: 1.3,
                                            ),
                                      ),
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
      ),
    );
  }
}

/// Fills the toast height with the character's face, upper body and hand.
class _ToastIllustration extends StatelessWidget {
  const _ToastIllustration({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Image.asset(
        asset,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        excludeFromSemantics: true,
      ),
    );
  }
}

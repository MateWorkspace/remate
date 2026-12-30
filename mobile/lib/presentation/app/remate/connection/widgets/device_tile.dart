import 'package:flutter/material.dart';

import '../../../../../domain/models/remate/scanned_device.dart';
import '../../../theme.dart';

class DeviceTile extends StatelessWidget {
  const DeviceTile({
    super.key,
    required this.device,
    required this.selected,
    required this.onTap,
  });

  final ScannedDevice device;
  final bool selected;
  final VoidCallback onTap;

  String get _suffix => device.name.startsWith('remate-')
      ? device.name.substring('remate-'.length)
      : device.name;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? RemateColors.peach : RemateColors.cream,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? RemateColors.brown : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: selected ? RemateColors.brown : RemateColors.peach,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.settings_remote,
                  color: selected ? RemateColors.white : RemateColors.brown,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _suffix,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? RemateColors.brown : RemateColors.tan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

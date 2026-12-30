import 'package:flutter/material.dart';

import '../../../../../domain/models/remate/protocol_view.dart';
import '../../../theme.dart';
import '../layout/remote_layout.dart';
import '../layout/remote_layout_builder.dart';

class DynamicRemote extends StatelessWidget {
  const DynamicRemote({
    super.key,
    required this.protocol,
    required this.state,
    required this.sending,
    required this.onStateChanged,
    required this.onAction,
    required this.onButton,
  });

  final ProtocolView protocol;
  final Map<String, Object?> state;
  final bool sending;
  final void Function(String key, Object? value) onStateChanged;
  final void Function(String key) onAction;
  final void Function(String code) onButton;

  @override
  Widget build(BuildContext context) {
    final layout = buildRemoteLayout(protocol, state);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
            decoration: BoxDecoration(
              color: RemateColors.cream,
              borderRadius: BorderRadius.circular(36),
              border: Border.all(color: RemateColors.peach, width: 2),
              boxShadow: [
                BoxShadow(
                  color: RemateColors.brown.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        protocol.protocol.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: RemateColors.brown,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (sending)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: RemateColors.brown,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  protocol.protocol.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: RemateColors.brown.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 18),
                for (final section in layout.sections)
                  _RemoteSection(
                    section: section,
                    state: state,
                    enabled: !sending,
                    onStateChanged: onStateChanged,
                    onAction: onAction,
                    onButton: onButton,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RemoteSection extends StatelessWidget {
  const _RemoteSection({
    required this.section,
    required this.state,
    required this.enabled,
    required this.onStateChanged,
    required this.onAction,
    required this.onButton,
  });

  final RemoteSectionSpec section;
  final Map<String, Object?> state;
  final bool enabled;
  final void Function(String key, Object? value) onStateChanged;
  final void Function(String key) onAction;
  final void Function(String code) onButton;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            section.title.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: RemateColors.tan,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: section.primary
                ? WrapAlignment.center
                : WrapAlignment.start,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final control in section.controls) _buildControl(control),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControl(RemoteControlSpec control) {
    final value = state[control.key] ?? control.value;
    return switch (control.kind) {
      RemoteControlKind.power => _PowerButton(
        control: control,
        active: value == true,
        enabled: enabled,
        onTap: () => onStateChanged(control.key, !(value == true)),
      ),
      RemoteControlKind.stateToggle => _ToggleButton(
        control: control,
        active: value == true,
        enabled: enabled,
        onTap: () => onStateChanged(control.key, !(value == true)),
      ),
      RemoteControlKind.stateAction => _ActionButton(
        control: control,
        enabled: enabled,
        onTap: () => onAction(control.key),
      ),
      RemoteControlKind.stateOptions => _OptionsControl(
        control: control,
        value: value,
        enabled: enabled,
        onChanged: (next) => onStateChanged(control.key, next),
      ),
      RemoteControlKind.stateNumber => _NumberControl(
        control: control,
        value: value,
        enabled: enabled,
        onChanged: (next) => onStateChanged(control.key, next),
      ),
      RemoteControlKind.button => _RemoteButton(
        control: control,
        enabled: enabled,
        onTap: () => onButton(control.key),
      ),
    };
  }
}

class _PowerButton extends StatelessWidget {
  const _PowerButton({
    required this.control,
    required this.active,
    required this.enabled,
    required this.onTap,
  });

  final RemoteControlSpec control;
  final bool active;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: control.label,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Material(
          color: active ? RemateColors.brown : RemateColors.peach,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: enabled ? onTap : null,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 76,
              height: 76,
              child: Icon(
                Icons.power_settings_new,
                size: 34,
                color: active ? RemateColors.white : RemateColors.brown,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
    required this.control,
    required this.active,
    required this.enabled,
    required this.onTap,
  });

  final RemoteControlSpec control;
  final bool active;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _PillButton(
      label: control.label,
      icon: remoteIconFor(control.key),
      selected: active,
      enabled: enabled,
      onTap: onTap,
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.control,
    required this.enabled,
    required this.onTap,
  });

  final RemoteControlSpec control;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _PillButton(
      label: control.label,
      icon: remoteIconFor(control.key),
      selected: false,
      enabled: enabled,
      onTap: onTap,
    );
  }
}

class _RemoteButton extends StatelessWidget {
  const _RemoteButton({
    required this.control,
    required this.enabled,
    required this.onTap,
  });

  final RemoteControlSpec control;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _PillButton(
      label: control.label,
      icon: remoteIconFor(control.key),
      selected: false,
      enabled: enabled,
      onTap: onTap,
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? RemateColors.white : RemateColors.brown;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Material(
        color: selected ? RemateColors.brown : RemateColors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            constraints: const BoxConstraints(minWidth: 88, minHeight: 50),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? RemateColors.brown : RemateColors.peach,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: foreground),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionsControl extends StatelessWidget {
  const _OptionsControl({
    required this.control,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final RemoteControlSpec control;
  final Object? value;
  final bool enabled;
  final void Function(Object? value) onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            control.label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: RemateColors.brown,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in control.options)
                ChoiceChip(
                  label: Text(_optionLabel(option)),
                  selected: option == value,
                  showCheckmark: false,
                  labelStyle: TextStyle(
                    color: option == value
                        ? RemateColors.white
                        : RemateColors.brown,
                    fontWeight: FontWeight.w600,
                  ),
                  selectedColor: RemateColors.brown,
                  backgroundColor: RemateColors.white,
                  onSelected: enabled ? (_) => onChanged(option) : null,
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _optionLabel(Object? option) {
    if (option == null) return '—';
    final text = option.toString();
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}

class _NumberControl extends StatelessWidget {
  const _NumberControl({
    required this.control,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final RemoteControlSpec control;
  final Object? value;
  final bool enabled;
  final void Function(num value) onChanged;

  @override
  Widget build(BuildContext context) {
    final current = value is num ? value! as num : 0;
    final step = control.step ?? 1;
    final isTemperature = control.key == 'temperature';

    num next(int direction) {
      var target = current + direction * step;
      if (control.minimum != null && target < control.minimum!) {
        target = control.minimum!;
      }
      if (control.maximum != null && target > control.maximum!) {
        target = control.maximum!;
      }
      return target == target.roundToDouble() ? target.toInt() : target;
    }

    String format(num number) {
      final text = number is int || number == number.roundToDouble()
          ? number.round().toString()
          : number.toString();
      final unit = control.unit;
      return unit == null || unit.isEmpty ? text : '$text $unit';
    }

    if (isTemperature) {
      return _TemperatureControl(
        label: control.label,
        value: current,
        enabled: enabled,
        minimum: control.minimum,
        maximum: control.maximum,
        format: format,
        onDecrease: enabled ? () => onChanged(next(-1)) : null,
        onIncrease: enabled ? () => onChanged(next(1)) : null,
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: RemateColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RemateColors.peach),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            control.label,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: RemateColors.brown),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StepButton(
                icon: Icons.remove,
                onTap:
                    enabled &&
                        (control.minimum == null || current > control.minimum!)
                    ? () => onChanged(next(-1))
                    : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  format(current),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: RemateColors.brown,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _StepButton(
                icon: Icons.add,
                onTap:
                    enabled &&
                        (control.maximum == null || current < control.maximum!)
                    ? () => onChanged(next(1))
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TemperatureControl extends StatelessWidget {
  const _TemperatureControl({
    required this.label,
    required this.value,
    required this.enabled,
    required this.minimum,
    required this.maximum,
    required this.format,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String label;
  final num value;
  final bool enabled;
  final double? minimum;
  final double? maximum;
  final String Function(num) format;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: RemateColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: RemateColors.peach),
      ),
      child: Row(
        children: [
          _StepButton(
            icon: Icons.remove,
            large: true,
            onTap: enabled && (minimum == null || value > minimum!)
                ? onDecrease
                : null,
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: RemateColors.brown),
                ),
                const SizedBox(height: 4),
                Text(
                  format(value),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: RemateColors.brown,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          _StepButton(
            icon: Icons.add,
            large: true,
            onTap: enabled && (maximum == null || value < maximum!)
                ? onIncrease
                : null,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, this.onTap, this.large = false});

  final IconData icon;
  final VoidCallback? onTap;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final size = large ? 42.0 : 30.0;
    return Material(
      color: onTap == null ? RemateColors.cream : RemateColors.peach,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: large ? 22 : 17,
            color: onTap == null ? RemateColors.tan : RemateColors.brown,
          ),
        ),
      ),
    );
  }
}

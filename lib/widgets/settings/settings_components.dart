import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_constants.dart';

/// Settings section header with title and optional description
class SettingsSection extends StatelessWidget {
  final String title;
  final String? description;
  final List<Widget> children;
  final EdgeInsets? padding;

  const SettingsSection({
    super.key,
    required this.title,
    this.description,
    required this.children,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(vertical: AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                if (description != null) ...[
                  const SizedBox(height: AppConstants.smallPadding),
                  Text(
                    description!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
            child: Column(
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

/// Settings tile with toggle switch
class SettingsToggleTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;
  final bool enabled;

  const SettingsToggleTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.icon,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: icon != null
          ? Icon(
              icon,
              color: enabled ? AppColors.primary : AppColors.textHint,
            )
          : null,
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: enabled ? AppColors.textPrimary : AppColors.textHint,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: enabled ? AppColors.textSecondary : AppColors.textHint,
              ),
            )
          : null,
      trailing: Switch(
        value: value,
        onChanged: enabled ? onChanged : null,
        activeColor: AppColors.primary,
      ),
      enabled: enabled,
    );
  }
}

/// Settings tile with dropdown selection
class SettingsDropdownTile<T> extends StatelessWidget {
  final String title;
  final String? subtitle;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final IconData? icon;
  final bool enabled;

  const SettingsDropdownTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.items,
    required this.onChanged,
    this.icon,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: icon != null
          ? Icon(
              icon,
              color: enabled ? AppColors.primary : AppColors.textHint,
            )
          : null,
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: enabled ? AppColors.textPrimary : AppColors.textHint,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: enabled ? AppColors.textSecondary : AppColors.textHint,
              ),
            )
          : null,
      trailing: DropdownButton<T>(
        value: value,
        items: items,
        onChanged: enabled ? onChanged : null,
        underline: const SizedBox(),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: enabled ? AppColors.textPrimary : AppColors.textHint,
        ),
      ),
      enabled: enabled,
    );
  }
}

/// Settings tile with slider
class SettingsSliderTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;
  final IconData? icon;
  final bool enabled;
  final String Function(double)? valueFormatter;

  const SettingsSliderTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    required this.onChanged,
    this.icon,
    this.enabled = true,
    this.valueFormatter,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: icon != null
              ? Icon(
                  icon,
                  color: enabled ? AppColors.primary : AppColors.textHint,
                )
              : null,
          title: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: enabled ? AppColors.textPrimary : AppColors.textHint,
            ),
          ),
          subtitle: subtitle != null
              ? Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: enabled ? AppColors.textSecondary : AppColors.textHint,
                  ),
                )
              : null,
          trailing: Text(
            valueFormatter?.call(value) ?? value.toStringAsFixed(1),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: enabled ? AppColors.primary : AppColors.textHint,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: enabled ? onChanged : null,
            activeColor: AppColors.primary,
            inactiveColor: AppColors.textHint,
          ),
        ),
      ],
    );
  }
}

/// Settings tile with navigation arrow
class SettingsNavigationTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final IconData? icon;
  final Widget? trailing;
  final bool enabled;

  const SettingsNavigationTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.icon,
    this.trailing,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: icon != null
          ? Icon(
              icon,
              color: enabled ? AppColors.primary : AppColors.textHint,
            )
          : null,
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: enabled ? AppColors.textPrimary : AppColors.textHint,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: enabled ? AppColors.textSecondary : AppColors.textHint,
              ),
            )
          : null,
      trailing: trailing ??
          Icon(
            Icons.chevron_right,
            color: enabled ? AppColors.textSecondary : AppColors.textHint,
          ),
      onTap: enabled ? onTap : null,
      enabled: enabled,
    );
  }
}

/// Settings tile with text input
class SettingsTextTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? value;
  final String? placeholder;
  final ValueChanged<String> onChanged;
  final IconData? icon;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int? maxLines;

  const SettingsTextTile({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.placeholder,
    required this.onChanged,
    this.icon,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  color: enabled ? AppColors.primary : AppColors.textHint,
                ),
                const SizedBox(width: AppConstants.defaultPadding),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: enabled ? AppColors.textPrimary : AppColors.textHint,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppConstants.smallPadding),
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: enabled ? AppColors.textSecondary : AppColors.textHint,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          TextFormField(
            initialValue: value,
            onChanged: enabled ? onChanged : null,
            enabled: enabled,
            obscureText: obscureText,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: placeholder,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Settings divider
class SettingsDivider extends StatelessWidget {
  const SettingsDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      thickness: 1,
      color: AppColors.border,
    );
  }
}

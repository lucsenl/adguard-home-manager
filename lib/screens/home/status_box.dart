import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:adguard_home_manager/l10n/app_localizations.dart';

import 'package:adguard_home_manager/providers/app_config_provider.dart';

/// Compact status card inspired by AdGuard Home 1.0's bordered surfaces.
class StatusBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isEnabled;

  const StatusBox({
    super.key,
    required this.icon,
    required this.label,
    required this.isEnabled,
  });

  @override
  Widget build(BuildContext context) {
    final appConfigProvider = Provider.of<AppConfigProvider>(context);
    final scheme = Theme.of(context).colorScheme;
    final activeColor = appConfigProvider.useThemeColorForStatus
        ? scheme.primary
        : const Color(0xff67b279);
    final inactiveColor = appConfigProvider.useThemeColorForStatus
        ? scheme.onSurfaceVariant
        : const Color(0xffe9653a);
    final statusColor = isEnabled ? activeColor : inactiveColor;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      width: double.maxFinite,
      height: double.maxFinite,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(icon, color: statusColor, size: 18),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: scheme.onSurface,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            isEnabled ? Icons.check_circle_rounded : Icons.remove_circle_outline_rounded,
            color: statusColor,
            size: 16,
            semanticLabel: isEnabled ? AppLocalizations.of(context)!.enabled : AppLocalizations.of(context)!.disabled,
          ),
        ],
      ),
    );
  }
}

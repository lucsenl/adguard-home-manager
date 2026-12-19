import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:adguard_home_manager/l10n/app_localizations.dart';

import 'package:adguard_home_manager/widgets/line_chart.dart';
import 'package:adguard_home_manager/providers/app_config_provider.dart';

/// AdGuard Home 1.0-inspired metric card: outlined surface and compact chart.
class HomeChart extends StatefulWidget {
  final List<int> data;
  final String label;
  final String primaryValue;
  final String secondaryValue;
  final Color color;
  final int hoursInterval;
  final void Function() onTapTitle;
  final bool isDesktop;

  const HomeChart({
    super.key,
    required this.data,
    required this.label,
    required this.primaryValue,
    required this.secondaryValue,
    required this.color,
    required this.hoursInterval,
    required this.onTapTitle,
    required this.isDesktop,
  });

  @override
  State<HomeChart> createState() => _HomeChartState();
}

class _HomeChartState extends State<HomeChart> {
  bool _isHover = false;

  @override
  Widget build(BuildContext context) {
    final appConfigProvider = Provider.of<AppConfigProvider>(context);
    final scheme = Theme.of(context).colorScheme;
    final isEmpty = widget.data.every((value) => value == 0);
    if (appConfigProvider.hideZeroValues && isEmpty) {
      return const SizedBox.shrink();
    }

    final dateTimes = <DateTime>[];
    var currentDate = DateTime.now().subtract(
      Duration(hours: widget.hoursInterval * widget.data.length),
    );
    for (var i = 0; i < widget.data.length; i++) {
      currentDate = currentDate.add(Duration(hours: widget.hoursInterval));
      dateTimes.add(currentDate);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color ?? scheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: scheme.outlineVariant),
        ),
        padding: EdgeInsets.all(widget.isDesktop ? 16 : 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MouseRegion(
              cursor: isEmpty
                  ? MouseCursor.defer
                  : SystemMouseCursors.click,
              onEnter: (_) => setState(() => _isHover = true),
              onExit: (_) => setState(() => _isHover = false),
              child: InkWell(
                borderRadius: BorderRadius.circular(4),
                onTap: isEmpty ? null : widget.onTapTitle,
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: MediaQuery.textScalerOf(context).scale(14) * 2.6,
                        child: Text(
                        widget.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: _isHover && !isEmpty
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                      ),
                    ),
                    if (!isEmpty)
                      Icon(Icons.chevron_right_rounded,
                          size: 18, color: scheme.onSurfaceVariant),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.primaryValue,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: widget.isDesktop ? 28 : 16,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
            Text(
                widget.secondaryValue,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: widget.color),
              ),
            const SizedBox(height: 8),
            SizedBox(
              height: 60,
              child: isEmpty
                  ? Center(
                      child: Text(
                        AppLocalizations.of(context)!.noData,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                      ),
                    )
                  : CustomLineChart(
                      data: widget.data,
                      color: widget.color,
                      dates: dateTimes,
                      daysInterval: widget.hoursInterval == 24,
                      context: context,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

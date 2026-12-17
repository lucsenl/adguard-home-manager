// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import 'package:adguard_home_manager/l10n/app_localizations.dart';


import 'package:adguard_home_manager/screens/home/server_status.dart';
import 'package:adguard_home_manager/screens/home/top_items/top_items_lists.dart';
import 'package:adguard_home_manager/screens/home/combined_chart.dart';
import 'package:adguard_home_manager/screens/home/appbar.dart';
import 'package:adguard_home_manager/screens/home/fab.dart';
import 'package:adguard_home_manager/screens/home/chart.dart';

import 'package:adguard_home_manager/providers/clients_provider.dart';
import 'package:adguard_home_manager/providers/logs_provider.dart';
import 'package:adguard_home_manager/functions/number_format.dart';
import 'package:adguard_home_manager/constants/enums.dart';
import 'package:adguard_home_manager/providers/status_provider.dart';
import 'package:adguard_home_manager/providers/app_config_provider.dart';
import 'package:adguard_home_manager/functions/snackbar.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final ScrollController scrollController = ScrollController();
  late bool isVisible;

  @override
  initState() {
    final statusProvider = Provider.of<StatusProvider>(context, listen: false);
    statusProvider.getServerStatus(
      withLoadingIndicator: statusProvider.serverStatus != null ? false : true
    );

    final clientsProvider = Provider.of<ClientsProvider>(context, listen: false);
    clientsProvider.fetchClients(updateLoading:  false);

    super.initState();

    isVisible = true;
    scrollController.addListener(() {
      if (scrollController.position.userScrollDirection == ScrollDirection.reverse) {
        if (mounted && isVisible == true) {
          setState(() => isVisible = false);
        }
      } 
      else {
        if (scrollController.position.userScrollDirection == ScrollDirection.forward) {
          if (mounted && isVisible == false) {
            setState(() => isVisible = true);
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final statusProvider = Provider.of<StatusProvider>(context);
    final appConfigProvider = Provider.of<AppConfigProvider>(context);
    final logsProvider = Provider.of<LogsProvider>(context);

    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            NestedScrollView(
              controller: scrollController,
              headerSliverBuilder: (context, innerBoxIsScrolled) => [
                SliverOverlapAbsorber(
                  handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
                  sliver: HomeAppBar(innerBoxScrolled: innerBoxIsScrolled,)
                )
              ], 
              body: SafeArea(
                top: false,
                bottom: false,
                child: Builder(
                  builder: (context) => RefreshIndicator(
                    color: Theme.of(context).colorScheme.primary,
                    displacement: 110,
                    onRefresh: () async {
                      final result = await statusProvider.getServerStatus();
                      if (mounted && result == false) {
                        showSnackbar(
                          appConfigProvider: appConfigProvider, 
                          label: AppLocalizations.of(context)!.serverStatusNotRefreshed, 
                          color: Colors.red
                        );
                      }
                    },
                    child: CustomScrollView(
                      slivers: [
                        SliverOverlapInjector(
                          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
                        ),
                        if (statusProvider.loadStatus == LoadStatus.loading) SliverFillRemaining(
                          child: SizedBox(
                            width: double.maxFinite,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const CircularProgressIndicator(),
                                const SizedBox(height: 30),
                                Text(
                                  AppLocalizations.of(context)!.loadingStatus,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 22,
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                )
                              ],
                            ),
                          )
                        ),
                        if (statusProvider.loadStatus == LoadStatus.loaded) SliverList.list(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                              child: Card(
                                margin: EdgeInsets.zero,
                                child: ExpansionTile(
                                  title: Text(AppLocalizations.of(context)!.serverStatus),
                                  leading: Icon(statusProvider.serverStatus!.generalEnabled
                                    ? Icons.gpp_good_rounded : Icons.gpp_bad_rounded),
                                  children: [
                                    ServerStatusWidget(serverStatus: statusProvider.serverStatus!),
                                  ],
                                ),
                              ),
                            ),
                            if (appConfigProvider.combinedChartHome == false) Wrap(
                              children: [
                                FractionallySizedBox(
                                  widthFactor: width >= 1024 ? 0.25 : 0.5,
                                  child: HomeChart(
                                    data: statusProvider.serverStatus!.stats.dnsQueries, 
                                    label: AppLocalizations.of(context)!.dnsQueries, 
                                    primaryValue: intFormat(statusProvider.serverStatus!.stats.numDnsQueries, Platform.localeName), 
                                    secondaryValue: "${doubleFormat(statusProvider.serverStatus!.stats.avgProcessingTime*1000, Platform.localeName)} ms",
                                    color: const Color(0xff5b5b5b),
                                    hoursInterval: statusProvider.serverStatus!.stats.timeUnits == "days" ? 24 : 1,
                                    onTapTitle: () {
                                      logsProvider.setSelectedResultStatus(
                                        value: "all",
                                        refetch: true
                                      );
                                      logsProvider.filterLogs();
                                      appConfigProvider.setSelectedScreen(2);
                                    },
                                    isDesktop: width >= 768,
                                  ),
                                ),
                                FractionallySizedBox(
                                  widthFactor: width >= 1024 ? 0.25 : 0.5,
                                  child: HomeChart(
                                    data: statusProvider.serverStatus!.stats.blockedFiltering, 
                                    label: AppLocalizations.of(context)!.blockedFilters, 
                                    primaryValue: intFormat(statusProvider.serverStatus!.stats.numBlockedFiltering, Platform.localeName), 
                                    secondaryValue: "${statusProvider.serverStatus!.stats.numDnsQueries > 0 ? doubleFormat((statusProvider.serverStatus!.stats.numBlockedFiltering/statusProvider.serverStatus!.stats.numDnsQueries)*100, Platform.localeName) : 0}%",
                                    color: Theme.of(context).brightness == Brightness.dark ? const Color(0xfff67247) : const Color(0xffe9653a),
                                    hoursInterval: statusProvider.serverStatus!.stats.timeUnits == "days" ? 24 : 1,
                                    onTapTitle: () {
                                      logsProvider.setSelectedResultStatus(
                                        value: "blocked",
                                        refetch: true
                                      );
                                      appConfigProvider.setSelectedScreen(2);
                                    },
                                    isDesktop: width >= 768,
                                  ),
                                ),
                                FractionallySizedBox(
                                  widthFactor: width >= 1024 ? 0.25 : 0.5,
                                  child: HomeChart(
                                    data: statusProvider.serverStatus!.stats.replacedSafebrowsing, 
                                    label: AppLocalizations.of(context)!.malwarePhishingBlocked, 
                                    primaryValue: intFormat(statusProvider.serverStatus!.stats.numReplacedSafebrowsing, Platform.localeName), 
                                    secondaryValue: "${statusProvider.serverStatus!.stats.numDnsQueries > 0 ? doubleFormat((statusProvider.serverStatus!.stats.numReplacedSafebrowsing/statusProvider.serverStatus!.stats.numDnsQueries)*100, Platform.localeName) : 0}%",
                                    color: const Color(0xffd58500),
                                    hoursInterval: statusProvider.serverStatus!.stats.timeUnits == "days" ? 24 : 1,
                                    onTapTitle: () {
                                      logsProvider.setSelectedResultStatus(
                                        value: "blocked_safebrowsing",
                                        refetch: true
                                      );
                                      appConfigProvider.setSelectedScreen(2);
                                    },
                                    isDesktop: width >= 768,
                                  ),
                                ),
                                FractionallySizedBox(
                                  widthFactor: width >= 1024 ? 0.25 : 0.5,
                                  child: HomeChart(
                                    data: statusProvider.serverStatus!.stats.replacedParental, 
                                    label: AppLocalizations.of(context)!.blockedAdultWebsites, 
                                    primaryValue: intFormat(statusProvider.serverStatus!.stats.numReplacedParental, Platform.localeName), 
                                    secondaryValue: "${statusProvider.serverStatus!.stats.numDnsQueries > 0 ? doubleFormat((statusProvider.serverStatus!.stats.numReplacedParental/statusProvider.serverStatus!.stats.numDnsQueries)*100, Platform.localeName) : 0}%",
                                    color: const Color(0xffa870b2),
                                    hoursInterval: statusProvider.serverStatus!.stats.timeUnits == "days" ? 24 : 1,
                                    onTapTitle: () {
                                      logsProvider.setSelectedResultStatus(
                                        value: "blocked_parental",
                                        refetch: true
                                      );
                                      logsProvider.filterLogs();
                                      appConfigProvider.setSelectedScreen(2);
                                    },
                                    isDesktop: width >= 768,
                                  ),
                                ),             
                              ],
                            ),

                            if (appConfigProvider.combinedChartHome == true) const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: CombinedHomeChart(),
                            ),
                                  
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                              child: Card(
                                margin: EdgeInsets.zero,
                                child: Column(
                                  children: [
                                    ListTile(title: Text(AppLocalizations.of(context)!.statistics,
                                      style: Theme.of(context).textTheme.titleMedium)),
                                    for (final entry in <MapEntry<String, String>>[
                                      MapEntry(AppLocalizations.of(context)!.dnsQueries, intFormat(statusProvider.serverStatus!.stats.numDnsQueries, Platform.localeName)),
                                      MapEntry(AppLocalizations.of(context)!.blockedFilters, intFormat(statusProvider.serverStatus!.stats.numBlockedFiltering, Platform.localeName)),
                                      MapEntry(AppLocalizations.of(context)!.malwarePhishingBlocked, intFormat(statusProvider.serverStatus!.stats.numReplacedSafebrowsing, Platform.localeName)),
                                      MapEntry(AppLocalizations.of(context)!.blockedAdultWebsites, intFormat(statusProvider.serverStatus!.stats.numReplacedParental, Platform.localeName)),
                                      MapEntry(AppLocalizations.of(context)!.blockedSafeSearchRow, intFormat(statusProvider.serverStatus!.stats.numReplacedSafesearch, Platform.localeName)),
                                    ])
                                      ListTile(dense: true, title: Text(entry.key), trailing: Text(entry.value)),
                                  ],
                                ),
                              ),
                            ),
                            TopItemsLists(order: appConfigProvider.homeTopItemsOrder),

                            const SizedBox(height: 16),
                          ],
                        ),
                        if (statusProvider.loadStatus == LoadStatus.error) SliverFillRemaining(
                          child: SizedBox(
                            width: double.maxFinite,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.error,
                                  color: Colors.red,
                                  size: 50,
                                ),
                                const SizedBox(height: 30),
                                Text(
                                  AppLocalizations.of(context)!.errorLoadServerStatus,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 22,
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                )
                              ],
                            ),
                          )
                        ),
                      ],
                    )
                  ),
                )
              )
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 100),
              curve: Curves.easeInOut,
              bottom: isVisible == true ?
                appConfigProvider.showingSnackbar
                  ? 70 
                  : 20
                : -70,
              right: 20,
              child: const HomeFab() 
            ),
          ],
        ),
      ),
    );
  }
}
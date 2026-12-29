// File purpose: Holds the main navigation tabs and refreshes the unread chat count.

import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/claimlens_logo.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/workspace_service.dart';
import 'dashboard_screen.dart';
import 'history_screen.dart';
import 'new_claim_screen.dart';
import 'profile_screen.dart';
import 'workspace_screens.dart';
import '../services/push_service.dart';
import 'claim_details_screen.dart';
import 'chat_screen.dart';

// Defines the app shell used in this part of the app.
class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

// Keeps the changing values and actions for this screen or widget.
class _AppShellState extends State<AppShell> {
  int index = 0, unread = 0;
  Timer? timer;
  PushService? push;
  final Map<int, Widget> pages = {};
  // Prepare this screen once when it opens and start any initial loading or listeners.
  @override
  void initState() {
    super.initState();
    refreshBadge();
    push = PushService(context.read<AuthProvider>().client);
    push!.initialise(onOpen: (reference) {
      if (mounted) {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => ClaimDetailsScreen(reference: reference)));
      }
    });
    timer = Timer.periodic(const Duration(seconds: 30), (_) => refreshBadge());
  }

  // Reload the unread conversation count shown on the chat tab.
  Future<void> refreshBadge() async {
    try {
      final result =
          await workspaceApi(context).get<List<dynamic>>('/notifications');
      if (mounted) {
        setState(
            () => unread = result.data!.where((r) => r['read'] != true).length);
      }
    } catch (_) {/* The notifications page provides errors and retry. */}
  }

  // Release controllers, timers, or listeners owned by this screen when it closes.
  @override
  void dispose() {
    timer?.cancel();
    push?.dispose();
    super.dispose();
  }

  // Build the visible layout from the current values and connect its user actions.
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user!;
    final client = user.isClient;
    final chat = canUseChat(user.role);
    pages.putIfAbsent(
        index,
        () => switch (index) {
              0 => const DashboardScreen(),
              1 => const HistoryScreen(),
              2 => client
                  ? const NotificationsScreen()
                  : HistoryScreen(reviewOnly: !user.isFinance),
              3 => client ? const ProfileScreen() : const WorkspaceMenuScreen(),
              _ => const SizedBox.shrink(),
            });
    return Scaffold(
      appBar: index == 0
          ? AppBar(
              title: Row(children: [
                const ClaimLensLogo(size: 28),
                const SizedBox(width: 10),
                const Flexible(
                    child: Text('ClaimLens',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w900)))
              ]),
              actions: [
                  if (MediaQuery.sizeOf(context).width >= 390 &&
                      MediaQuery.textScalerOf(context).scale(14) < 20)
                    Tooltip(
                        message: friendlyLabel(user.role),
                        child: Chip(
                            label: Text(
                                client ? 'Client' : friendlyLabel(user.role),
                                style:
                                    Theme.of(context).textTheme.labelSmall))),
                  IconButton(
                      tooltip: 'Notifications',
                      icon: Badge(
                          isLabelVisible:
                              unread > 0 && user.notificationsEnabled,
                          label: Text('$unread'),
                          child: const Icon(Icons.notifications_outlined)),
                      onPressed: () async {
                        await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const NotificationsScreen()));
                        await refreshBadge();
                      })
                ])
          : null,
      body: IndexedStack(
          index: index,
          children: List.generate(
              chat ? 5 : 4,
              (i) => i == 4
                  ? ChatInboxScreen(active: index == 4)
                  : pages[i] ?? const SizedBox.shrink())),
      floatingActionButton: client && index < 2
          ? FloatingActionButton.extended(
              heroTag: 'new-claim',
              onPressed: () async {
                await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const NewClaimScreen()));
                if (mounted) {
                  setState(() {
                    pages.remove(0);
                    pages.remove(1);
                  });
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('New claim'))
          : null,
      bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (v) => setState(() {
                index = v;
                pages.remove(v);
              }),
          destinations: [
            const NavigationDestination(
                icon: Icon(Icons.space_dashboard_outlined),
                selectedIcon: Icon(Icons.space_dashboard),
                label: 'Overview'),
            const NavigationDestination(
                icon: Icon(Icons.folder_outlined),
                selectedIcon: Icon(Icons.folder),
                label: 'Claims'),
            NavigationDestination(
                icon: Icon(client
                    ? Icons.notifications_outlined
                    : Icons.fact_check_outlined),
                label: client
                    ? 'Updates'
                    : user.isFinance
                        ? 'Payments'
                        : 'Review'),
            NavigationDestination(
                icon: Icon(
                    client ? Icons.person_outline : Icons.grid_view_outlined),
                label: client ? 'Account' : 'Workspace'),
            if (chat)
              const NavigationDestination(
                  icon: Icon(Icons.chat_bubble_outline),
                  selectedIcon: Icon(Icons.chat_bubble),
                  label: 'Chats'),
          ]),
    );
  }
}

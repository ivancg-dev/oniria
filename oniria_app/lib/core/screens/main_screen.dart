import 'package:flutter/material.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import '../models/app_user.dart';
import '../services/session_service.dart';
import '../state/entry_store.dart';
import '../theme/app_colors.dart';
import '../widgets/app_lock_gate.dart';
import 'auth/login_screen.dart';
import 'calendar/calendar_screen.dart';
import 'entry/entries_screen.dart';
import 'entry/entry_form_screen.dart';
import 'home/home_tab.dart';
import 'settings/settings_screen.dart';
import 'stats/stats_screen.dart';

/// Contenedor principal autenticado con navegacion inferior y estado compartido.
class MainScreen extends StatefulWidget {
  final AppUser user;

  const MainScreen({super.key, required this.user});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final EntryStore _entryStore;
  late final List<Widget> _pages;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _entryStore = EntryStore();
    _pages = [
      HomeTab(user: widget.user, store: _entryStore),
      EntriesScreen(store: _entryStore),
      CalendarScreen(store: _entryStore),
      StatsScreen(store: _entryStore),
      SettingsScreen(user: widget.user),
    ];
    SessionService.authState.addListener(_handleAuthState);
    _entryStore.initialize();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showSavedDraftPromptIfNeeded();
    });
  }

  void _handleAuthState() {
    if (SessionService.authState.value != false || !mounted) {
      return;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  void dispose() {
    SessionService.authState.removeListener(_handleAuthState);
    _entryStore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppLockGate(
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _pages),
        floatingActionButton: FloatingActionButton(
          tooltip: l10n.newEntry,
          backgroundColor: AppColors.gold,
          foregroundColor: Colors.black,
          onPressed: _openNewEntry,
          child: const Icon(Icons.add),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: AppColors.card,
          selectedItemColor: AppColors.gold,
          unselectedItemColor: AppColors.mutedText,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              label: l10n.home,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.menu_book_outlined),
              label: l10n.entries,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.calendar_month_outlined),
              label: l10n.calendar,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.bar_chart_outlined),
              label: l10n.stats,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings_outlined),
              label: l10n.settings,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openNewEntry() async {
    final shouldContinueDraft = await _handleExistingDraft();

    if (!mounted || shouldContinueDraft == false) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EntryFormScreen(store: _entryStore)),
    );
  }

  Future<void> _showSavedDraftPromptIfNeeded() async {
    await _handleExistingDraft(showOnlyWhenFound: true);
  }

  Future<bool?> _handleExistingDraft({bool showOnlyWhenFound = false}) async {
    final draft = await SessionService.getEntryDraft();
    if (!mounted || draft == null || draft.isEmpty) {
      return showOnlyWhenFound ? null : true;
    }

    final action = await showDialog<_DraftAction>(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext)!;

        return AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(l10n.savedDraftTitle),
          content: Text(l10n.savedDraftMessage),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, _DraftAction.discard),
              child: Text(l10n.discardDraft),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, _DraftAction.continueEditing),
              child: Text(l10n.continueEditing),
            ),
          ],
        );
      },
    );

    if (!mounted) {
      return null;
    }

    if (action == _DraftAction.discard) {
      await SessionService.clearEntryDraft();
      return showOnlyWhenFound ? false : true;
    }

    if (action == _DraftAction.continueEditing) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => EntryFormScreen(store: _entryStore)),
      );
      return false;
    }

    return showOnlyWhenFound ? null : false;
  }
}

/// Acciones posibles cuando existe un borrador guardado.
enum _DraftAction { continueEditing, discard }

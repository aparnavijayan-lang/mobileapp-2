import 'package:material_ui/material_ui.dart';

import '../models/history_entry.dart';
import '../models/pet_type.dart';
import '../models/plant.dart';
import '../screens/emergency_screen.dart';
import '../screens/home_screen.dart';
import '../screens/scan_screen.dart';
import '../screens/search_screen.dart';
import '../services/favorites_service.dart';
import '../services/history_service.dart';
import '../services/plant_database.dart';
import '../services/preferences_service.dart';
import '../theme/app_styles.dart';

/// Top-level navigation tabs for PlantSafePet.
enum AppTab {
  home(
    label: 'Home',
    title: 'PlantSafePet',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
  ),
  scan(
    label: 'Scan',
    title: 'Scan Plant',
    icon: Icons.qr_code_scanner_outlined,
    selectedIcon: Icons.qr_code_scanner_rounded,
  ),
  search(
    label: 'Search',
    title: 'Search Plants',
    icon: Icons.search_outlined,
    selectedIcon: Icons.search_rounded,
  ),
  emergency(
    label: 'Emergency',
    title: 'Emergency Help',
    icon: Icons.emergency_outlined,
    selectedIcon: Icons.emergency_rounded,
  );

  const AppTab({
    required this.label,
    required this.title,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final String title;
  final IconData icon;
  final IconData selectedIcon;
}

/// Responsive navigation shell switching between a bottom [NavigationBar]
/// on compact widths and a side [NavigationRail] on medium/expanded widths,
/// while holding the persistent selected-pet state shared across tabs.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    this.initialIndex = 0,
    this.preferencesService = const PreferencesService(),
    this.historyService = const HistoryService(),
    this.favoritesService = const FavoritesService(),
  });

  final int initialIndex;
  final PreferencesService preferencesService;
  final HistoryService historyService;
  final FavoritesService favoritesService;

  static const double railBreakpoint = 640;
  static const double extendedRailBreakpoint = 1000;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _selectedIndex =
      widget.initialIndex.clamp(0, AppTab.values.length - 1);
  PetType _selectedPet = .dogs;
  List<HistoryEntry> _history = const [];
  Set<String> _favoriteIds = const {};
  List<Plant> _allPlants = const [];
  ReminderSettings _reminderSettings = const ReminderSettings();
  String _savedApiKey = '';

  @override
  void initState() {
    super.initState();
    _loadSavedState();
  }

  Future<void> _loadSavedState() async {
    final saved = await widget.preferencesService.loadSelectedPet();
    final reminders = await widget.preferencesService.loadReminderSettings();
    final apiKey = await widget.preferencesService.loadPlantNetApiKey();
    if (!mounted) return;
    setState(() {
      _selectedPet = saved;
      _reminderSettings = reminders;
      _savedApiKey = apiKey;
    });

    final history = await widget.historyService.loadHistory();
    final favorites = await widget.favoritesService.loadFavoriteIds();
    final plants = await PlantDatabase().load();
    if (!mounted) return;
    setState(() {
      _history = history;
      _favoriteIds = favorites;
      _allPlants = plants;
    });
  }

  Future<void> _toggleFavorite(String plantId) async {
    final updated = await widget.favoritesService.toggleFavorite(plantId);
    if (!mounted) return;
    setState(() {
      _favoriteIds = updated;
    });
  }

  Future<void> _recordHistory(HistoryEntry entry) async {
    final updated = await widget.historyService.addEntry(entry);
    if (!mounted) return;
    setState(() {
      _history = updated;
    });
  }

  Future<void> _onSelectPet(PetType petType) async {
    if (petType == _selectedPet) return;
    setState(() {
      _selectedPet = petType;
    });
    await widget.preferencesService.saveSelectedPet(petType);
  }

  Future<void> _updateReminders(ReminderSettings settings) async {
    setState(() {
      _reminderSettings = settings;
    });
    await widget.preferencesService.saveReminderSettings(settings);
  }

  Future<void> _saveApiKey(String apiKey) async {
    setState(() {
      _savedApiKey = apiKey.trim();
    });
    await widget.preferencesService.savePlantNetApiKey(apiKey);
  }

  void _onSelectTab(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentTab = AppTab.values[_selectedIndex];
    final screens = <Widget>[
      HomeScreen(
        selectedPet: _selectedPet,
        onSelectPet: _onSelectPet,
        onNavigate: _onSelectTab,
        recentHistory: _history,
        favoritePlants: _allPlants
            .where((p) => _favoriteIds.contains(p.id))
            .toList(growable: false),
        reminderSettings: _reminderSettings,
        onUpdateReminders: _updateReminders,
        savedApiKey: _savedApiKey,
        onSaveApiKey: _saveApiKey,
      ),
      ScanScreen(
        selectedPet: _selectedPet,
        savedApiKey: _savedApiKey,
        onRecordHistory: _recordHistory,
      ),
      SearchScreen(
        selectedPet: _selectedPet,
        onSelectPet: _onSelectPet,
        onRecordHistory: _recordHistory,
        favoriteIds: _favoriteIds,
        onToggleFavorite: _toggleFavorite,
      ),
      EmergencyScreen(selectedPet: _selectedPet),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= AppShell.railBreakpoint;
        final extendRail =
            constraints.maxWidth >= AppShell.extendedRailBreakpoint;
        final content = SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: IndexedStack(
                index: _selectedIndex,
                children: screens,
              ),
            ),
          ),
        );

        if (useRail) {
          final colorScheme = Theme.of(context).colorScheme;
          return Scaffold(
            appBar: AppBar(title: Text(currentTab.title)),
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _onSelectTab,
                  extended: extendRail,
                  backgroundColor: colorScheme.surface,
                  indicatorColor: colorScheme.primaryContainer,
                  leading: Padding(
                    padding: const .symmetric(vertical: AppSpacing.xs),
                    child: Icon(
                      Icons.eco_rounded,
                      color: colorScheme.primary,
                      size: 28,
                    ),
                  ),
                  destinations: [
                    for (final tab in AppTab.values)
                      NavigationRailDestination(
                        icon: Icon(tab.icon),
                        selectedIcon: Icon(tab.selectedIcon),
                        label: Text(tab.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: content),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text(currentTab.title)),
          body: content,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onSelectTab,
            destinations: [
              for (final tab in AppTab.values)
                NavigationDestination(
                  icon: Icon(tab.icon),
                  selectedIcon: Icon(tab.selectedIcon),
                  label: tab.label,
                ),
            ],
          ),
        );
      },
    );
  }
}

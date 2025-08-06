import 'package:flutter/material.dart';
import 'package:edc_frontline/utils/app_router.dart';
import 'package:edc_frontline/services/user_service.dart';
import 'package:edc_frontline/services/studio_config_service.dart';
import 'package:edc_frontline/services/season_service.dart';
import 'package:edc_frontline/models/studio_config.dart';
import 'package:edc_frontline/models/season.dart';
import 'package:edc_frontline/models/dance.dart';
import 'package:collection/collection.dart';
import 'package:edc_frontline/widgets/season_summary_card.dart';
import 'package:edc_frontline/widgets/dance_section.dart';
import 'package:edc_frontline/widgets/dancer_section.dart';
import 'package:edc_frontline/services/dance_service.dart';
import 'package:edc_frontline/services/dancer_service.dart';
import 'package:edc_frontline/services/choreographer_service.dart';
import 'package:edc_frontline/models/dancer.dart';
import 'package:edc_frontline/utils/global_drag_state.dart';
import 'package:provider/provider.dart';


import 'dart:async';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final UserService _userService = UserService();
  final StudioConfigService _studioConfigService = StudioConfigService();
  late SeasonService _seasonService;
  DanceService _danceService = DanceService(studioId: '', seasonId: '');
  DancerService _dancerService = DancerService(studioId: '', seasonId: '');
  ChoreographerService _choreographerService = ChoreographerService(studioId: '', seasonId: '');

  String? _currentStudioId;
  List<StudioConfig> _studioConfigs = [];
  String? _activeSeasonId;
  List<Season> _seasons = [];
  List<Dance> _dances = [];
  List<Dancer> _dancers = [];

  late ExpansibleController _seasonExpansionTileController;
  StreamSubscription? _danceSubscription;
  StreamSubscription? _dancerSubscription;
  
  final GlobalKey<DanceSectionState> _danceSectionKey = GlobalKey<DanceSectionState>();

  @override
  void initState() {
    super.initState();
    _seasonExpansionTileController = ExpansibleController();
    _listenToStudioConfigs();
    // Initialize services with dummy values, they will be updated in _listenToSeasons
    _danceService = DanceService(studioId: '', seasonId: '');
    _dancerService = DancerService(studioId: '', seasonId: '');
    _choreographerService = ChoreographerService(studioId: '', seasonId: '');
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _listenToStudioConfigs() {
    _studioConfigService.getStudioConfigsForCurrentUser().listen((configs) {
      setState(() {
        _studioConfigs = configs;
        if (_currentStudioId == null && _studioConfigs.isNotEmpty) {
          _currentStudioId = _studioConfigs.first.id;
          _listenToSeasons(_currentStudioId!);
        } else if (_currentStudioId != null && !_studioConfigs.any((config) => config.id == _currentStudioId)) {
          // Current studio was deleted, pick the first one or set to null
          _currentStudioId = _studioConfigs.isNotEmpty ? _studioConfigs.first.id : null;
          if (_currentStudioId != null) {
            _listenToSeasons(_currentStudioId!);
          } else {
            _seasons = [];
            _activeSeasonId = null;
            _updateServiceInstances(); // Update services when studio becomes null
          }
        } else if (_currentStudioId != null) {
          // Current studio still exists, ensure seasons are updated
          _listenToSeasons(_currentStudioId!);
        }
      });
    });
  }

  void _listenToSeasons(String studioId) {
    _seasonService = SeasonService(studioId: studioId);
    _updateServiceInstances(); // Update services when season changes

    _seasonService.getSeasons().listen((seasons) {
      setState(() {
        _seasons = seasons;
        final activeSeason = _seasons.firstWhereOrNull((s) => s.isActive);
        _activeSeasonId = activeSeason?.id;
        _updateServiceInstances(); // Update services when active season changes
        _listenToDancesAndDancers();
      });
    });
  }

  void _updateServiceInstances() {
    _danceService = DanceService(studioId: _currentStudioId ?? '', seasonId: _activeSeasonId ?? '');
    _dancerService = DancerService(studioId: _currentStudioId ?? '', seasonId: _activeSeasonId ?? '');
    _choreographerService = ChoreographerService(studioId: _currentStudioId ?? '', seasonId: _activeSeasonId ?? '');
  }

  void _listenToDancesAndDancers() {
    _danceSubscription?.cancel();
    _dancerSubscription?.cancel();

    if (_currentStudioId != null && _activeSeasonId != null) {
      _danceSubscription = _danceService.getDances().listen((dances) {
        setState(() {
          _dances = dances;
        });
      });

      _dancerSubscription = _dancerService.getDancers().listen((dancers) {
        setState(() {
          _dancers = dancers;
        });
      });
    }
  }

  void _selectStudio(String? studioId) {
    setState(() {
      _currentStudioId = studioId;
      _activeSeasonId = null; // Reset active season when studio changes
      if (studioId != null) {
        _listenToSeasons(studioId);
      } else {
        _seasons = [];
        _updateServiceInstances(); // Update services when studio becomes null
      }
    });
  }

  void _selectSeason(String seasonId) {
    _seasonService.setActiveSeason(seasonId);
    setState(() {
      _activeSeasonId = seasonId;
    });
    _updateServiceInstances(); // Update services when season changes
    _seasonExpansionTileController.collapse();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _studioConfigs.firstWhereOrNull((config) => config.id == _currentStudioId)?.studioName ??
              'EDC FrontLine Dashboard',
        ),
      ),
      drawer: Drawer(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: <Widget>[
                  DrawerHeader(
                    decoration: const BoxDecoration(
                      color: Colors.indigo,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'EDC FrontLine',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                          ),
                        ),
                        const SizedBox(height: 10),
                        DropdownButton<String>(
                          value: _currentStudioId,
                          hint: const Text('Select Studio', style: TextStyle(color: Colors.white)),
                          dropdownColor: Colors.indigo[700],
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              _selectStudio(newValue);
                            }
                          },
                          items: _studioConfigs.map<DropdownMenuItem<String>>((StudioConfig config) {
                            return DropdownMenuItem<String>(
                              value: config.id,
                              child: Text(config.studioName),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  ExpansionTile(
                    controller: _seasonExpansionTileController,
                    leading: const Icon(Icons.calendar_today),
                    title: Text(_activeSeasonId != null
                        ? _seasons
                            .firstWhere((season) => season.id == _activeSeasonId)
                            .name
                        : 'Seasons'),
                    onExpansionChanged: (isExpanded) {
                      if (!isExpanded && _activeSeasonId == null) {
                        // If the season dropdown is collapsed and no season is active,
                        // close the drawer.
                        _seasonExpansionTileController.collapse();
                      }
                    },
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 16.0),
                        child: Column(
                          children: [
                            ListTile(
                              title: const Text('Add New Season'),
                              leading: const Icon(Icons.add),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.pushNamed(context, AppRouter.seasonFormRoute,
                                    arguments: {'studioId': _currentStudioId!});
                              },
                            ),
                            ..._seasons.map((season) {
                              return ListTile(
                                title: Text(season.name),
                                leading: Icon(
                                  season.isActive
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  color: season.isActive ? Colors.green : null,
                                ),
                                onTap: () {
                                  _selectSeason(season.id);
                                },
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (_currentStudioId != null && _activeSeasonId != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 16.0),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.people),
                            title: const Text('Dancers'),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.pushNamed(context, AppRouter.dancerListRoute,
                                  arguments: {
                                    'studioId': _currentStudioId!,
                                    'seasonId': _activeSeasonId!,
                                  });
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.music_note),
                            title: const Text('Dances'),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.pushNamed(context, AppRouter.danceListRoute,
                                  arguments: {
                                    'studioId': _currentStudioId!,
                                    'seasonId': _activeSeasonId!,
                                  });
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.person_add),
                            title: const Text('Choreographers'),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.pushNamed(
                                  context, AppRouter.choreographerListRoute,
                                  arguments: {
                                    'studioId': _currentStudioId!,
                                    'seasonId': _activeSeasonId!,
                                  });
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.share),
                            title: const Text('Share/Generate PDF'),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.pushNamed(context, AppRouter.shareRoute,
                                  arguments: {
                                    'studioId': _currentStudioId!,
                                    'seasonId': _activeSeasonId!,
                                  });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              children: [
                if (_currentStudioId != null)
                  ListTile(
                    leading: const Icon(Icons.settings),
                    title: const Text('Studio Configuration'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRouter.studioConfigRoute,
                          arguments: {'studioId': _currentStudioId!});
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.add_business),
                  title: const Text('Add New Studio'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, AppRouter.studioSetupRoute);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Logout'),
                  onTap: () async {
                    final navigator = Navigator.of(context);
                    await _userService.signOut();
                    navigator.pushReplacementNamed(AppRouter.loginRoute);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      body: DragTarget<Object>( // Changed to Object to accept both Dancer and DancerDragData
        onWillAcceptWithDetails: (details) {
          if (details.data is Dancer) {
            // This is a dancer from the DancerSection, we don't want to remove it globally
            return false;
          } else if (details.data is DancerDragData) {
            // This is a dancer from a DanceCard, we want to allow removal
            return (details.data as DancerDragData).danceId?.isNotEmpty ?? false;
          }
          return false;
        },
        onAcceptWithDetails: (details) async {
          Provider.of<GlobalDragState>(context, listen: false).isDancerBeingDragged = false; // Reset global drag state on successful accept
          if (details.data is DancerDragData) {
            final dancer = (details.data as DancerDragData).dancer;
            final danceId = (details.data as DancerDragData).danceId;

            // Find the dance from which the dancer is being removed
            final danceToUpdate = _dances.firstWhereOrNull((d) => d.id == danceId);

            if (danceToUpdate != null) {
              // Create a new list of dancer IDs, excluding the removed dancer
              final updatedDancerIds = List<String>.from(danceToUpdate.dancerIds);
              updatedDancerIds.remove(dancer.id);

              // Update the dance in Firestore
              final updatedDance = danceToUpdate.copyWith(dancerIds: updatedDancerIds);
              await _danceService.updateDance(updatedDance);

              // Optionally, show a confirmation message
              if (!mounted) return;
              final messenger = ScaffoldMessenger.of(context);
              messenger.showSnackBar(
                SnackBar(content: Text('${dancer.name} removed from ${danceToUpdate.title}')),
              );
            }
          }
          Provider.of<GlobalDragState>(context, listen: false).sourceDanceId = null; // Clear sourceDanceId after processing
        },
        
        builder: (context, candidateData, rejectedData) {
          return SizedBox.expand(
            child: _currentStudioId != null && _activeSeasonId != null
                ? Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 800.0),
                              child: SeasonSummaryCard(
                                studioId: _currentStudioId!,
                                seasonId: _activeSeasonId!,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16.0), // Spacing between summary and new sections
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 800.0),
                              child: DanceSection(
                                key: _danceSectionKey,
                                dances: _dances,
                                choreographerService: _choreographerService,
                                dancerService: _dancerService,
                                danceService: _danceService,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16.0),
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 800.0),
                              child: DancerSection(dancers: _dancers, seasonStartDate: _seasons.firstWhere((s) => s.id == _activeSeasonId!).createdAt.toDate()),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const Center(child: Text('Please select a studio and an active season.')),
          );
        },
      ),
    );
  }
}
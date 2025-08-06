import 'package:flutter/material.dart';
import 'package:edc_frontline/models/dance.dart';
import 'package:edc_frontline/models/choreographer.dart';
import 'package:edc_frontline/models/dancer.dart';
import 'package:edc_frontline/services/dance_service.dart';
import 'package:edc_frontline/services/choreographer_service.dart';
import 'package:edc_frontline/services/dancer_service.dart';

import 'package:edc_frontline/services/user_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edc_frontline/utils/age_calculator.dart';

class DanceFormScreen extends StatefulWidget {
  final Dance? dance;
  final String studioId;
  final String seasonId;

  const DanceFormScreen({super.key, this.dance, required this.studioId, required this.seasonId});

  @override
  State<DanceFormScreen> createState() => _DanceFormScreenState();
}

class _DanceFormScreenState extends State<DanceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _styleController = TextEditingController();
  final _songTitleController = TextEditingController();
  final _songLengthController = TextEditingController();

  Choreographer? _selectedChoreographer;
  List<Dancer> _selectedDancers = [];
  double _averageAge = 0.0;
  DanceCategory? _selectedCategory;

  late final DanceService _danceService;
  late final ChoreographerService _choreographerService;
  late final DancerService _dancerService;
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    _danceService = DanceService(studioId: widget.studioId, seasonId: widget.seasonId);
    _choreographerService = ChoreographerService(studioId: widget.studioId, seasonId: widget.seasonId);
    _dancerService = DancerService(studioId: widget.studioId, seasonId: widget.seasonId);
    if (widget.dance != null) {
      _titleController.text = widget.dance!.title;
      _styleController.text = widget.dance!.style ?? '';
      _songTitleController.text = widget.dance!.songTitle ?? '';
      _songLengthController.text = widget.dance!.songLength ?? '';
      _selectedCategory = widget.dance!.category;
      _loadExistingDanceData();
    }
    _calculateAverageAge();
  }

  Future<void> _loadExistingDanceData() async {
    if (widget.dance != null) {
      final choreographer = widget.dance!.choreographerId != null
          ? await _choreographerService.getChoreographerById(widget.dance!.choreographerId!)
          : null;
      final dancers = await _dancerService.getDancerByIds(widget.dance!.dancerIds);
      setState(() {
        _selectedChoreographer = choreographer;
        _selectedDancers = dancers;
      });
      _calculateAverageAge();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _styleController.dispose();
    _songTitleController.dispose();
    _songLengthController.dispose();
    super.dispose();
  }

  void _calculateAverageAge() {
    if (_selectedDancers.isEmpty) {
      setState(() {
        _averageAge = 0.0;
      });
      return;
    }

    int totalAge = 0;
    // Assuming season starts at Jan 1st of next calendar year for age calculation
    final seasonStartDate = DateTime(DateTime.now().year + 1, 1, 1);

    for (var dancer in _selectedDancers) {
      totalAge += AgeCalculator.calculateAge(dancer.dateOfBirth, seasonStartDate);
    }

    setState(() {
      _averageAge = totalAge / _selectedDancers.length;
    });
  }

  String? _getCategoryWarning(int dancerCount, DanceCategory? category) {
    if (category == null) return null;

    switch (category) {
      case DanceCategory.solo:
        if (dancerCount != 1) return 'Solo dances should have 1 dancer.';
        break;
      case DanceCategory.duo:
        if (dancerCount != 2) return 'Duo dances should have 2 dancers.';
        break;
      case DanceCategory.trio:
        if (dancerCount != 3) return 'Trio dances should have 3 dancers.';
        break;
      case DanceCategory.smallGroup:
        if (dancerCount < 4 || dancerCount > 9) return 'Small Group dances should have 4-9 dancers.';
        break;
      case DanceCategory.largeGroup:
        if (dancerCount < 10 || dancerCount > 19) return 'Large Group dances should have 10-19 dancers.';
        break;
      case DanceCategory.line:
        if (dancerCount < 20) return 'Line dances should have 20+ dancers.';
        break;
      case DanceCategory.unknown:
        return null; // No warning for unknown category
    }
    return null;
  }

  Future<void> _saveDance() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);

      final currentUser = _userService.getCurrentUser();
      if (currentUser == null) {
        messenger.showSnackBar(
          const SnackBar(content: Text('User not logged in.')),
        );
        return;
      }

      

      

      
      final String? categoryWarning = _getCategoryWarning(_selectedDancers.length, _selectedCategory);
      if (categoryWarning != null) {
        messenger.showSnackBar(
          SnackBar(content: Text(categoryWarning)),
        );
        return;
      }

      if (widget.dance == null) {
        // Add new dance
        final newDance = Dance(
          id: '', // Firestore will generate this
          seasonId: widget.seasonId,
          title: _titleController.text,
          choreographerId: _selectedChoreographer?.id,
          style: _styleController.text.isEmpty ? null : _styleController.text,
          songTitle: _songTitleController.text.isEmpty ? null : _songTitleController.text,
          songLength: _songLengthController.text.isEmpty ? null : _songLengthController.text,
          dancerIds: _selectedDancers.map((d) => d.id).toList(),
          category: _selectedCategory,
          createdAt: Timestamp.now(),
          updatedAt: Timestamp.now(),
          studioId: widget.studioId,
        );
        await _danceService.addDance(newDance);
      } else {
        // Update existing dance
        final updatedDance = Dance(
          id: widget.dance!.id,
          seasonId: widget.seasonId,
          title: _titleController.text,
          choreographerId: _selectedChoreographer?.id,
          style: _styleController.text.isEmpty ? null : _styleController.text,
          songTitle: _songTitleController.text.isEmpty ? null : _songTitleController.text,
          songLength: _songLengthController.text.isEmpty ? null : _songLengthController.text,
          dancerIds: _selectedDancers.map((d) => d.id).toList(),
          category: _selectedCategory,
          createdAt: widget.dance!.createdAt,
          updatedAt: Timestamp.now(),
          studioId: widget.studioId,
        );
        await _danceService.updateDance(updatedDance);
      }
            Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.dance == null ? 'Add Dance' : 'Edit Dance'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Dance Title'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a dance title';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _styleController,
                decoration: const InputDecoration(labelText: 'Dance Style'),
              ),
              TextFormField(
                controller: _songTitleController,
                decoration: const InputDecoration(labelText: 'Song Title'),
              ),
              TextFormField(
                controller: _songLengthController,
                decoration: const InputDecoration(labelText: 'Song Length (e.g., 2:30)'),
              ),
              DropdownButtonFormField<DanceCategory>(
                value: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Dance Category'),
                items: DanceCategory.values.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category.toDisplayString()),
                  );
                }).toList(),
                onChanged: (DanceCategory? newValue) {
                  setState(() {
                    _selectedCategory = newValue;
                  });
                },
              ),
              if (_getCategoryWarning(_selectedDancers.length, _selectedCategory) != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Text(
                    _getCategoryWarning(_selectedDancers.length, _selectedCategory)!,
                    style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                  ),
                ),
              StreamBuilder<List<Choreographer>>(
                stream: _choreographerService.getChoreographers(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox.shrink(); // Removed CircularProgressIndicator
                  final choreographers = snapshot.data!;
                  return DropdownButtonFormField<Choreographer>(
                    value: _selectedChoreographer,
                    decoration: const InputDecoration(labelText: 'Choreographer'),
                    items: choreographers.map((choreographer) {
                      return DropdownMenuItem(
                        value: choreographer,
                        child: Text(choreographer.name),
                      );
                    }).toList(),
                    onChanged: (Choreographer? newValue) {
                      setState(() {
                        _selectedChoreographer = newValue;
                      });
                    },
                  );
                },
              ),
              // Dancer selection
              ListTile(
                title: Text('Assign Dancers (Average Age: ${_averageAge.toStringAsFixed(1)})'),
                trailing: const Icon(Icons.edit),
                onTap: () => _showDancerSelectionDialog(),
              ),
              // Display selected dancers with reorder functionality
              if (_selectedDancers.isNotEmpty)
                SizedBox(
                  height: 200, // Adjust height as needed
                  child: ReorderableListView.builder(
                    itemCount: _selectedDancers.length,
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) {
                          newIndex -= 1;
                        }
                        final Dancer dancer = _selectedDancers.removeAt(oldIndex);
                        _selectedDancers.insert(newIndex, dancer);
                      });
                    },
                    itemBuilder: (context, index) {
                      final dancer = _selectedDancers[index];
                      return ListTile(
                        key: ValueKey(dancer.id),
                        title: Text(dancer.name),
                        trailing: IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () {
                            setState(() {
                              _selectedDancers.remove(dancer);
                              _calculateAverageAge();
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),
              ElevatedButton(
                onPressed: () => _saveDance(),
                child: Text(widget.dance == null ? 'Add Dance' : 'Update Dance'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showDancerSelectionDialog() async {
    final allDancers = await _dancerService.getDancers().first;
    List<Dancer> tempSelectedDancers = List.from(_selectedDancers);

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Select Dancers'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              itemCount: allDancers.length,
              itemBuilder: (BuildContext context, int index) {
                final dancer = allDancers[index];
                return StatefulBuilder(
                  builder: (context, setStateInDialog) {
                    return CheckboxListTile(
                      title: Text(dancer.name),
                      value: tempSelectedDancers.any((selected) => selected.id == dancer.id),
                      onChanged: (bool? value) {
                        setStateInDialog(() {
                          if (value == true) {
                            tempSelectedDancers.add(dancer);
                          } else {
                            tempSelectedDancers.removeWhere((selected) => selected.id == dancer.id);
                          }
                        });
                      },
                    );
                  },
                );
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text('Done'),
              onPressed: () {
                setState(() {
                  _selectedDancers = tempSelectedDancers;
                  _calculateAverageAge();
                });
                if (!mounted) return;
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
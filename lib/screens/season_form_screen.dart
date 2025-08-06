import 'package:flutter/material.dart';
import 'package:edc_frontline/models/season.dart';
import 'package:edc_frontline/services/season_service.dart';
import 'package:edc_frontline/services/dancer_service.dart';
import 'package:edc_frontline/services/user_service.dart';
import 'package:edc_frontline/models/dancer.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

class SeasonFormScreen extends StatefulWidget {
  final Season? season;
  final String studioId;

  const SeasonFormScreen({super.key, this.season, required this.studioId});

  @override
  State<SeasonFormScreen> createState() => _SeasonFormScreenState();
}

class _SeasonFormScreenState extends State<SeasonFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _isActive = false;
  bool _importDancers = false; // New state variable for importing dancers
  late final SeasonService _seasonService;
  

  @override
  void initState() {
    super.initState();
    _seasonService = SeasonService(studioId: widget.studioId);
    if (widget.season != null) {
      _nameController.text = widget.season!.name;
      _isActive = widget.season!.isActive;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveSeason() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final currentUser = UserService().getCurrentUser();
      if (currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not logged in.')),
        );
        return;
      }

      if (widget.season == null) {
        // Add new season
        final newSeason = Season(
          id: '', // Firestore will generate this
          name: _nameController.text,
          isActive: _isActive,
          createdAt: Timestamp.now(),
          studioId: widget.studioId,
        );
        final String newSeasonId = await _seasonService.addSeason(newSeason);
        if (_isActive) {
          await _seasonService.setActiveSeason(newSeasonId);
        }

        // Import dancers if selected
        if (_importDancers) {
          final DancerService previousDancerService = DancerService(studioId: widget.studioId, seasonId: widget.season?.id ?? ''); // Assuming previous season's dancers are needed
          final dancersToImport = await previousDancerService.getDancersForImport(excludeSeniors: true);
          final DancerService newSeasonDancerService = DancerService(studioId: widget.studioId, seasonId: newSeasonId);
          for (var dancer in dancersToImport) {
            await newSeasonDancerService.addDancer(Dancer(
              id: '', // Firestore will generate this
              name: dancer.name,
              dateOfBirth: dancer.dateOfBirth,
              schoolGrade: dancer.schoolGrade,
              studioId: widget.studioId,
              seasonId: newSeasonId,
            ));
          }
        }
      } else {
        // Update existing season
        final updatedSeason = Season(
          id: widget.season!.id,
          name: _nameController.text,
          isActive: _isActive,
          createdAt: widget.season!.createdAt,
          studioId: widget.studioId,
        );
        await _seasonService.updateSeason(updatedSeason);
        if (_isActive) {
          await _seasonService.setActiveSeason(updatedSeason.id);
        }
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.season == null ? 'Add Season' : 'Edit Season'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Season Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a season name';
                  }
                  return null;
                },
              ),
              Row(
                children: [
                  const Text('Is Active:'),
                  Switch(
                    value: _isActive,
                    onChanged: (value) {
                      setState(() {
                        _isActive = value;
                      });
                    },
                  ),
                ],
              ),
              // Only show import dancers option when adding a new season
              if (widget.season == null)
                Row(
                  children: [
                    const Text('Import Dancers from Previous Season (Exclude Seniors):'),
                    Switch(
                      value: _importDancers,
                      onChanged: (value) {
                        setState(() {
                          _importDancers = value;
                        });
                      },
                    ),
                  ],
                ),
              ElevatedButton(
                onPressed: _saveSeason,
                child: Text(widget.season == null ? 'Add Season' : 'Update Season'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

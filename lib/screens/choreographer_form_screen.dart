import 'package:flutter/material.dart';
import 'package:edc_frontline/models/choreographer.dart';
import 'package:edc_frontline/services/choreographer_service.dart';


class ChoreographerFormScreen extends StatefulWidget {
  final Choreographer? choreographer;
  final String studioId;
  final String seasonId;

  const ChoreographerFormScreen({super.key, this.choreographer, required this.studioId, required this.seasonId});

  @override
  State<ChoreographerFormScreen> createState() => _ChoreographerFormScreenState();
}

class _ChoreographerFormScreenState extends State<ChoreographerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  late final ChoreographerService _choreographerService;

  @override
  void initState() {
    super.initState();
    _choreographerService = ChoreographerService(studioId: widget.studioId, seasonId: widget.seasonId);
    if (widget.choreographer != null) {
      _nameController.text = widget.choreographer!.name;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveChoreographer() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      if (widget.choreographer == null) {
        // Add new choreographer
        final newChoreographer = Choreographer(
          id: '', // Firestore will generate this
          name: _nameController.text,
          studioId: widget.studioId,
          seasonId: widget.seasonId,
        );
        await _choreographerService.addChoreographer(newChoreographer);
      } else {
        // Update existing choreographer
        final updatedChoreographer = Choreographer(
          id: widget.choreographer!.id,
          name: _nameController.text,
          studioId: widget.studioId,
          seasonId: widget.seasonId,
        );
        await _choreographerService.updateChoreographer(updatedChoreographer);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.choreographer == null ? 'Add Choreographer' : 'Edit Choreographer'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Choreographer Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a choreographer name';
                  }
                  return null;
                },
              ),
              ElevatedButton(
                onPressed: _saveChoreographer,
                child: Text(widget.choreographer == null ? 'Add Choreographer' : 'Update Choreographer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

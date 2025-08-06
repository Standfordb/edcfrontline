import 'package:flutter/material.dart';
import 'package:edc_frontline/models/dancer.dart';
import 'package:edc_frontline/services/dancer_service.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

class DancerFormScreen extends StatefulWidget {
  final Dancer? dancer;
  final String studioId;
  final String seasonId;

  const DancerFormScreen({super.key, this.dancer, required this.studioId, required this.seasonId});

  @override
  State<DancerFormScreen> createState() => _DancerFormScreenState();
}

class _DancerFormScreenState extends State<DancerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _schoolGradeController = TextEditingController();
  DateTime? _dateOfBirth;
  late final DancerService _dancerService;

  @override
  void initState() {
    super.initState();
    _dancerService = DancerService(studioId: widget.studioId, seasonId: widget.seasonId);
    if (widget.dancer != null) {
      _nameController.text = widget.dancer!.name;
      _schoolGradeController.text = widget.dancer!.schoolGrade;
      _dateOfBirth = widget.dancer!.dateOfBirth.toDate();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _schoolGradeController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _dateOfBirth) {
      setState(() {
        _dateOfBirth = picked;
      });
    }
  }

  Future<void> _saveDancer() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      if (_dateOfBirth == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a date of birth')),
        );
        return;
      }

      if (widget.dancer == null) {
        // Add new dancer
        final newDancer = Dancer(
          id: '', // Firestore will generate this
          name: _nameController.text,
          dateOfBirth: Timestamp.fromDate(_dateOfBirth!),
          schoolGrade: _schoolGradeController.text,
          studioId: widget.studioId,
          seasonId: widget.seasonId,
        );
        await _dancerService.addDancer(newDancer);
      } else {
        // Update existing dancer
        final updatedDancer = Dancer(
          id: widget.dancer!.id,
          name: _nameController.text,
          dateOfBirth: Timestamp.fromDate(_dateOfBirth!),
          schoolGrade: _schoolGradeController.text,
          studioId: widget.studioId,
          seasonId: widget.seasonId,
        );
        await _dancerService.updateDancer(updatedDancer);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.dancer == null ? 'Add Dancer' : 'Edit Dancer'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Dancer Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a dancer name';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _schoolGradeController,
                decoration: const InputDecoration(labelText: 'School Grade'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a school grade';
                  }
                  return null;
                },
              ),
              ListTile(
                title: Text(_dateOfBirth == null
                    ? 'Select Date of Birth'
                    : 'Date of Birth: ${(_dateOfBirth!).toLocal().toString().split(' ')[0]}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _selectDate(context),
              ),
              ElevatedButton(
                onPressed: _saveDancer,
                child: Text(widget.dancer == null ? 'Add Dancer' : 'Update Dancer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

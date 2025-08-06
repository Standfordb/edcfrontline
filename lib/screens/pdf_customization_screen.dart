import 'package:flutter/material.dart';

class PdfCustomizationScreen extends StatefulWidget {
  const PdfCustomizationScreen({super.key});

  @override
  State<PdfCustomizationScreen> createState() => _PdfCustomizationScreenState();
}

class _PdfCustomizationScreenState extends State<PdfCustomizationScreen> {
  bool _includeSummary = true;
  bool _includeDanceDetails = true;
  bool _includeMasterRoster = true;
  bool _includeUnassignedDancers = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customize PDF Report'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          SwitchListTile(
            title: const Text('Include Season Summary'),
            value: _includeSummary,
            onChanged: (bool value) {
              setState(() {
                _includeSummary = value;
              });
            },
          ),
          SwitchListTile(
            title: const Text('Include Dance Details'),
            value: _includeDanceDetails,
            onChanged: (bool value) {
              setState(() {
                _includeDanceDetails = value;
              });
            },
          ),
          SwitchListTile(
            title: const Text('Include Master Roster'),
            value: _includeMasterRoster,
            onChanged: (bool value) {
              setState(() {
                _includeMasterRoster = value;
              });
            },
          ),
          SwitchListTile(
            title: const Text('Include Unassigned Dancers'),
            value: _includeUnassignedDancers,
            onChanged: (bool value) {
              setState(() {
                _includeUnassignedDancers = value;
              });
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, {
                'includeSummary': _includeSummary,
                'includeDanceDetails': _includeDanceDetails,
                'includeMasterRoster': _includeMasterRoster,
                'includeUnassignedDancers': _includeUnassignedDancers,
              });
            },
            child: const Text('Generate PDF'),
          ),
        ],
      ),
    );
  }
}

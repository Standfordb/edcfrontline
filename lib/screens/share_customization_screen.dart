import 'package:flutter/material.dart';

class ShareCustomizationScreen extends StatefulWidget {
  const ShareCustomizationScreen({super.key});

  @override
  State<ShareCustomizationScreen> createState() => _ShareCustomizationScreenState();
}

class _ShareCustomizationScreenState extends State<ShareCustomizationScreen> {
  bool _includeDancerNames = true;
  bool _includeSongTitles = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customize Share Content'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          SwitchListTile(
            title: const Text('Include Dancer Names'),
            value: _includeDancerNames,
            onChanged: (bool value) {
              setState(() {
                _includeDancerNames = value;
              });
            },
          ),
          SwitchListTile(
            title: const Text('Include Song Titles'),
            value: _includeSongTitles,
            onChanged: (bool value) {
              setState(() {
                _includeSongTitles = value;
              });
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, {
                'includeDancerNames': _includeDancerNames,
                'includeSongTitles': _includeSongTitles,
              });
            },
            child: const Text('Share'),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:edc_frontline/models/studio_config.dart';
import 'package:edc_frontline/services/studio_config_service.dart';
import 'package:edc_frontline/services/user_service.dart';
import 'package:edc_frontline/utils/app_router.dart';


class StudioSetupScreen extends StatefulWidget {
  final StudioConfig? config;

  const StudioSetupScreen({super.key, this.config});

  @override
  State<StudioSetupScreen> createState() => _StudioSetupScreenState();
}

class _StudioSetupScreenState extends State<StudioSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _studioNameController = TextEditingController();
  

  final StudioConfigService _studioConfigService = StudioConfigService();
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    if (widget.config != null) {
      _studioNameController.text = widget.config!.studioName;
      
    }
  }

  @override
  void dispose() {
    _studioNameController.dispose();
    
    super.dispose();
  }

  Future<void> _saveConfig() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final currentUser = _userService.getCurrentUser();
      if (currentUser == null) {
        // Handle case where user is not logged in (shouldn't happen if SplashScreen works correctly)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not logged in.')),
        );
        return;
      }

      final newConfig = StudioConfig(
        id: widget.config?.id ?? currentUser.uid, // Use existing ID or user's UID
        studioName: _studioNameController.text,
        ownerId: currentUser.uid,
      );
      if (widget.config == null) {
        await _studioConfigService.addStudioConfig(newConfig);
      } else {
        await _studioConfigService.updateStudioConfig(newConfig);
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRouter.dashboardRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.config == null ? 'Add Studio Config' : 'Edit Studio Config'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _studioNameController,
                decoration: const InputDecoration(labelText: 'Studio Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a studio name';
                  }
                  return null;
                },
              ),
              
              ElevatedButton(
                onPressed: _saveConfig,
                child: const Text('Save Configuration'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

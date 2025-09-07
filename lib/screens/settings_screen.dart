import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../services/firestore_service.dart';
import '../models/user.dart';

// ...existing imports...

// ...existing imports...

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final _formKey = GlobalKey<FormState>();
  String? _name;
  String? _age;
  String? _injuryType;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final appState = Provider.of<AppState>(context, listen: false);
    if (appState.userId.isEmpty) return;
    setState(() { _loading = true; });
    final user = await _firestoreService.getUser(appState.userId);
    if (user != null) {
      setState(() {
        _name = user.name;
        _age = user.age.toString();
        _injuryType = user.injuryType;
      });
    }
    setState(() { _loading = false; });
  }

  Future<void> _saveProfile() async {
    final appState = Provider.of<AppState>(context, listen: false);
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    final user = UserModel(
      id: appState.userId.isEmpty ? UniqueKey().toString() : appState.userId, // generate if empty
      name: _name ?? '',
      age: int.tryParse(_age ?? '') ?? 0,
      injuryType: _injuryType ?? '',
      currentROM: appState.currentROM,
      targetROM: appState.targetROM,
      rehabWeek: 0,
      lastAssessment: DateTime.now(),
    );
    await _firestoreService.setUser(user);
    appState.setUserId(user.id); // <-- set userId here
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved.')));
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('User Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: _name,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (val) => val == null || val.isEmpty ? 'Enter name' : null,
                      onSaved: (val) => _name = val,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: _age,
                      decoration: const InputDecoration(labelText: 'Age'),
                      keyboardType: TextInputType.number,
                      validator: (val) => val == null || val.isEmpty ? 'Enter age' : null,
                      onSaved: (val) => _age = val,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: _injuryType,
                      decoration: const InputDecoration(labelText: 'Injury Type'),
                      validator: (val) => val == null || val.isEmpty ? 'Enter injury type' : null,
                      onSaved: (val) => _injuryType = val,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _saveProfile,
                      child: const Text('Save Profile'),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 12),
                    const Text('Calibration', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.tune),
                      label: const Text('Calibrate Device'),
                      onPressed: () {
                        // TODO: Implement calibration logic
                      },
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../services/bluetooth_service.dart';
import '../services/firestore_service.dart';
import '../models/knee_data.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'dart:async';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import 'dart:io';

class DataCollectionScreen extends StatefulWidget {
  const DataCollectionScreen({Key? key}) : super(key: key);

  @override
  State<DataCollectionScreen> createState() => _DataCollectionScreenState();
}

class _DataCollectionScreenState extends State<DataCollectionScreen> {
  final BluetoothService _bluetoothService = BluetoothService();
  final FirestoreService _firestoreService = FirestoreService();
  List<BluetoothDevice> _devices = [];
  BluetoothDevice? _selectedDevice;
  bool _connecting = false;
  String _status = 'Disconnected';
  StreamSubscription? _dataSub;
  List<double> _angleHistory = [];
  static const int _maxHistory = 50;
  String _sessionState = 'stopped'; // 'started', 'paused', 'stopped'

  @override
  void initState() {
    super.initState();
    _fetchDevices();
  }

  @override
  void dispose() {
    _dataSub?.cancel();
    super.dispose();
  }

  Future<void> _fetchDevices() async {
    final devices = await _bluetoothService.getBondedDevices();
    setState(() {
      _devices = devices;
      if (_devices.isNotEmpty) {
        _selectedDevice = _devices.first;
      }
    });
  }

  Future<void> _connect() async {
    if (_selectedDevice == null) return;
    setState(() {
      _connecting = true;
      _status = 'Connecting...';
    });
    try {
      await _bluetoothService.connect(_selectedDevice!.address);
      setState(() {
        _status = 'Connected to ${_selectedDevice!.name}';
      });
      final appState = Provider.of<AppState>(context, listen: false);
      _dataSub = _bluetoothService.dataStream.listen((parsed) async {
        double? angle = parsed['kneeAngleX'] is double
            ? parsed['kneeAngleX']
            : double.tryParse(parsed['kneeAngleX'].toString());
        if (angle != null) {
          appState.setLatestAngle(angle);
          setState(() {
            _angleHistory.add(angle);
            if (_angleHistory.length > _maxHistory) {
              _angleHistory.removeAt(0);
            }
          });
        }
        if (parsed.containsKey('currentROM')) {
          appState.setCurrentROM(parsed['currentROM'] is double ? parsed['currentROM'] : double.tryParse(parsed['currentROM'].toString()) ?? 0.0);
        }
        if (parsed.containsKey('targetROM')) {
          appState.setTargetROM(parsed['targetROM'] is double ? parsed['targetROM'] : double.tryParse(parsed['targetROM'].toString()) ?? 0.0);
        }
        if (_sessionState == 'started' && appState.userId.isNotEmpty) {
          final now = DateTime.now();
          final kneeData = KneeData(
            id: '',
            userId: appState.userId,
            timestamp: now,
            kneeAngleX: (parsed['kneeAngleX'] ?? 0).toDouble(),
            kneeAngleY: (parsed['kneeAngleY'] ?? 0).toDouble(),
            fsrValue: (parsed['fsrValue'] ?? 0).toDouble(),
            accelX: (parsed['accelX'] ?? 0).toDouble(),
            accelY: (parsed['accelY'] ?? 0).toDouble(),
            accelZ: (parsed['accelZ'] ?? 0).toDouble(),
            gyroX: (parsed['gyroX'] ?? 0).toDouble(),
            gyroY: (parsed['gyroY'] ?? 0).toDouble(),
            gyroZ: (parsed['gyroZ'] ?? 0).toDouble(),
            fallDetected: parsed['fallDetected'] == true || parsed['fallDetected'] == 'true',
            sessionType: parsed['sessionType']?.toString() ?? '',
          );
          await _firestoreService.addKneeData(kneeData);
        }
      });
    } catch (e) {
      setState(() {
        _status = 'Connection failed';
      });
    } finally {
      setState(() {
        _connecting = false;
      });
    }
  }

  void _disconnect() {
    _bluetoothService.disconnect();
    _dataSub?.cancel();
    setState(() {
      _status = 'Disconnected';
    });
  }

  void _startSession() {
    setState(() {
      _sessionState = 'started';
    });
  }

  void _pauseSession() {
    setState(() {
      _sessionState = 'paused';
    });
  }

  void _stopSession() {
    setState(() {
      _sessionState = 'stopped';
    });
  }

  Future<void> _exportDataAsCSV() async {
    final appState = Provider.of<AppState>(context, listen: false);
    if (appState.userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User ID not set.')));
      return;
    }
    final kneeDataList = await _firestoreService.getKneeDataForUser(appState.userId).first;
    if (kneeDataList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No data to export.')));
      return;
    }
    List<List<dynamic>> csvData = [
      [
        'timestamp',
        'kneeAngleX',
        'kneeAngleY',
        'fsrValue',
        'accelX',
        'accelY',
        'accelZ',
        'gyroX',
        'gyroY',
        'gyroZ',
        'fallDetected',
        'sessionType',
      ],
      ...kneeDataList.map((d) => [
        d.timestamp.toIso8601String(),
        d.kneeAngleX,
        d.kneeAngleY,
        d.fsrValue,
        d.accelX,
        d.accelY,
        d.accelZ,
        d.gyroX,
        d.gyroY,
        d.gyroZ,
        d.fallDetected,
        d.sessionType,
      ]),
    ];
    String csv = const ListToCsvConverter().convert(csvData);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/knee_data_export.csv');
    await file.writeAsString(csv);

    // ✅ Updated share code
    final xfile = XFile(file.path);
    await Share.shareXFiles([xfile], text: 'Knee Data Export');
  }

  Widget _buildAngleChart() {
    if (_angleHistory.isEmpty) {
      return const Center(child: Text('No data yet', style: TextStyle(color: Colors.grey)));
    }
    return LineChart(
      LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(_angleHistory.length, (i) => FlSpot(i.toDouble(), _angleHistory[i])),
            isCurved: true,
            color: Colors.blue,
            barWidth: 3,
            dotData: FlDotData(show: false),
          ),
        ],
        titlesData: FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(show: false),
        minY: _angleHistory.reduce((a, b) => a < b ? a : b) - 5,
        maxY: _angleHistory.reduce((a, b) => a > b ? a : b) + 5,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Data Collection')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Bluetooth Device Dropdown
            Row(
              children: [
                const Icon(Icons.bluetooth, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButton<BluetoothDevice>(
                    isExpanded: true,
                    value: _selectedDevice,
                    items: _devices.map((device) {
                      return DropdownMenuItem(
                        value: device,
                        child: Text(device.name ?? device.address),
                      );
                    }).toList(),
                    onChanged: (device) {
                      setState(() {
                        _selectedDevice = device;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                _bluetoothService.isConnected
                    ? ElevatedButton(
                        onPressed: _disconnect,
                        child: const Text('Disconnect'),
                      )
                    : ElevatedButton(
                        onPressed: _connecting ? null : _connect,
                        child: _connecting ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Connect'),
                      ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Status: $_status'),
            const SizedBox(height: 8),
            Text('Session: ${_sessionState[0].toUpperCase()}${_sessionState.substring(1)}'),
            const SizedBox(height: 16),
            // Real-time Chart
            Card(
              child: Container(
                height: 180,
                padding: const EdgeInsets.all(8.0),
                child: _buildAngleChart(),
              ),
            ),
            const SizedBox(height: 16),
            // Session Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start'),
                  onPressed: _sessionState != 'started' ? _startSession : null,
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.pause),
                  label: const Text('Pause'),
                  onPressed: _sessionState == 'started' ? _pauseSession : null,
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop'),
                  onPressed: _sessionState != 'stopped' ? _stopSession : null,
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Data Export Button
            ElevatedButton.icon(
              icon: const Icon(Icons.download),
              label: const Text('Export Data (CSV)'),
              onPressed: _exportDataAsCSV,
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

class BluetoothService {
  BluetoothConnection? _connection;
  bool isConnected = false;
  StreamController<Map<String, dynamic>> _dataController = StreamController.broadcast();

  Stream<Map<String, dynamic>> get dataStream => _dataController.stream;

  Future<List<BluetoothDevice>> getBondedDevices() async {
    return await FlutterBluetoothSerial.instance.getBondedDevices();
  }

  Future<void> connect(String address) async {
    _connection = await BluetoothConnection.toAddress(address);
    isConnected = true;
    _connection!.input!.listen((data) {
      final parsed = parseArduinoData(String.fromCharCodes(data));
      if (!parsed.containsKey('error')) {
        _dataController.add(parsed);
      }
    });
  }

  void disconnect() {
    _connection?.dispose();
    isConnected = false;
  }

  Map<String, dynamic> parseArduinoData(String data) {
    // Example: "kneeAngleX:45,kneeAngleY:10,fsrValue:123,accelX:0.1,accelY:0.2,accelZ:0.3,gyroX:0.4,gyroY:0.5,gyroZ:0.6,fallDetected:false,sessionType:walking"
    try {
      final Map<String, dynamic> result = {};
      final pairs = data.split(',');
      for (var pair in pairs) {
        final kv = pair.split(':');
        if (kv.length == 2) {
          result[kv[0].trim()] = kv[1].trim() == 'false' ? false : kv[1].trim() == 'true' ? true : double.tryParse(kv[1].trim()) ?? kv[1].trim();
        }
      }
      return result;
    } catch (e) {
      return {'error': e.toString()};
    }
  }
}

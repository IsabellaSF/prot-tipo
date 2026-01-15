import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

class BluetoothProvider with ChangeNotifier {
  final FlutterReactiveBle _ble = FlutterReactiveBle();
  StreamSubscription<DiscoveredDevice>? _scanSub;
  StreamSubscription<ConnectionStateUpdate>? _connectionSub;
  QualifiedCharacteristic? _connectedChar;
  bool _connected = false;
  String? _deviceId;

  bool get connected => _connected;

  /// Stream of discovered devices (no service filter).
  Stream<DiscoveredDevice> scanForDevices() =>
      _ble.scanForDevices(withServices: []);

  /// Connect to a device and optionally set the service/characteristic UUIDs
  /// to write to. `serviceUuid` and `charUuid` are expected as UUID strings
  /// like '0000xxxx-0000-1000-8000-00805f9b34fb'.
  Future<bool> connect(String deviceId,
      {String? serviceUuid,
      String? charUuid,
      Duration timeout = const Duration(seconds: 10)}) async {
    await disconnect();
    _deviceId = deviceId;

    final completer = Completer<bool>();

    _connectionSub = _ble
        .connectToDevice(id: deviceId, connectionTimeout: timeout)
        .listen((update) async {
      if (update.connectionState == DeviceConnectionState.connected) {
        _connected = true;
        if (serviceUuid != null && charUuid != null) {
          _connectedChar = QualifiedCharacteristic(
            serviceId: Uuid.parse(serviceUuid),
            characteristicId: Uuid.parse(charUuid),
            deviceId: deviceId,
          );
        } else {
          // try to discover services and pick the first writable characteristic
          try {
            final services = await _ble.discoverServices(deviceId);
            for (final s in services) {
              for (final c in s.characteristics) {
                if (c.isWritableWithResponse || c.isWritableWithoutResponse) {
                  _connectedChar = QualifiedCharacteristic(
                    serviceId: s.serviceId,
                    characteristicId: c.characteristicId,
                    deviceId: deviceId,
                  );
                  break;
                }
              }
              if (_connectedChar != null) break;
            }
          } catch (e) {
            if (kDebugMode) print('Service discovery failed: $e');
          }
        }
        notifyListeners();
        if (!completer.isCompleted) completer.complete(true);
      } else if (update.connectionState == DeviceConnectionState.disconnected) {
        _connected = false;
        notifyListeners();
        if (!completer.isCompleted) completer.complete(false);
      }
    }, onError: (e) {
      _connected = false;
      notifyListeners();
      if (!completer.isCompleted) completer.complete(false);
    });

    return completer.future;
  }

  /// Backwards-compatible mock connect for quick development/testing.
  Future<bool> connectMock() async {
    await Future.delayed(Duration(seconds: 1));
    _connected = true;
    notifyListeners();
    return _connected;
  }

  Future<void> sendSequence(List<String> seq) async {
    if (!_connected) throw Exception('Not connected');
    final payload = '<SEQ:${seq.join(',')}>'.toString();
    await writeString(payload);
    if (kDebugMode) print('Sent sequence payload: $payload');
  }

  Future<void> sendRaw(String msg) async {
    if (!_connected) throw Exception('Not connected');
    await writeString(msg);
    if (kDebugMode) print('sendRaw: $msg');
  }

  Future<void> writeString(String msg, {bool withResponse = false}) async {
    if (_connectedChar == null)
      throw Exception('No characteristic configured for writes');
    final bytes = utf8.encode(msg);
    if (withResponse) {
      await _ble.writeCharacteristicWithResponse(_connectedChar!, value: bytes);
    } else {
      await _ble.writeCharacteristicWithoutResponse(_connectedChar!,
          value: bytes);
    }
  }

  Future<void> disconnect() async {
    _connected = false;
    _connectedChar = null;
    _deviceId = null;
    await _scanSub?.cancel();
    await _connectionSub?.cancel();
    notifyListeners();
  }

  // TODO: add helpers to discover services/characteristics and set `_connectedChar` dynamically.
}

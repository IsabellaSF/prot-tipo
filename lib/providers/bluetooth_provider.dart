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

  // Lista interna de dispositivos encontrados
  final List<DiscoveredDevice> _devices = [];
  // Getter para a tela ler a lista
  List<DiscoveredDevice> get devices => List.unmodifiable(_devices);

  bool get connected => _connected;
  String? get currentDeviceId => _deviceId;

  // UUIDs comuns para facilitar a conexão automática (HM-10, ESP32, etc)
  final List<Uuid> _commonServiceUuids = [
    Uuid.parse("0000ffe0-0000-1000-8000-00805f9b34fb"), // HM-10
    Uuid.parse("6E400001-B5A3-F393-E0A9-E50E24DCCA9E"), // Nordic UART
  ];

  /// Inicia o scan e atualiza a lista automaticamente
  void startScan() {
    _devices.clear();
    notifyListeners();

    _scanSub?.cancel();
    _scanSub = _ble.scanForDevices(withServices: []).listen((device) {
      // Lógica para evitar duplicatas e atualizar a lista
      final index = _devices.indexWhere((d) => d.id == device.id);
      if (index >= 0) {
        _devices[index] = device;
      } else {
        if (device.name.isNotEmpty) {
          _devices.add(device);
        }
      }
      // Avisa a tela que a lista mudou
      notifyListeners();
    }, onError: (e) {
      if (kDebugMode) print('Erro no scan: $e');
    });
  }

  void stopScan() {
    _scanSub?.cancel();
    _scanSub = null;
  }

  Future<bool> connect(String deviceId,
      {Duration timeout = const Duration(seconds: 10)}) async {
    stopScan(); // Para o scan ao tentar conectar
    await disconnect();

    _deviceId = deviceId;
    final completer = Completer<bool>();

    _connectionSub = _ble
        .connectToDevice(id: deviceId, connectionTimeout: timeout)
        .listen((update) async {
      if (update.connectionState == DeviceConnectionState.connected) {
        _connected = true;

        // Tenta descobrir onde escrever (Characteristic)
        await _discoverServices(deviceId);

        // Tenta melhorar a velocidade (MTU)
        try {
          await _ble.requestMtu(deviceId: deviceId, mtu: 250);
        } catch (e) {
          if (kDebugMode) print("MTU request failed: $e");
        }

        notifyListeners();
        if (!completer.isCompleted) completer.complete(true);
      } else if (update.connectionState == DeviceConnectionState.disconnected) {
        _connected = false;
        _connectedChar = null;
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

  Future<void> _discoverServices(String deviceId) async {
    try {
      final services = await _ble.discoverServices(deviceId);
      for (final s in services) {
        for (final c in s.characteristics) {
          if (c.isWritableWithResponse || c.isWritableWithoutResponse) {
            if (_commonServiceUuids.contains(s.serviceId)) {
              _connectedChar = QualifiedCharacteristic(
                serviceId: s.serviceId,
                characteristicId: c.characteristicId,
                deviceId: deviceId,
              );
              return;
            }
            _connectedChar ??= QualifiedCharacteristic(
              serviceId: s.serviceId,
              characteristicId: c.characteristicId,
              deviceId: deviceId,
            );
          }
        }
      }
    } catch (e) {
      if (kDebugMode) print('Erro ao descobrir serviços: $e');
    }
  }

  Future<void> sendRaw(String msg) async {
    if (!_connected || _connectedChar == null) return;
    try {
      await writeString(msg);
      if (kDebugMode) print('Enviado: $msg');
    } catch (e) {
      if (kDebugMode) print('Erro envio: $e');
    }
  }

  Future<void> writeString(String msg) async {
    final bytes = utf8.encode(msg);
    if (_connectedChar != null) {
      await _ble.writeCharacteristicWithoutResponse(_connectedChar!,
          value: bytes);
    }
  }

  Future<void> disconnect() async {
    _connected = false;
    _connectedChar = null;
    _deviceId = null;
    await _connectionSub?.cancel();
    notifyListeners();
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import '../providers/bluetooth_provider.dart';

class BluetoothConnectPage extends StatefulWidget {
  @override
  _BluetoothConnectPageState createState() => _BluetoothConnectPageState();
}

class _BluetoothConnectPageState extends State<BluetoothConnectPage> {
  final List<DiscoveredDevice> _foundDevices = [];
  StreamSubscription<DiscoveredDevice>? _scanSub;
  bool _scanning = false;

  Color _avatarColor(int index) {
    final colors = [
      Colors.red.shade100,
      Colors.red.shade700,
      Colors.red.shade200
    ];
    return colors[index % colors.length];
  }

  Future<void> _connectToDevice(BuildContext context, String deviceId) async {
    final bt = Provider.of<BluetoothProvider>(context, listen: false);
    try {
      final ok = await bt.connect(deviceId);
      if (!ok)
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Falha ao conectar')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erro: ${e.toString()}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bt = Provider.of<BluetoothProvider>(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // small TagBot icon top-left
            Positioned(
              left: 16,
              top: 16,
              child: CircleAvatar(
                backgroundColor: Colors.transparent,
                radius: 22,
                child: Image.asset('assets/images/TagBotIcon.png',
                    width: 36, height: 36),
              ),
            ),

            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6)),
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title row
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 18),
                        child: Row(
                          children: [
                            const Icon(Icons.bluetooth, size: 28),
                            const Expanded(
                              child: Center(
                                child: Text(
                                  'Conecte-se ao tagbot pelo Bluetooth',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                            // scan button
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.red.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: IconButton(
                                icon:
                                    Icon(_scanning ? Icons.stop : Icons.search),
                                onPressed: () {
                                  if (_scanning) {
                                    _scanSub?.cancel();
                                    setState(() => _scanning = false);
                                  } else {
                                    final bt = Provider.of<BluetoothProvider>(
                                        context,
                                        listen: false);
                                    _foundDevices.clear();
                                    _scanSub = bt.scanForDevices().listen((d) {
                                      if (!_foundDevices
                                          .any((e) => e.id == d.id)) {
                                        setState(() => _foundDevices.add(d));
                                      }
                                    });
                                    setState(() => _scanning = true);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Devices list
                      Container(
                        color: Colors.grey.shade100,
                        constraints: const BoxConstraints(maxHeight: 260),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: _foundDevices.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final dev = _foundDevices[index];
                            final connected = bt.connected;
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: _avatarColor(index),
                                child: Text(
                                    dev.name.isNotEmpty ? dev.name[0] : 'D',
                                    style:
                                        const TextStyle(color: Colors.white)),
                              ),
                              title:
                                  Text(dev.name.isNotEmpty ? dev.name : dev.id),
                              subtitle: Text(dev.id),
                              onTap: () async {
                                await _scanSub?.cancel();
                                setState(() => _scanning = false);
                                await _connectToDevice(context, dev.id);
                              },
                              trailing: connected
                                  ? const Icon(Icons.check_circle,
                                      color: Colors.green)
                                  : null,
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black87),
                              onPressed: bt.connected
                                  ? () => Navigator.of(context)
                                      .pushReplacementNamed('/menu')
                                  : null,
                              child: const Text('Ir para o Menu'),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

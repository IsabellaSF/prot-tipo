import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../providers/bluetooth_provider.dart';
import '../theme.dart';

class GyroscopePage extends StatefulWidget {
  @override
  _GyroscopePageState createState() => _GyroscopePageState();
}

class _GyroscopePageState extends State<GyroscopePage> {
  StreamSubscription<GyroscopeEvent>? _sub;
  bool _enabled = false;
  DateTime _lastSent = DateTime.fromMillisecondsSinceEpoch(0);
  final Duration _throttle = Duration(milliseconds: 150);
  final double _threshold = 0.6; // rad/s

  void _start() {
    if (_sub != null) return;
    _sub = gyroscopeEvents.listen(_onGyro);
    setState(() => _enabled = true);
  }

  void _stop() {
    _sub?.cancel();
    _sub = null;
    setState(() => _enabled = false);
  }

  void _onGyro(GyroscopeEvent e) {
    final now = DateTime.now();
    if (now.difference(_lastSent) < _throttle) return;
    _lastSent = now;

    final bt = Provider.of<BluetoothProvider>(context, listen: false);
    if (!bt.connected) return;

    // Map yaw (y) to rotate commands, and pitch (x) to forward/back
    // Keep mapping minimal: quick rotation commands when angular velocity passes threshold
    if (e.y.abs() > _threshold) {
      // left if positive, right if negative (matches earlier joystick dir mapping)
      final dir = e.y > 0 ? 4 : 3;
      bt.sendRaw('<1/2/$dir/0>');
      return;
    }

    if (e.x.abs() > _threshold) {
      // approximate forward/back using x (device pitch angular velocity)
      final forward = e.x < 0; // negative x -> forward
      final int speed = ( (e.x.abs() / 4.0) * 200 ).clamp(0, 255).toInt();
      // build a simple move command: <0/1/xPWM/yPWM>
      final xPWM = forward ? speed : -speed;
      final yPWM = 0;
      bt.sendRaw('<0/1/$xPWM/$yPWM>');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bt = Provider.of<BluetoothProvider>(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Giroscópio'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu),
          onPressed: () {},
        ),
        actions: [Padding(padding: EdgeInsets.all(8), child: Image.asset('assets/images/TagBotIcon.png', width: 36))],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(color: Colors.grey.shade300, shape: BoxShape.circle),
              child: Center(
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(color: AppColors.primaryRed, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(4,6))]),
                  child: Center(child: Image.asset('assets/images/TagBotIcon.png', width: 52)),
                ),
              ),
            ),
            SizedBox(height: 24),
            Text(bt.connected ? 'Conectado' : 'Desconectado', style: AppTextStyles.h2()),
            SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton(
                  onPressed: bt.connected ? (_enabled ? _stop : _start) : null,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryRed),
                  child: Text(_enabled ? 'Parar' : 'Ativar giroscópio'),
                ),
                SizedBox(width: 12),
                ElevatedButton(
                  onPressed: bt.connected ? () => bt.disconnect() : null,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black87),
                  child: Text('Desconectar'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

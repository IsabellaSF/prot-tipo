import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import '../providers/bluetooth_provider.dart';
import '../theme.dart';

class JoystickPage extends StatefulWidget {
  @override
  _JoystickPageState createState() => _JoystickPageState();
}

class _JoystickPageState extends State<JoystickPage> {
  double _knobX = 0.0; // -1..1
  double _knobY = 0.0; // -1..1
  Timer? _rotateTimer;
  bool _connected = false;

  void _sendMove() async {
    final bt = Provider.of<BluetoothProvider>(context, listen: false);
    final int x = (_knobX * 255).round();
    final int y = (-_knobY * 255).round();
    if (!bt.connected) return;
    try {
      await bt.sendRaw('<0/1/$x/$y>');
    } catch (_) {}
  }

  void _startRotate(int dir) {
    final bt = Provider.of<BluetoothProvider>(context, listen: false);
    if (_rotateTimer != null) return;
    _rotateTimer = Timer.periodic(Duration(milliseconds: 60), (_) async {
      if (!bt.connected) return;
      await bt.sendRaw('<1/2/$dir/0>');
    });
  }

  void _stopRotate() {
    _rotateTimer?.cancel();
    _rotateTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    final bt = Provider.of<BluetoothProvider>(context);
    _connected = bt.connected;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Joystick'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          Padding(
            padding: EdgeInsets.all(8),
            child: Image.asset('assets/images/TagBotIcon.png', width: 36),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Stack(
          children: [
            // Left joystick area
            Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                onPanUpdate: (details) {
                  // Convert movement to -1..1 based on a fixed radius
                  final renderBox = context.findRenderObject() as RenderBox?;
                  // We'll use a simple mapping: delta dx/dy relative to 100 pixels
                  final dx = details.delta.dx;
                  final dy = details.delta.dy;
                  setState(() {
                    _knobX = (_knobX + dx / 100).clamp(-1.0, 1.0);
                    _knobY = (_knobY + dy / 100).clamp(-1.0, 1.0);
                  });
                  _sendMove();
                },
                onPanEnd: (_) {
                  setState(() {
                    _knobX = 0.0;
                    _knobY = 0.0;
                  });
                  _sendMove();
                },
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryRed.withOpacity(0.15),
                    border: Border.all(color: Colors.black54, width: 2),
                  ),
                  child: Stack(
                    children: [
                      // knob
                      Positioned(
                        left: 120 + _knobX * 70 - 24,
                        top: 120 + _knobY * 70 - 24,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryRed,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 8,
                                offset: Offset(4, 6),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Rotate buttons right side
            Align(
              alignment: Alignment.centerRight,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTapDown: (_) => _startRotate(4),
                    onTapUp: (_) => _stopRotate(),
                    onTapCancel: () => _stopRotate(),
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primaryRed,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.rotate_left,
                        color: AppColors.primaryRed,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  GestureDetector(
                    onTapDown: (_) => _startRotate(3),
                    onTapUp: (_) => _stopRotate(),
                    onTapCancel: () => _stopRotate(),
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primaryRed,
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        Icons.rotate_right,
                        color: AppColors.primaryRed,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // bottom-right logo
            Positioned(
              right: 24,
              bottom: 24,
              child: Image.asset('assets/images/NERoLogo.png', width: 80),
            ),
          ],
        ),
      ),
    );
  }
}

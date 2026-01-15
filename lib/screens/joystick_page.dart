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
  double _knobX = 0.0; // Posição X (-1.0 a 1.0)
  double _knobY = 0.0; // Posição Y (-1.0 a 1.0)

  // Timers para controle
  Timer? _rotateTimer;
  Timer? _joystickThrottle; // Evita enviar comandos rápido demais

  @override
  void dispose() {
    // ESSENCIAL: Cancela todos os timers ao sair da tela para evitar erros
    _rotateTimer?.cancel();
    _joystickThrottle?.cancel();
    super.dispose();
  }

  void _sendMove() {
    // THROTTLING: Se já enviamos um comando há menos de 50ms, ignoramos este.
    // Isso evita "inundar" o bluetooth com centenas de comandos por segundo.
    if (_joystickThrottle != null && _joystickThrottle!.isActive) return;

    _joystickThrottle = Timer(const Duration(milliseconds: 50), () async {
      // Verifica se a tela ainda existe antes de tentar enviar
      if (!mounted) return;

      final bt = context.read<BluetoothProvider>();
      // Se não estiver conectado, não faz nada
      if (!bt.connected) return;

      final int x = (_knobX * 255).round();
      final int y = (-_knobY * 255).round();

      try {
        await bt.sendRaw('<0/1/$x/$y>');
      } catch (_) {
        // Ignora erros de envio silenciosamente no joystick para não travar a UI
      }
    });
  }

  void _startRotate(int dir) {
    if (_rotateTimer != null) return;

    // Envia o primeiro comando imediatamente
    _sendRotateCommand(dir);

    // Repete o comando a cada 200ms enquanto segura o botão
    _rotateTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      _sendRotateCommand(dir);
    });
  }

  Future<void> _sendRotateCommand(int dir) async {
    if (!mounted) return;

    final bt = context.read<BluetoothProvider>();
    if (!bt.connected) return;

    try {
      await bt.sendRaw('<1/2/$dir/0>');
    } catch (_) {}
  }

  void _stopRotate() {
    _rotateTimer?.cancel();
    _rotateTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Joystick'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Image.asset('assets/images/TagBotIcon.png', width: 36),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Stack(
          children: [
            // Área do Joystick (Esquerda)
            Align(
              alignment: Alignment.centerLeft,
              child: _buildJoystick(),
            ),

            // Botões de Rotação (Direita)
            Align(
              alignment: Alignment.centerRight,
              child: _buildRotateButtons(),
            ),

            // Logo Nero (Canto Inferior Direito)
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

  // Widget separado para o Joystick (Clean Code)
  Widget _buildJoystick() {
    return GestureDetector(
      onPanUpdate: (details) {
        // Mapeamento simples: movimento em pixels dividido pela sensibilidade (100)
        final dx = details.delta.dx;
        final dy = details.delta.dy;

        setState(() {
          // Clamp garante que não passe de -1.0 ou 1.0
          _knobX = (_knobX + dx / 100).clamp(-1.0, 1.0);
          _knobY = (_knobY + dy / 100).clamp(-1.0, 1.0);
        });
        _sendMove();
      },
      onPanEnd: (_) {
        // Ao soltar, volta para o centro (0,0)
        setState(() {
          _knobX = 0.0;
          _knobY = 0.0;
        });
        _sendMove(); // Envia o comando de parada imediatamente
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
            // O Knob (Botão Vermelho)
            Positioned(
              // Centro é 120. Knob é 48 (raio 24).
              // Posição = Centro + (ValorNormalizado * RaioMaximo) - RaioKnob
              left: 120 + _knobX * 70 - 24,
              top: 120 + _knobY * 70 - 24,
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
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
    );
  }

  // Widget separado para os botões de rotação
  Widget _buildRotateButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _rotateButton(Icons.rotate_left, 4),
        const SizedBox(height: 16),
        _rotateButton(Icons.rotate_right, 3),
      ],
    );
  }

  Widget _rotateButton(IconData icon, int dir) {
    return GestureDetector(
      onTapDown: (_) => _startRotate(dir),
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
          icon,
          color: AppColors.primaryRed,
        ),
      ),
    );
  }
}

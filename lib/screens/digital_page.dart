import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bluetooth_provider.dart';
import '../theme.dart';

class DigitalPage extends StatefulWidget {
  @override
  _DigitalPageState createState() => _DigitalPageState();
}

class _DigitalPageState extends State<DigitalPage> {
  List<String> _sequence = [];
  bool _playing = false;

  void _addCommand(String cmd) {
    setState(() {
      _sequence.add(cmd);
    });
  }

  void _removeLast() {
    if (_sequence.isNotEmpty) {
      setState(() => _sequence.removeLast());
    }
  }

  Future<void> _playSequence() async {
    // Usa context.read para buscar o provider sem ficar "ouvindo" mudanças
    final bt = context.read<BluetoothProvider>();

    if (!bt.connected) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Conecte-se ao robô primeiro')));
      return;
    }

    setState(() => _playing = true);

    try {
      // --- CORREÇÃO PRINCIPAL ---
      // Como o provider novo não tem 'sendSequence', nós criamos a string do comando aqui.
      // Exemplo de resultado: "<SEQ:UP,DOWN,LEFT>"
      final String payload = '<SEQ:${_sequence.join(',')}>';

      // Enviamos usando o comando genérico sendRaw
      await bt.sendRaw(payload);

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Sequência enviada')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Erro: ${e.toString()}')));
      }
    } finally {
      if (mounted) {
        setState(() => _playing = false);
      }
    }
  }

  Widget _buildDPad() {
    return Container(
      width: 220,
      height: 220,
      decoration: const BoxDecoration(
          color: AppColors.primaryRed, shape: BoxShape.circle),
      child: Center(
        child: Stack(
          children: [
            // Cima
            Positioned(
              top: 18,
              left: 86,
              right: 86,
              child: IconButton(
                icon: const Icon(Icons.arrow_drop_up,
                    size: 36, color: Colors.black87),
                onPressed: () => _addCommand('UP'),
              ),
            ),
            // Baixo
            Positioned(
              bottom: 18,
              left: 86,
              right: 86,
              child: IconButton(
                icon: const Icon(Icons.arrow_drop_down,
                    size: 36, color: Colors.black87),
                onPressed: () => _addCommand('DOWN'),
              ),
            ),
            // Esquerda
            Positioned(
              left: 18,
              top: 86,
              bottom: 86,
              child: IconButton(
                icon: const Icon(Icons.arrow_left,
                    size: 36, color: Colors.black87),
                onPressed: () => _addCommand('LEFT'),
              ),
            ),
            // Direita
            Positioned(
              right: 18,
              top: 86,
              bottom: 86,
              child: IconButton(
                icon: const Icon(Icons.arrow_right,
                    size: 36, color: Colors.black87),
                onPressed: () => _addCommand('RIGHT'),
              ),
            ),
            // Centro (Apagar)
            Positioned(
              left: 86,
              top: 86,
              child: GestureDetector(
                onTap: _removeLast,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                      color: Colors.grey[200], shape: BoxShape.circle),
                  child: const Icon(Icons.close, color: Colors.black54),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Digital'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.asset('assets/images/TagBotIcon.png', width: 36),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // D-Pad na Esquerda
            _buildDPad(),
            const SizedBox(width: 28),

            // Área central: preview da sequência e controles
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Caixa de visualização da sequência
                  Container(
                    height: 120,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.primaryRed, width: 2),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _sequence.isEmpty
                            ? [
                                const Text('Sem comandos',
                                    style: TextStyle(color: Colors.black54))
                              ]
                            : _sequence
                                .map((s) => Container(
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                          color: Colors.grey[200],
                                          borderRadius:
                                              BorderRadius.circular(6)),
                                      child: Text(s),
                                    ))
                                .toList(),
                      ),
                    ),
                  ),

                  // Botões Play / Pause
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: _playing ? null : _playSequence,
                        style: ElevatedButton.styleFrom(
                            shape: const CircleBorder(),
                            padding: const EdgeInsets.all(18),
                            backgroundColor: Colors.white),
                        child:
                            const Icon(Icons.play_arrow, color: Colors.black87),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: _playing
                            ? () => setState(() => _playing = false)
                            : null,
                        style: ElevatedButton.styleFrom(
                            shape: const CircleBorder(),
                            padding: const EdgeInsets.all(18),
                            backgroundColor: Colors.white),
                        child: const Icon(Icons.pause, color: Colors.black87),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Direita: Logo NERO
            const SizedBox(width: 24),
            Column(
              children: [
                const Spacer(),
                Image.asset('assets/images/NERoLogo.png', width: 80),
              ],
            )
          ],
        ),
      ),
    );
  }
}

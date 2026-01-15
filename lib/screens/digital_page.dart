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
    final bt = Provider.of<BluetoothProvider>(context, listen: false);
    if (!bt.connected) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Conecte-se ao robô primeiro')));
      return;
    }
    setState(() => _playing = true);
    try {
      await bt.sendSequence(_sequence);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Sequência enviada')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erro: ${e.toString()}')));
    } finally {
      setState(() => _playing = false);
    }
  }

  Widget _buildDPad() {
    return Container(
      width: 220,
      height: 220,
      decoration:
          BoxDecoration(color: AppColors.primaryRed, shape: BoxShape.circle),
      child: Center(
        child: Stack(
          children: [
            // Up
            Positioned(
              top: 18,
              left: 86,
              right: 86,
              child: IconButton(
                icon:
                    Icon(Icons.arrow_drop_up, size: 36, color: Colors.black87),
                onPressed: () => _addCommand('UP'),
              ),
            ),
            // Down
            Positioned(
              bottom: 18,
              left: 86,
              right: 86,
              child: IconButton(
                icon: Icon(Icons.arrow_drop_down,
                    size: 36, color: Colors.black87),
                onPressed: () => _addCommand('DOWN'),
              ),
            ),
            // Left
            Positioned(
              left: 18,
              top: 86,
              bottom: 86,
              child: IconButton(
                icon: Icon(Icons.arrow_left, size: 36, color: Colors.black87),
                onPressed: () => _addCommand('LEFT'),
              ),
            ),
            // Right
            Positioned(
              right: 18,
              top: 86,
              bottom: 86,
              child: IconButton(
                icon: Icon(Icons.arrow_right, size: 36, color: Colors.black87),
                onPressed: () => _addCommand('RIGHT'),
              ),
            ),
            // Center (clear)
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
                  child: Icon(Icons.close, color: Colors.black54),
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
        title: Text('Digital'),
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
            // Left DPad
            _buildDPad(),
            SizedBox(width: 28),

            // Middle area: sequence preview and controls
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Sequence preview box
                  Container(
                    height: 120,
                    padding: EdgeInsets.all(12),
                    margin: EdgeInsets.only(bottom: 18),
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
                                Text('Sem comandos',
                                    style: TextStyle(color: Colors.black54))
                              ]
                            : _sequence
                                .map((s) => Container(
                                      margin:
                                          EdgeInsets.symmetric(horizontal: 8),
                                      padding: EdgeInsets.all(12),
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

                  // Play / Pause buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: _playing ? null : _playSequence,
                        style: ElevatedButton.styleFrom(
                            shape: CircleBorder(),
                            padding: EdgeInsets.all(18),
                            backgroundColor: Colors.white),
                        child: Icon(Icons.play_arrow, color: Colors.black87),
                      ),
                      SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: _playing
                            ? () => setState(() => _playing = false)
                            : null,
                        style: ElevatedButton.styleFrom(
                            shape: CircleBorder(),
                            padding: EdgeInsets.all(18),
                            backgroundColor: Colors.white),
                        child: Icon(Icons.pause, color: Colors.black87),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Right: placeholder/logo bottom-right
            SizedBox(width: 24),
            Column(
              children: [
                Spacer(),
                Image.asset('assets/images/NERoLogo.png', width: 80),
              ],
            )
          ],
        ),
      ),
    );
  }
}

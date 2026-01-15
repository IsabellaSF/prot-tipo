import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';

class MenuPage extends StatelessWidget {
  final List<Map<String, String>> items = [
    {'label': 'Digital', 'route': '/digital'},
    {'label': 'geometria', 'route': '/geometry'},
    {'label': 'Temporizador', 'route': '/timer'},
    {'label': 'joystick', 'route': '/joystick'},
    {'label': 'giroscópio', 'route': '/gyroscope'},
    {'label': 'ajuste de pwm', 'route': '/pwm'},
  ];

  void _showHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Como usar o Tagbot', style: AppTextStyles.h2()),
        content: Text(
          '1. Conecte-se pelo menu Bluetooth.\n'
          '2. Escolha um modo de controle (Digital, Joystick, etc.).\n'
          '3. Use os controles na tela para comandar o robô.\n\n'
          'Este app funciona melhor em landscape e foi projetado para Android.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Fechar')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBrown,
      body: SafeArea(
        child: Stack(
          children: [
            // TagBot icon top-left
            Positioned(
              left: 12,
              top: 12,
              child: CircleAvatar(
                backgroundColor: Colors.transparent,
                radius: 26,
                child: Image.asset('assets/images/TagBotIcon.png',
                    width: 40, height: 40),
              ),
            ),

            // Grid center
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 1100),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      mainAxisSpacing: 32,
                      crossAxisSpacing: 48,
                      childAspectRatio: 1,
                      padding:
                          EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      children: items.map((it) {
                        return GestureDetector(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text('Abrir: ${it['label']}')));
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryRed,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Icon(Icons.widgets,
                                      color: Colors.black87, size: 40),
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                it['label']!.toUpperCase(),
                                style: GoogleFonts.orbitron(
                                    fontSize: 16, color: Colors.white),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),

                    SizedBox(height: 18),

                    // social icons and help
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset('assets/images/InstagramIcon.png',
                            width: 28),
                        SizedBox(width: 12),
                        Image.asset('assets/images/GithubIcon.png', width: 28),
                        SizedBox(width: 12),
                        Image.asset('assets/images/NERoLogo.png', width: 28),
                        SizedBox(width: 12),
                        IconButton(
                          icon: Icon(Icons.help_outline, color: Colors.white),
                          onPressed: () => _showHelp(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // nero text bottom-right
            Positioned(
              right: 16,
              bottom: 12,
              child: Text('nero', style: TextStyle(color: Colors.white70)),
            ),
          ],
        ),
      ),
    );
  }
}

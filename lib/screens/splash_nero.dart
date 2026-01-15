import 'package:flutter/material.dart';

class SplashNero extends StatefulWidget {
  @override
  _SplashNeroState createState() => _SplashNeroState();
}

class _SplashNeroState extends State<SplashNero> {
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 1400), () {
      Navigator.of(context).pushReplacementNamed('/tagbot');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final logoWidth = constraints.maxWidth * 0.7;
                return ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: logoWidth),
                  child: Image.asset(
                    'assets/nero.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Text(
                      'nero',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 6,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

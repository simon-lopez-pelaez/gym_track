
import 'package:flutter/material.dart';

import '../../domain/use_cases/activar_premium.dart';

class HaztePremiumPantalla extends StatefulWidget {
  const HaztePremiumPantalla({super.key, required this.activarPremium});

  final ActivarPremium activarPremium;

  @override
  State<HaztePremiumPantalla> createState() => _HaztePremiumPantallaState();
}

class _HaztePremiumPantallaState extends State<HaztePremiumPantalla> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hazte Premium')),
      body: const Center(
        child: Text('Oferta Premium'),
      ),
    );
  }
}

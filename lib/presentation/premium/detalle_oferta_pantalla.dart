import 'package:flutter/material.dart';

import '../../domain/entities/oferta.dart';
import '../tema/tema_gym_track.dart';
import '../widgets/chips_gym_track.dart';
import 'view_models/tienda_view_model.dart';

Color _dorado(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFF5B301)
        : const Color(0xFFB98200);

class DetalleOfertaPantalla extends StatelessWidget {
  const DetalleOfertaPantalla({
    super.key,
    required this.oferta,
    required this.esPremium,
  });

  final Oferta oferta;
  final bool esPremium;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final String? etiqueta = oferta.etiquetaPromo;
    final tieneDescuento =
        TiendaViewModel.descuentoTexto(oferta, esPremium: esPremium).isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Oferta')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  Icon(Icons.local_offer, size: 56, color: esquema.primary),
                  if (etiqueta != null && etiqueta.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    EtiquetaChip(etiqueta, destacado: true),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(oferta.titulo, style: tema.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(oferta.descripcion),
          if (oferta.beneficios.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Beneficios', style: tema.textTheme.titleMedium),
            for (final beneficio in oferta.beneficios)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 20,
                      color: TemaGymTrack.exito(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(beneficio)),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Precios', style: tema.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _FilaPrecio(
                    'Precio normal',
                    TiendaViewModel.precioNormalTexto(oferta),
                    tachado: tieneDescuento,
                  ),
                  _FilaPrecio(
                    'Con promoción',
                    TiendaViewModel.precioPromocionTexto(oferta),
                    destacado: !esPremium,
                  ),
                  _FilaPrecio(
                    'Con Premium',
                    TiendaViewModel.precioPremiumTexto(oferta),
                    destacado: esPremium,
                    color: _dorado(context),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Plan agregado')),
            ),
            child: const Text('Obtener'),
          ),
          if (!esPremium) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.workspace_premium, color: _dorado(context)),
                        const SizedBox(width: 8),
                        Text(
                          'Con Premium pagas menos',
                          style: tema.textTheme.titleMedium,
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () =>
                            Navigator.of(context).pushNamed('/hazte-premium'),
                        child: const Text('Hazte Premium'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilaPrecio extends StatelessWidget {
  const _FilaPrecio(
    this.etiqueta,
    this.valor, {
    this.tachado = false,
    this.destacado = false,
    this.color,
  });

  final String etiqueta;
  final String valor;
  final bool tachado;
  final bool destacado;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta),
          Text(
            valor,
            style: TextStyle(
              fontWeight: destacado ? FontWeight.bold : FontWeight.normal,
              decoration: tachado ? TextDecoration.lineThrough : null,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
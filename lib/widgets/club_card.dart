import 'package:flutter/material.dart';

import '../models/club.dart';

/// Cartão de um clube na lista.
class ClubCard extends StatelessWidget {
  const ClubCard({super.key, required this.club, this.onTap, this.badge});

  final Club club;
  final VoidCallback? onTap;
  final Widget? badge; // ex.: etiqueta de estado (gestor)

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sports = club.sports.toList()..sort();
    final price = club.minPrice;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Foto do clube: por agora um ícone (as imagens vêm mais tarde)
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.sports_tennis,
                    size: 32, color: theme.colorScheme.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      club.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.place_outlined, size: 16),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(club.city,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (badge != null) badge!,
                        for (final s in sports)
                          Chip(
                            label: Text(sportLabel(s)),
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                          ),
                        if (price != null)
                          Text(
                            'desde ${price.toStringAsFixed(price % 1 == 0 ? 0 : 2)} €/h',
                            style: theme.textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

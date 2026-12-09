import 'package:material_ui/material_ui.dart';

import '../models/club.dart';
import '../models/court.dart';

/// Cartão de um campo, com preço, horário e botão para ver horários.
class CourtCard extends StatelessWidget {
  const CourtCard({super.key, required this.court, required this.onViewSlots});

  final Court court;
  final VoidCallback onViewSlots;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(court.name,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                ),
                Text('${formatPrice(court.pricePerHour)}/h',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                Chip(
                  label: Text(sportLabel(court.sport)),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                ),
                Chip(
                  label: Text(court.isCovered ? 'Coberto' : 'Ao ar livre'),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                ),
                if (court.surface != null)
                  Chip(
                    label: Text(court.surface!),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Aberto das ${court.openTime} às ${court.closeTime} · '
                  'jogos de ${court.slotMinutes} min',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: onViewSlots,
                child: const Text('Ver horários'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

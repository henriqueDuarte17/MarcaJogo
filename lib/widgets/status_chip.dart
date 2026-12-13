import 'package:material_ui/material_ui.dart';

// etiqueta que mostra se o clube está aprovado ou pendente
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.approved});

  final bool approved;

  @override
  Widget build(BuildContext context) {
    return Chip(
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      avatar: Icon(
        approved ? Icons.check_circle : Icons.hourglass_top,
        size: 16,
      ),
      label: Text(approved ? 'Aprovado' : 'Pendente de aprovação'),
      backgroundColor:
      approved ? Colors.green.shade100 : Colors.orange.shade100,
      side: BorderSide.none,
    );
  }
}

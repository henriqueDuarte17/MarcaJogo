import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../models/booking.dart';
import '../../providers/auth_provider.dart';
import '../../providers/manager_bookings_provider.dart';

class ManagerBookingsTab extends StatefulWidget {
  const ManagerBookingsTab({super.key});

  @override
  State<ManagerBookingsTab> createState() => _ManagerBookingsTabState();
}

class _ManagerBookingsTabState extends State<ManagerBookingsTab> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBookingsForDate(_selectedDate);
    });
  }

  void _loadBookingsForDate(DateTime date) {
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      context.read<ManagerBookingsProvider>().loadBookingsForDate(user.id, date);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)), // Permite ver histórico 1 ano
      lastDate: DateTime.now().add(const Duration(days: 90)), // Ver 3 meses para a frente
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _loadBookingsForDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ManagerBookingsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservas do Clube'),
      ),
      body: Column(
        children: [
          // Selecionador de Data
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('EEEE, d MMMM', 'pt_PT').format(_selectedDate),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _selectDate(context),
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('Mudar'),
                ),
              ],
            ),
          ),

          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : provider.error != null
                    ? Center(child: Text(provider.error!))
                    : provider.bookings.isEmpty
                        ? const Center(child: Text('Nenhuma reserva neste dia.'))
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: provider.bookings.length,
                            itemBuilder: (context, index) {
                              return _ManagerBookingCard(booking: provider.bookings[index]);
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class _ManagerBookingCard extends StatelessWidget {
  final Booking booking;

  const _ManagerBookingCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCanceled = booking.status == 'cancelada';
    final isPast = booking.startTime.isBefore(DateTime.now());

    // Se estiver cancelada ou no passado, o gestor já não a pode cancelar
    final canCancel = !isCanceled && !isPast;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    booking.courtName ?? 'Campo Desconhecido',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                if (isCanceled)
                  Chip(
                    label: const Text('Cancelada'),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: Colors.red.shade100,
                    side: BorderSide.none,
                  ),
                if (!isCanceled && isPast)
                  Chip(
                    label: const Text('Concluída'),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: Colors.grey.shade300,
                    side: BorderSide.none,
                  ),
                if (!isCanceled && !isPast)
                  Chip(
                    label: const Text('Confirmada'),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: Colors.green.shade100,
                    side: BorderSide.none,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(booking.clubName ?? 'Clube', style: theme.textTheme.bodyMedium),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.person, size: 16),
                const SizedBox(width: 8),
                Text('Jogador ID: ${booking.playerId.substring(0, 8)}...'), // Na versão final pode fazer-se JOIN com o nome do utilizador
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.access_time, size: 16),
                const SizedBox(width: 8),
                Text('${DateFormat('HH:mm').format(booking.startTime)} - ${DateFormat('HH:mm').format(booking.endTime)}'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.euro, size: 16),
                const SizedBox(width: 8),
                Text('${booking.price.toStringAsFixed(2)} € pagos'),
              ],
            ),
            if (canCancel) ...[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(foregroundColor: Colors.red),
                  onPressed: () => _confirmCancel(context),
                  child: const Text('Cancelar Reserva'),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final provider = context.read<ManagerBookingsProvider>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancelar Reserva'),
        content: const Text('Tens a certeza que desejas cancelar a reserva deste cliente? A ação é irreversível.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Não')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Sim, cancelar')),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final success = await provider.cancelBooking(booking.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(success ? 'Reserva cancelada.' : 'Erro ao cancelar reserva.')),
        );
      }
    }
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../models/booking.dart';
import '../../providers/auth_provider.dart';
import '../../providers/player_bookings_provider.dart';

class PlayerBookingsTab extends StatefulWidget {
  const PlayerBookingsTab({super.key});

  @override
  State<PlayerBookingsTab> createState() => _PlayerBookingsTabState();
}

class _PlayerBookingsTabState extends State<PlayerBookingsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().user;
      if (user != null) {
        context.read<PlayerBookingsProvider>().loadMyBookings(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('As Minhas Reservas'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Próximas'),
              Tab(text: 'Histórico'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _UpcomingBookingsList(),
            _PastBookingsList(),
          ],
        ),
      ),
    );
  }
}

class _UpcomingBookingsList extends StatelessWidget {
  const _UpcomingBookingsList();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlayerBookingsProvider>();

    if (provider.isLoading && provider.upcomingBookings.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.upcomingBookings.isEmpty) {
      return Center(child: Text(provider.error!));
    }

    if (provider.upcomingBookings.isEmpty) {
      return const Center(child: Text('Não tens reservas futuras.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.upcomingBookings.length,
      itemBuilder: (context, index) {
        return _BookingCard(booking: provider.upcomingBookings[index], isUpcoming: true);
      },
    );
  }
}

class _PastBookingsList extends StatelessWidget {
  const _PastBookingsList();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlayerBookingsProvider>();

    if (provider.isLoading && provider.pastBookings.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.pastBookings.isEmpty) {
      return Center(child: Text(provider.error!));
    }

    if (provider.pastBookings.isEmpty) {
      return const Center(child: Text('Ainda não tens histórico de reservas.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.pastBookings.length,
      itemBuilder: (context, index) {
        return _BookingCard(booking: provider.pastBookings[index], isUpcoming: false);
      },
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final bool isUpcoming;

  const _BookingCard({required this.booking, required this.isUpcoming});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCanceled = booking.status == 'cancelada';

    // Se estiver a menos de 24 horas, não deve permitir cancelamento
    final canCancel = isUpcoming && !isCanceled && booking.startTime.difference(DateTime.now()).inHours >= 24;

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
                    booking.clubName ?? 'Clube Desconhecido',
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
              ],
            ),
            const SizedBox(height: 4),
            Text(booking.courtName ?? 'Campo Desconhecido', style: theme.textTheme.bodyMedium),
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16),
                const SizedBox(width: 8),
                Text(DateFormat('dd/MM/yyyy').format(booking.startTime)),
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
                Text('${booking.price.toStringAsFixed(2)} €'),
              ],
            ),
            if (isUpcoming && !isCanceled) ...[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(foregroundColor: Colors.red),
                  onPressed: canCancel ? () => _confirmCancel(context) : null,
                  child: Text(canCancel ? 'Cancelar Reserva' : 'Impossível Cancelar (<24h)'),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final provider = context.read<PlayerBookingsProvider>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancelar Reserva'),
        content: const Text('Tens a certeza que desejas cancelar esta reserva?'),
        actions: [
          TextButton(onPressed: () => ctx.pop(false), child: const Text('Não')),
          FilledButton(onPressed: () => ctx.pop(true), child: const Text('Sim, cancelar')),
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

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../models/court.dart';
import '../../models/booking.dart';
import '../../providers/auth_provider.dart';
import '../../repositories/booking_repository.dart';

class CourtBookingScreen extends StatefulWidget {
  final Court court;

  const CourtBookingScreen({super.key, required this.court});

  @override
  State<CourtBookingScreen> createState() => _CourtBookingScreenState();
}

class _CourtBookingScreenState extends State<CourtBookingScreen> {
  final _bookingRepo = BookingRepository();

  DateTime _selectedDate = DateTime.now();
  List<BookedSlot> _bookedSlots = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSlotsForDate(_selectedDate);
  }

  Future<void> _loadSlotsForDate(DateTime date) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final slots = await _bookingRepo.fetchBookedSlots(widget.court.id, date);
      if (mounted) {
        setState(() {
          _bookedSlots = slots;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Não foi possível carregar as reservas.';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _loadSlotsForDate(picked);
    }
  }

  List<DateTime> _generateAvailableSlots() {
    final slots = <DateTime>[];

    // Parse open and close times
    final openParts = widget.court.openTime.split(':');
    final closeParts = widget.court.closeTime.split(':');

    if (openParts.length < 2 || closeParts.length < 2) return slots;

    var currentTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      int.parse(openParts[0]),
      int.parse(openParts[1]),
    );

    final endTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      int.parse(closeParts[0]),
      int.parse(closeParts[1]),
    );

    final now = DateTime.now();

    while (currentTime.isBefore(endTime)) {
      final slotEnd = currentTime.add(Duration(minutes: widget.court.slotMinutes));

      // Check if slot overlaps with close time
      if (slotEnd.isAfter(endTime)) break;

      // Check if slot is in the past
      if (currentTime.isAfter(now)) {
        // Check if slot is already booked
        final isBooked = _bookedSlots.any((b) =>
            (currentTime.isBefore(b.endTime) && slotEnd.isAfter(b.startTime)));

        if (!isBooked) {
          slots.add(currentTime);
        }
      }

      currentTime = slotEnd;
    }

    return slots;
  }

  Future<void> _bookSlot(DateTime startTime) async {
    final endTime = startTime.add(Duration(minutes: widget.court.slotMinutes));

    // Calculate price based on slot duration
    final price = widget.court.pricePerHour * (widget.court.slotMinutes / 60.0);

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar Reserva'),
        content: Text(
          'Campo: ${widget.court.name}\n'
          'Data: ${DateFormat('dd/MM/yyyy').format(startTime)}\n'
          'Hora: ${DateFormat('HH:mm').format(startTime)} - ${DateFormat('HH:mm').format(endTime)}\n'
          'Preço: ${formatPrice(price)}'
        ),
        actions: [
          TextButton(onPressed: () => ctx.pop(false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => ctx.pop(true), child: const Text('Confirmar')),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isLoading = true);

    try {
      final user = context.read<AuthProvider>().user!;
      await _bookingRepo.createBooking(
        courtId: widget.court.id,
        playerId: user.id,
        startTime: startTime,
        endTime: endTime,
        price: price,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reserva efetuada com sucesso!')),
      );

      // Recarregar os slots
      _loadSlotsForDate(_selectedDate);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao reservar: $e')),
      );
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableSlots = _generateAvailableSlots();

    return Scaffold(
      appBar: AppBar(
        title: Text('Reservar ${widget.court.name}'),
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
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text(_error!))
                    : availableSlots.isEmpty
                        ? const Center(child: Text('Não há horários disponíveis para este dia.'))
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: availableSlots.length,
                            itemBuilder: (context, index) {
                              final slotStart = availableSlots[index];
                              final slotEnd = slotStart.add(Duration(minutes: widget.court.slotMinutes));

                              final price = widget.court.pricePerHour * (widget.court.slotMinutes / 60.0);

                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: const Icon(Icons.access_time),
                                  title: Text('${DateFormat('HH:mm').format(slotStart)} - ${DateFormat('HH:mm').format(slotEnd)}'),
                                  subtitle: Text(formatPrice(price)),
                                  trailing: FilledButton(
                                    onPressed: () => _bookSlot(slotStart),
                                    child: const Text('Reservar'),
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

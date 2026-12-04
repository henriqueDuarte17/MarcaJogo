import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/club_detail_provider.dart';
import '../../widgets/court_card.dart';
import '../../widgets/status_chip.dart';

class ManagerClubDetailScreen extends StatelessWidget {
  const ManagerClubDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClubDetailProvider>();
    final club = provider.club;

    if (provider.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (provider.error != null || club == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalhe do Clube')),
        body: Center(child: Text(provider.error ?? 'Clube não encontrado.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(club.name),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${club.city} • ${club.address}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              StatusChip(approved: club.isApproved),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Campos do Clube',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              FilledButton.icon(
                onPressed: () => context.push('/manager/club/${club.id}/create-court').then((_) {
                  provider.load(); // Recarrega os campos após voltar
                }),
                icon: const Icon(Icons.add),
                label: const Text('Adicionar'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (provider.courts.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(child: Text('Ainda não tens campos neste clube.')),
            )
          else
            ...provider.courts.map((court) => CourtCard(court: court, onViewSlots: () {})),
        ],
      ),
    );
  }
}

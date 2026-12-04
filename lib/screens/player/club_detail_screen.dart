import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/club_detail_provider.dart';
import '../../widgets/court_card.dart';
import '../../widgets/state_views.dart';

/// Detalhe de um clube: informação e lista de campos (lidos do Supabase).
class ClubDetailScreen extends StatelessWidget {
  const ClubDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClubDetailProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(provider.club?.name ?? 'Clube')),
      body: _buildBody(context, provider),
    );
  }

  Widget _buildBody(BuildContext context, ClubDetailProvider provider) {
    final club = provider.club;

    // 1) A carregar pela primeira vez
    if (provider.isLoading && club == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // 2) Erro sem nada para mostrar
    if (club == null) {
      return ErrorView(
        message: provider.error ?? 'Clube não encontrado.',
        onRetry: provider.load,
      );
    }

    // 3) Clube carregado
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(club.name,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.place_outlined,
                    text: '${club.address}, ${club.city}',
                  ),
                  if (club.phone != null)
                    _InfoRow(icon: Icons.phone_outlined, text: club.phone!),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Campos', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          if (provider.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(provider.error!,
                  style: TextStyle(color: theme.colorScheme.error)),
            ),
          if (provider.courts.isEmpty)
            const SizedBox(
              height: 200,
              child: EmptyView(
                icon: Icons.stadium_outlined,
                message: 'Este clube ainda não tem campos disponíveis.',
              ),
            )
          else
            for (final court in provider.courts)
              CourtCard(
                court: court,
                onViewSlots: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Reservas em breve')),
                ),
              ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

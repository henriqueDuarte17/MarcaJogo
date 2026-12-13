import 'package:material_ui/material_ui.dart';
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
        actions: [
          // Abre o formulário em modo edição. Quando o gestor volta,
          // recarregamos o clube para mostrar os dados atualizados.
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Editar Clube',
            onPressed: () => context
                .push('/manager/club/${club.id}/edit', extra: club)
                .then((_) => provider.load()),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            tooltip: 'Eliminar Clube',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Eliminar Clube?'),
                  content: const Text(
                      'Esta ação não pode ser desfeita. Todos os campos e reservas associadas serão apagados.'),
                  actions: [
                    TextButton(onPressed: () => ctx.pop(false), child: const Text('Cancelar')),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: () => ctx.pop(true),
                      child: const Text('Eliminar'),
                    ),
                  ],
                ),
              );

              if (confirm == true && context.mounted) {
                try {
                  await provider.deleteClub();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Clube eliminado.')),
                    );
                    context.pop(); // Volta à lista de clubes
                  }
                } catch (e) {
                  // O ecrã pode ter sido fechado enquanto esperávamos pelo servidor.
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erro ao eliminar: $e')),
                  );
                }
              }
            },
          ),
        ],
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
          // Aviso para clubes antigos sem coordenadas: não aparecem no mapa dos jogadores.
          if (club.lat == null || club.lng == null) ...[
            const SizedBox(height: 12),
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: const ListTile(
                leading: Icon(Icons.location_off),
                title: Text('Sem localização definida'),
                subtitle: Text(
                    'Os jogadores não veem este clube no mapa. Toca no lápis para escolher a localização.'),
              ),
            ),
          ],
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
            ...provider.courts.map((court) => Row(
                  children: [
                    Expanded(child: CourtCard(court: court, onViewSlots: () {})),
                    // Editar o campo; ao voltar, recarrega a lista de campos.
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: Colors.grey),
                      tooltip: 'Editar campo',
                      onPressed: () => context
                          .push('/manager/club/${club.id}/edit-court', extra: court)
                          .then((_) => provider.load()),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.grey),
                      tooltip: 'Eliminar campo',
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Eliminar Campo?'),
                            content: Text('Tem a certeza que deseja eliminar o ${court.name}?'),
                            actions: [
                              TextButton(onPressed: () => ctx.pop(false), child: const Text('Cancelar')),
                              FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                                onPressed: () => ctx.pop(true),
                                child: const Text('Eliminar'),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          try {
                            await provider.deleteCourt(court.id);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Campo eliminado.')),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Erro ao eliminar: $e')),
                              );
                            }
                          }
                        }
                      },
                    ),
                  ],
                )),
        ],
      ),
    );
  }
}

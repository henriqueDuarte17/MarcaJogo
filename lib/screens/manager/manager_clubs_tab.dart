import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/clubs_provider.dart';
import '../../widgets/club_card.dart';
import '../../widgets/status_chip.dart';

class ManagerClubsTab extends StatefulWidget {
  const ManagerClubsTab({super.key});

  @override
  State<ManagerClubsTab> createState() => _ManagerClubsTabState();
}

class _ManagerClubsTabState extends State<ManagerClubsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().user;
      if (user != null) {
        context.read<ClubsProvider>().loadMine(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ClubsProvider>();
    final myClubs = provider.myClubs;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Os Meus Clubes'),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null
              ? Center(child: Text(provider.error!))
              : myClubs.isEmpty
                  ? const Center(child: Text('Ainda não tens nenhum clube criado.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: myClubs.length,
                      itemBuilder: (context, index) {
                        final club = myClubs[index];
                        return ClubCard(
                          club: club,
                          // Mostra ao gestor se o clube já foi aprovado pelo admin
                          badge: StatusChip(approved: club.isApproved),
                          onTap: () => context.push('/manager/club/${club.id}'),
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/manager/create-club'),
        icon: const Icon(Icons.add),
        label: const Text('Criar Clube'),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/validators.dart';
import '../../models/club.dart';
import '../../providers/auth_provider.dart';
import '../../providers/clubs_provider.dart';
import '../../repositories/club_repository.dart';

// formulário para criar um clube novo ou editar um que já existe
class CreateClubScreen extends StatefulWidget {
  const CreateClubScreen({super.key, this.club});

  final Club? club; // clube a editar, se for null é para criar um novo

  @override
  State<CreateClubScreen> createState() => _CreateClubScreenState();
}

class _CreateClubScreenState extends State<CreateClubScreen> {
  final _formKey = GlobalKey<FormState>();

  // late porque usam o widget.club, na edição começam com os dados do clube
  late final _nameCtrl = TextEditingController(text: widget.club?.name);
  late final _cityCtrl = TextEditingController(text: widget.club?.city);
  late final _addressCtrl = TextEditingController(text: widget.club?.address);
  late final _phoneCtrl = TextEditingController(text: widget.club?.phone);

  LatLng? _location; // posição escolhida no mapa

  bool _showLocationError = false; // fica true se tentar gravar sem localização

  bool _isLoading = false;

  bool get _isEditing => widget.club != null;

  @override
  void initState() {
    super.initState();
    // se o clube já tinha coordenadas começa com elas
    final club = widget.club;
    if (club != null && club.lat != null && club.lng != null) {
      _location = LatLng(club.lat!, club.lng!);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cityCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  // abre o mapa e espera pela posição que o gestor escolher
  Future<void> _pickLocation() async {
    final picked = await context.push<LatLng>(
      '/manager/pick-location',
      extra: _location, // envia a posição atual para o mapa abrir lá
    );
    // se voltou para trás sem confirmar o picked vem null
    if (picked != null) {
      setState(() {
        _location = picked;
        _showLocationError = false;
      });
    }
  }

  Future<void> _submit() async {
    // valida os campos de texto e a localização
    final formOk = _formKey.currentState!.validate();
    if (_location == null) setState(() => _showLocationError = true);
    if (!formOk || _location == null) return;

    setState(() => _isLoading = true);

    try {
      final user = context.read<AuthProvider>().user!;
      final repo = ClubRepository();
      final phone = _phoneCtrl.text.trim();

      if (_isEditing) {
        await repo.updateClub(
          id: widget.club!.id,
          name: _nameCtrl.text.trim(),
          city: _cityCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
          phone: phone.isEmpty ? null : phone, // telefone vazio fica null na BD
          lat: _location!.latitude,
          lng: _location!.longitude,
        );
      } else {
        await repo.createClub(
          managerId: user.id,
          name: _nameCtrl.text.trim(),
          city: _cityCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
          phone: phone.isEmpty ? null : phone,
          lat: _location!.latitude,
          lng: _location!.longitude,
        );
      }

      if (!mounted) return;

      // Recarregar a lista de clubes do gestor
      await context.read<ClubsProvider>().loadMine(user.id);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          // o clube novo fica pendente até o admin aprovar
          content: Text(_isEditing
              ? 'Clube atualizado!'
              : 'Clube criado! Fica visível aos jogadores depois de aprovado pelo administrador.'),
        ),
      );
      context.pop(true); // Voltar ao ecrã anterior
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao gravar clube: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // cartão que mostra se a localização já foi escolhida e o botão para abrir o mapa
  Widget _buildLocationField(ThemeData theme) {
    final hasLocation = _location != null;
    final color = _showLocationError ? theme.colorScheme.error : theme.colorScheme.primary;

    return Card.outlined(
      child: ListTile(
        leading: Icon(hasLocation ? Icons.place : Icons.add_location_alt_outlined, color: color),
        title: Text(hasLocation ? 'Localização definida' : 'Localização no mapa'),
        subtitle: Text(
          hasLocation
              // 5 casas decimais dá mais ou menos 1 metro de precisão
              ? '${_location!.latitude.toStringAsFixed(5)}, ${_location!.longitude.toStringAsFixed(5)}'
              : _showLocationError
                  ? 'Escolhe a localização do clube no mapa'
                  : 'Necessária para o clube aparecer no mapa',
          style: _showLocationError ? TextStyle(color: theme.colorScheme.error) : null,
        ),
        trailing: TextButton(
          onPressed: _pickLocation,
          child: Text(hasLocation ? 'Alterar' : 'Escolher'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar Clube' : 'Novo Clube')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nome do Clube',
                        prefixIcon: Icon(Icons.business),
                      ),
                      validator: (v) => Validators.notEmpty(v, field: 'Nome do Clube'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _cityCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Cidade',
                        prefixIcon: Icon(Icons.location_city),
                      ),
                      validator: (v) => Validators.notEmpty(v, field: 'Cidade'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _addressCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Morada Completa',
                        prefixIcon: Icon(Icons.map),
                      ),
                      validator: (v) => Validators.notEmpty(v, field: 'Morada'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Telefone de Contacto (opcional)',
                        prefixIcon: Icon(Icons.phone),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildLocationField(theme),
                    const SizedBox(height: 32),
                    FilledButton(
                      onPressed: _isLoading ? null : _submit,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_isEditing ? 'Guardar Alterações' : 'Gravar Clube'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

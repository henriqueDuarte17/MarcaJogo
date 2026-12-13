import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/validators.dart';
import '../../models/club.dart';
import '../../providers/auth_provider.dart';
import '../../providers/clubs_provider.dart';
import '../../repositories/club_repository.dart';

/// Formulário de clube, usado para CRIAR e para EDITAR.
/// - Sem [club]: modo criação (faz insert na tabela clubs).
/// - Com [club]: modo edição (os campos vêm preenchidos e faz update).
class CreateClubScreen extends StatefulWidget {
  const CreateClubScreen({super.key, this.club});

  /// Clube a editar. Se for null, estamos a criar um clube novo.
  final Club? club;

  @override
  State<CreateClubScreen> createState() => _CreateClubScreenState();
}

class _CreateClubScreenState extends State<CreateClubScreen> {
  final _formKey = GlobalKey<FormState>();

  // "late" porque usam o widget.club, que só existe depois de o State ser criado.
  // Em modo edição começam com os valores atuais do clube.
  late final _nameCtrl = TextEditingController(text: widget.club?.name);
  late final _cityCtrl = TextEditingController(text: widget.club?.city);
  late final _addressCtrl = TextEditingController(text: widget.club?.address);
  late final _phoneCtrl = TextEditingController(text: widget.club?.phone);

  /// Posição do clube escolhida no mapa (null = ainda não escolhida).
  LatLng? _location;

  /// Fica true se o gestor tentar gravar sem escolher a localização.
  bool _showLocationError = false;

  bool _isLoading = false;

  bool get _isEditing => widget.club != null;

  @override
  void initState() {
    super.initState();
    // Em modo edição, se o clube já tinha coordenadas, começamos com elas.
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

  /// Abre o ecrã do mapa e espera pela posição que o gestor escolher.
  Future<void> _pickLocation() async {
    final picked = await context.push<LatLng>(
      '/manager/pick-location',
      extra: _location, // envia a posição atual para o mapa abrir lá
    );
    // Se o gestor voltou para trás sem confirmar, picked vem null.
    if (picked != null) {
      setState(() {
        _location = picked;
        _showLocationError = false;
      });
    }
  }

  Future<void> _submit() async {
    // Valida os campos de texto e, à parte, a localização.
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
          // Um clube novo fica pendente até o admin o aprovar, por isso avisamos o gestor.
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

  /// Cartão que mostra se a localização já foi escolhida, com botão para o mapa.
  Widget _buildLocationField(ThemeData theme) {
    final hasLocation = _location != null;
    final color = _showLocationError ? theme.colorScheme.error : theme.colorScheme.primary;

    return Card.outlined(
      child: ListTile(
        leading: Icon(hasLocation ? Icons.place : Icons.add_location_alt_outlined, color: color),
        title: Text(hasLocation ? 'Localização definida' : 'Localização no mapa'),
        subtitle: Text(
          hasLocation
              // 5 casas decimais = precisão de cerca de 1 metro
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

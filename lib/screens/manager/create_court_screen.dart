import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/validators.dart';
import '../../models/court.dart';
import '../../repositories/court_repository.dart';

/// Formulário de campos, usado para CRIAR (um ou vários) e para EDITAR um campo.
/// - Sem [court]: modo criação (insert; pode criar vários de uma vez).
/// - Com [court]: modo edição (campos preenchidos e update de um só campo).
class CreateCourtScreen extends StatefulWidget {
  final String clubId;

  /// Campo a editar. Se for null, estamos a criar campos novos.
  final Court? court;

  const CreateCourtScreen({super.key, required this.clubId, this.court});

  @override
  State<CreateCourtScreen> createState() => _CreateCourtScreenState();
}

class _CreateCourtScreenState extends State<CreateCourtScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _openTimeCtrl = TextEditingController(text: '09:00');
  final _closeTimeCtrl = TextEditingController(text: '22:00');

  String _sport = 'padel';
  bool _isCovered = false;
  int _slotMinutes = 90;
  bool _isLoading = false;

  // so existe um tipo de piso possível para padel
  int _quantity = 1;
  String _surface = 'Relva Sintética'; // Valor por defeito para padel

  // Pisos possíveis de cada desporto (os mesmos do menu "Piso / Superfície")
  static const _padelSurfaces = ['Relva Sintética'];
  static const _tenisSurfaces = ['Piso Duro', 'Relva', 'Terra Batida'];

  bool get _isEditing => widget.court != null;

  @override
  void initState() {
    super.initState();
    // Modo edição: preenche o formulário com os dados atuais do campo.
    final c = widget.court;
    if (c != null) {
      _nameCtrl.text = c.name;
      _priceCtrl.text = c.pricePerHour.toString();
      _openTimeCtrl.text = c.openTime;
      _closeTimeCtrl.text = c.closeTime;
      _sport = c.sport;
      _isCovered = c.isCovered;
      // A BD só aceita 60 ou 90; qualquer outro valor passa para 90.
      _slotMinutes = c.slotMinutes == 60 ? 60 : 90;
      // O menu só aceita pisos da lista; se o guardado não existir, usa o primeiro.
      final options = _sport == 'padel' ? _padelSurfaces : _tenisSurfaces;
      _surface = options.contains(c.surface) ? c.surface! : options.first;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _openTimeCtrl.dispose();
    _closeTimeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final baseName = _nameCtrl.text.trim();
      final price = double.parse(_priceCtrl.text.trim().replaceAll(',', '.'));
      final open = _openTimeCtrl.text.trim();
      final close = _closeTimeCtrl.text.trim();

      // Modo edição: atualiza só este campo e volta para trás.
      if (_isEditing) {
        await CourtRepository().updateCourt(
          id: widget.court!.id,
          name: baseName,
          sport: _sport,
          isCovered: _isCovered,
          pricePerHour: price,
          openTime: open,
          closeTime: close,
          slotMinutes: _slotMinutes,
          surface: _surface,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Campo atualizado!')),
        );
        context.pop();
        return;
      }

      // criar os campos em ciclo, consoante a quantidade selecionada
      for (int i = 1; i <= _quantity; i++) {
        // Se criar mais do que 1 campo, os campos vao ter o nome escrito e a frente o numero crescente
        final courtName = _quantity == 1 ? baseName : '$baseName $i';

        await CourtRepository().createCourt(
          clubId: widget.clubId,
          name: courtName,
          sport: _sport,
          isCovered: _isCovered,
          pricePerHour: price,
          openTime: open,
          closeTime: close,
          slotMinutes: _slotMinutes,
          surface: _surface,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(_quantity == 1
                ? 'Campo criado com sucesso!'
                : '$_quantity campos criados com sucesso!')),
      );
      context.pop(); // Voltar ao detalhe do clube
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao gravar campo(s): $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar Campo' : 'Adicionar Campos')),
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
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Nome (ex: Campo, Central)',
                              prefixIcon: Icon(Icons.sports_tennis),
                            ),
                            validator: (v) => Validators.notEmpty(v, field: 'Nome'),
                          ),
                        ),
                        // A quantidade só faz sentido ao criar (na edição é sempre 1 campo).
                        if (!_isEditing) const SizedBox(width: 16),
                        if (!_isEditing)
                        Expanded(
                          flex: 1,
                          child: TextFormField(
                            initialValue: '1',
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Quantidade',
                              prefixIcon: Icon(Icons.numbers),
                            ),
                            onChanged: (val) => _quantity = int.tryParse(val) ?? 1,
                            validator: (v) {
                              final q = int.tryParse(v ?? '');
                              if (q == null || q < 1) return 'Inválido';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _sport,
                            decoration: const InputDecoration(labelText: 'Desporto', prefixIcon: Icon(Icons.sports)),
                            items: const [
                              DropdownMenuItem(value: 'padel', child: Text('Padel')),
                              DropdownMenuItem(value: 'tenis', child: Text('Ténis')),
                            ],
                            onChanged: (val) {
                              setState(() {
                                _sport = val!;
                                // Ajusta automaticamente as superfícies ao mudar de desporto
                                if (_sport == 'padel') {
                                  _surface = 'Relva Sintética';
                                } else {
                                  _surface = 'Piso Duro'; // Piso por defeito para ténis
                                }
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _surface,
                            decoration: const InputDecoration(labelText: 'Piso / Superfície', prefixIcon: Icon(Icons.layers)),
                            items: _sport == 'padel'
                                ? const [
                                    DropdownMenuItem(value: 'Relva Sintética', child: Text('Relva Sintética')),
                                  ]
                                : const [
                                    DropdownMenuItem(value: 'Piso Duro', child: Text('Piso Duro')),
                                    DropdownMenuItem(value: 'Relva', child: Text('Relva')),
                                    DropdownMenuItem(value: 'Terra Batida', child: Text('Terra Batida')),
                                  ],
                            onChanged: _sport == 'padel'
                                ? null // No Padel a opção bloqueia na Relva Sintética
                                : (val) => setState(() => _surface = val!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _openTimeCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Abertura (HH:MM)',
                              prefixIcon: Icon(Icons.access_time),
                            ),
                            validator: (v) => Validators.notEmpty(v, field: 'Abertura'),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _closeTimeCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Fecho (HH:MM)',
                              prefixIcon: Icon(Icons.access_time_filled),
                            ),
                            validator: (v) => Validators.notEmpty(v, field: 'Fecho'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: _slotMinutes,
                            decoration: const InputDecoration(labelText: 'Duração Slots', prefixIcon: Icon(Icons.timer)),
                            items: const [
                              // Só 60 ou 90: é o que a base de dados aceita
                              // (constraint courts_slot_minutes_check).
                              DropdownMenuItem(value: 60, child: Text('60 mins')),
                              DropdownMenuItem(value: 90, child: Text('90 mins')),
                            ],
                            onChanged: (val) => setState(() => _slotMinutes = val!),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _priceCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Preço/Hora (€)',
                              prefixIcon: Icon(Icons.euro),
                            ),
                            validator: (v) {
                              final empty = Validators.notEmpty(v, field: 'Preço');
                              if (empty != null) return empty;
                              if (double.tryParse(v!.replaceAll(',', '.')) == null) {
                                return 'Preço inválido';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('Campo Coberto?'),
                      subtitle: const Text('Ativa se o campo for indoor ou tiver cobertura.'),
                      value: _isCovered,
                      onChanged: (val) => setState(() => _isCovered = val),
                    ),
                    const SizedBox(height: 32),
                    FilledButton(
                      onPressed: _isLoading ? null : _submit,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_isEditing ? 'Guardar Alterações' : 'Guardar Campo(s)'),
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

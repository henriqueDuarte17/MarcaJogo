import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/validators.dart';
import '../../repositories/court_repository.dart';

class CreateCourtScreen extends StatefulWidget {
  final String clubId;

  const CreateCourtScreen({super.key, required this.clubId});

  @override
  State<CreateCourtScreen> createState() => _CreateCourtScreenState();
}

class _CreateCourtScreenState extends State<CreateCourtScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _openTimeCtrl = TextEditingController(text: '09:00');
  final _closeTimeCtrl = TextEditingController(text: '22:00');
  final _surfaceCtrl = TextEditingController();

  String _sport = 'padel';
  bool _isCovered = false;
  int _slotMinutes = 90;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _openTimeCtrl.dispose();
    _closeTimeCtrl.dispose();
    _surfaceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await CourtRepository().createCourt(
        clubId: widget.clubId,
        name: _nameCtrl.text.trim(),
        sport: _sport,
        isCovered: _isCovered,
        pricePerHour: double.parse(_priceCtrl.text.trim().replaceAll(',', '.')),
        openTime: _openTimeCtrl.text.trim(),
        closeTime: _closeTimeCtrl.text.trim(),
        slotMinutes: _slotMinutes,
        surface: _surfaceCtrl.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Campo criado com sucesso!')),
      );
      context.pop(); // Voltar ao detalhe do clube
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao criar campo: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Adicionar Novo Campo')),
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
                        labelText: 'Nome do Campo (ex: Campo 1, Central, etc)',
                        prefixIcon: Icon(Icons.sports_tennis),
                      ),
                      validator: (v) => Validators.notEmpty(v, field: 'Nome'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _sport,
                            decoration: const InputDecoration(labelText: 'Desporto', prefixIcon: Icon(Icons.sports)),
                            items: const [
                              DropdownMenuItem(value: 'padel', child: Text('Padel')),
                              DropdownMenuItem(value: 'tenis', child: Text('Ténis')),
                            ],
                            onChanged: (val) => setState(() => _sport = val!),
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
                            value: _slotMinutes,
                            decoration: const InputDecoration(labelText: 'Duração Slots', prefixIcon: Icon(Icons.timer)),
                            items: const [
                              DropdownMenuItem(value: 60, child: Text('60 mins')),
                              DropdownMenuItem(value: 90, child: Text('90 mins')),
                              DropdownMenuItem(value: 120, child: Text('120 mins')),
                            ],
                            onChanged: (val) => setState(() => _slotMinutes = val!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _surfaceCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Piso / Superfície (ex: Alcatifa, Terra Batida)',
                        prefixIcon: Icon(Icons.layers),
                      ),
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
                          : const Text('Guardar Campo'),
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

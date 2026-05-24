import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/create_driver_request_input.dart';
import '../providers/marketplace_provider.dart';
import '../widgets/brazil_states.dart';

class DriverRequestFormPage extends StatefulWidget {
  const DriverRequestFormPage({super.key});

  @override
  State<DriverRequestFormPage> createState() => _DriverRequestFormPageState();
}

class _DriverRequestFormPageState extends State<DriverRequestFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _driverNameController = TextEditingController();
  final _cityController = TextEditingController();
  final _vehicleTypesController = TextEditingController(text: 'Hatch, Sedan');
  final _minimumYearController = TextEditingController(text: '2019');
  final _dailyPriceController = TextEditingController();
  final _weeklyPriceController = TextEditingController();
  final _monthlyPriceController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedState;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _driverNameController.dispose();
    _cityController.dispose();
    _vehicleTypesController.dispose();
    _minimumYearController.dispose();
    _dailyPriceController.dispose();
    _weeklyPriceController.dispose();
    _monthlyPriceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedState == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os dados principais da busca.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await context.read<MarketplaceProvider>().createDriverRequest(
            CreateDriverRequestInput(
              driverName: _driverNameController.text.trim(),
              state: _selectedState!,
              city: _cityController.text.trim(),
              acceptedVehicleTypes: _vehicleTypesController.text.trim(),
              minimumYear: _minimumYearController.text.trim(),
              acceptedDailyPrice: _dailyPriceController.text.trim().replaceAll(',', '.'),
              acceptedWeeklyPrice: _weeklyPriceController.text.trim().replaceAll(',', '.'),
              acceptedMonthlyPrice: _monthlyPriceController.text.trim().replaceAll(',', '.'),
              notes: _notesController.text.trim(),
            ),
          );

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Cadastrar busca'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(26),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estou procurando carro',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Cadastre a busca do motorista para aparecer na vitrine publica.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: 280,
                              child: TextFormField(
                                controller: _driverNameController,
                                decoration: const InputDecoration(labelText: 'Nome do trabalhador'),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty ? 'Informe o nome.' : null,
                              ),
                            ),
                            SizedBox(
                              width: 180,
                              child: DropdownButtonFormField<String>(
                                value: _selectedState,
                                decoration: const InputDecoration(labelText: 'Estado'),
                                items: brazilStates
                                    .map((state) => DropdownMenuItem(value: state, child: Text(state)))
                                    .toList(),
                                onChanged: (value) => setState(() => _selectedState = value),
                                validator: (value) => value == null ? 'Selecione.' : null,
                              ),
                            ),
                            SizedBox(
                              width: 280,
                              child: TextFormField(
                                controller: _cityController,
                                decoration: const InputDecoration(labelText: 'Cidade'),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty ? 'Informe a cidade.' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: 340,
                              child: TextFormField(
                                controller: _vehicleTypesController,
                                decoration: const InputDecoration(
                                  labelText: 'Tipos de veiculos aceitos',
                                  hintText: 'Hatch, Sedan, SUV',
                                ),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty ? 'Informe os tipos aceitos.' : null,
                              ),
                            ),
                            SizedBox(
                              width: 180,
                              child: TextFormField(
                                controller: _minimumYearController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(labelText: 'Ano minimo aceito'),
                                validator: (value) {
                                  final parsed = int.tryParse(value ?? '');
                                  if (parsed == null || parsed < 1990) {
                                    return 'Ano invalido.';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: 180,
                              child: TextFormField(
                                controller: _dailyPriceController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(labelText: 'Valor diario'),
                                validator: _validateMoney,
                              ),
                            ),
                            SizedBox(
                              width: 180,
                              child: TextFormField(
                                controller: _weeklyPriceController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(labelText: 'Valor semanal'),
                                validator: _validateMoney,
                              ),
                            ),
                            SizedBox(
                              width: 180,
                              child: TextFormField(
                                controller: _monthlyPriceController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(labelText: 'Valor mensal'),
                                validator: _validateMoney,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _notesController,
                          minLines: 4,
                          maxLines: 6,
                          decoration: const InputDecoration(
                            labelText: 'Observacoes',
                            alignLabelWithHint: true,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().length < 8) {
                              return 'Adicione observacoes com pelo menos 8 caracteres.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _isSubmitting ? null : _submit,
                            child: Text(_isSubmitting ? 'Enviando...' : 'Cadastrar busca'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validateMoney(String? value) {
    final parsed = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
    if (parsed == null || parsed <= 0) {
      return 'Valor invalido.';
    }
    return null;
  }
}

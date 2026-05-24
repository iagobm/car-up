import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/create_car_ad_input.dart';
import '../models/vehicle_option.dart';
import '../providers/marketplace_provider.dart';
import '../providers/vehicle_catalog_provider.dart';
import '../widgets/brazil_states.dart';

class CarAdFormPage extends StatefulWidget {
  const CarAdFormPage({super.key});

  @override
  State<CarAdFormPage> createState() => _CarAdFormPageState();
}

class _CarAdFormPageState extends State<CarAdFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _cityController = TextEditingController();
  final _colorController = TextEditingController();
  final _dailyPriceController = TextEditingController();
  final _weeklyPriceController = TextEditingController();
  final _monthlyPriceController = TextEditingController();
  final _contractController = TextEditingController();

  String? _selectedState;
  VehicleOption? _selectedBrand;
  VehicleOption? _selectedModel;
  VehicleOption? _selectedYear;
  Uint8List? _imageBytes;
  String? _imageName;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final catalogProvider = context.read<VehicleCatalogProvider>();
      catalogProvider.reset();
      catalogProvider.loadBrands();
    });
  }

  @override
  void dispose() {
    _cityController.dispose();
    _colorController.dispose();
    _dailyPriceController.dispose();
    _weeklyPriceController.dispose();
    _monthlyPriceController.dispose();
    _contractController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result == null || result.files.isEmpty) {
      return;
    }

    setState(() {
      _imageBytes = result.files.single.bytes;
      _imageName = result.files.single.name;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedState == null || _selectedBrand == null || _selectedModel == null || _selectedYear == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione estado, marca, modelo e ano.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await context.read<MarketplaceProvider>().createCarAd(
            CreateCarAdInput(
              state: _selectedState!,
              city: _cityController.text.trim(),
              brand: _selectedBrand!,
              model: _selectedModel!,
              year: _selectedYear!,
              color: _colorController.text.trim(),
              dailyPrice: _dailyPriceController.text.trim().replaceAll(',', '.'),
              weeklyPrice: _weeklyPriceController.text.trim().replaceAll(',', '.'),
              monthlyPrice: _monthlyPriceController.text.trim().replaceAll(',', '.'),
              contractDescription: _contractController.text.trim(),
              imageBytes: _imageBytes,
              imageName: _imageName,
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
        title: const Text('Adicionar carro'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(26),
                  child: Consumer<VehicleCatalogProvider>(
                    builder: (context, catalogProvider, _) {
                      return Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Publique um carro',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'O formulario envia os dados direto para a API real, sem mocks.',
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
                                  width: 190,
                                  child: DropdownButtonFormField<String>(
                                    value: _selectedState,
                                    decoration: const InputDecoration(labelText: 'Estado'),
                                    items: brazilStates
                                        .map((state) => DropdownMenuItem(value: state, child: Text(state)))
                                        .toList(),
                                    onChanged: (value) => setState(() => _selectedState = value),
                                    validator: (value) => value == null ? 'Selecione o estado.' : null,
                                  ),
                                ),
                                SizedBox(
                                  width: 320,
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
                                  width: 260,
                                  child: DropdownButtonFormField<VehicleOption>(
                                    value: _selectedBrand,
                                    decoration: const InputDecoration(labelText: 'Marca (FIPE)'),
                                    items: catalogProvider.brands
                                        .map((brand) => DropdownMenuItem(value: brand, child: Text(brand.name)))
                                        .toList(),
                                    onChanged: catalogProvider.isLoadingBrands
                                        ? null
                                        : (value) {
                                            setState(() {
                                              _selectedBrand = value;
                                              _selectedModel = null;
                                              _selectedYear = null;
                                            });
                                            if (value != null) {
                                              catalogProvider.loadModels(value.code);
                                            }
                                          },
                                    validator: (value) => value == null ? 'Selecione a marca.' : null,
                                  ),
                                ),
                                SizedBox(
                                  width: 320,
                                  child: DropdownButtonFormField<VehicleOption>(
                                    value: _selectedModel,
                                    decoration: const InputDecoration(labelText: 'Modelo (FIPE)'),
                                    items: catalogProvider.models
                                        .map((model) => DropdownMenuItem(value: model, child: Text(model.name)))
                                        .toList(),
                                    onChanged: catalogProvider.isLoadingModels
                                        ? null
                                        : (value) {
                                            setState(() {
                                              _selectedModel = value;
                                              _selectedYear = null;
                                            });
                                            if (value != null && _selectedBrand != null) {
                                              catalogProvider.loadYears(_selectedBrand!.code, value.code);
                                            }
                                          },
                                    validator: (value) => value == null ? 'Selecione o modelo.' : null,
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
                                  width: 220,
                                  child: DropdownButtonFormField<VehicleOption>(
                                    value: _selectedYear,
                                    decoration: const InputDecoration(labelText: 'Ano (FIPE)'),
                                    items: catalogProvider.years
                                        .map((year) => DropdownMenuItem(value: year, child: Text(year.name)))
                                        .toList(),
                                    onChanged: catalogProvider.isLoadingYears
                                        ? null
                                        : (value) => setState(() => _selectedYear = value),
                                    validator: (value) => value == null ? 'Selecione o ano.' : null,
                                  ),
                                ),
                                SizedBox(
                                  width: 220,
                                  child: TextFormField(
                                    controller: _colorController,
                                    decoration: const InputDecoration(labelText: 'Cor'),
                                    validator: (value) =>
                                        value == null || value.trim().isEmpty ? 'Informe a cor.' : null,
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
                              controller: _contractController,
                              minLines: 4,
                              maxLines: 6,
                              decoration: const InputDecoration(
                                labelText: 'Resumo das condicoes do contrato',
                                alignLabelWithHint: true,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().length < 10) {
                                  return 'Descreva o contrato com pelo menos 10 caracteres.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 14,
                              runSpacing: 14,
                              children: [
                                FilledButton.tonalIcon(
                                  onPressed: _pickImage,
                                  icon: const Icon(Icons.upload_rounded),
                                  label: const Text('Subir foto'),
                                ),
                                Text(
                                  _imageName ?? 'Sem imagem enviada. O backend tentara buscar uma imagem automaticamente.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: const Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                            if (catalogProvider.errorMessage != null) ...[
                              const SizedBox(height: 16),
                              Text(
                                catalogProvider.errorMessage!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: const Color(0xFFB91C1C),
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: _isSubmitting ? null : _submit,
                                child: Text(_isSubmitting ? 'Publicando...' : 'Publicar anuncio'),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
    if (value == null || value.trim().isEmpty) {
      return 'Informe um valor.';
    }

    final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
    if (parsed == null || parsed <= 0) {
      return 'Valor invalido.';
    }

    return null;
  }
}

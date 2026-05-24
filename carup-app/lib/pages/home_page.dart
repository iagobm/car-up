import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/marketplace_provider.dart';
import '../widgets/car_ad_card.dart';
import '../widgets/driver_request_card.dart';
import 'auth_page.dart';
import 'car_ad_form_page.dart';
import 'driver_request_form_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _stateController = TextEditingController();
  final _cityController = TextEditingController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final marketplace = context.read<MarketplaceProvider>();
      if (!marketplace.hasLoaded && !marketplace.isLoading) {
        marketplace.loadCurrent();
      }
    });
  }

  @override
  void dispose() {
    _stateController.dispose();
    _cityController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAuth() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AuthPage()),
    );
  }

  Future<bool> _ensureAuthenticated() async {
    if (context.read<AuthProvider>().isAuthenticated) {
      return true;
    }

    final authenticated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AuthPage()),
    );

    return authenticated == true;
  }

  Future<void> _openCarForm() async {
    if (!await _ensureAuthenticated()) {
      return;
    }

    if (!mounted) {
      return;
    }

    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const CarAdFormPage()),
    );

    if (created == true && mounted) {
      await context.read<MarketplaceProvider>().loadCurrent();
    }
  }

  Future<void> _openDriverForm() async {
    if (!await _ensureAuthenticated()) {
      return;
    }

    if (!mounted) {
      return;
    }

    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const DriverRequestFormPage()),
    );

    if (created == true && mounted) {
      await context.read<MarketplaceProvider>().loadCurrent();
    }
  }

  Future<void> _applyFilters() async {
    final provider = context.read<MarketplaceProvider>();
    provider.setFilters(
      state: _stateController.text,
      city: _cityController.text,
      search: _searchController.text,
    );
    await provider.loadCurrent();
  }

  Future<void> _clearFilters() async {
    _stateController.clear();
    _cityController.clear();
    _searchController.clear();

    final provider = context.read<MarketplaceProvider>();
    provider.clearFilters();
    await provider.loadCurrent();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer2<AuthProvider, MarketplaceProvider>(
      builder: (context, authProvider, marketplace, _) {
        return Scaffold(
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF7F2E8), Color(0xFFF8FBFF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1280),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(theme, authProvider),
                        const SizedBox(height: 22),
                        _buildHero(theme, marketplace),
                        const SizedBox(height: 20),
                        _buildFilters(theme, marketplace),
                        const SizedBox(height: 24),
                        _buildSectionHeader(theme, marketplace),
                        const SizedBox(height: 16),
                        _buildContent(theme, marketplace),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(ThemeData theme, AuthProvider authProvider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTight = constraints.maxWidth < 760;

        return Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Text(
                    'CarUp',
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                if (!isTight)
                  Text(
                    'aluguel inteligente para quem anuncia e para quem roda',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFF64748B),
                    ),
                  ),
              ],
            ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (authProvider.isAuthenticated && authProvider.currentUser != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Text(
                      'Ola, ${authProvider.currentUser!.name.split(' ').first}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (authProvider.isAuthenticated)
                  OutlinedButton(
                    onPressed: () => authProvider.logout(),
                    child: const Text('Sair'),
                  )
                else
                  FilledButton.tonal(
                    onPressed: _openAuth,
                    child: const Text('Entrar / Criar conta'),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildHero(ThemeData theme, MarketplaceProvider marketplace) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF155E75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(34),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final vertical = constraints.maxWidth < 880;

          final content = [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    marketplace.mode == MarketplaceMode.carAds
                        ? 'Modo padrao: carros disponiveis'
                        : 'Modo ativo: motoristas procurando carro',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Conecte proprietarios e motoristas de app com uma vitrine clara, rapida e bonita.',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Cards enxutos, filtros simples e publicacao em poucos cliques para acelerar o match.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white70,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton(
                      onPressed: _openCarForm,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFF4B83A),
                        foregroundColor: const Color(0xFF0F172A),
                      ),
                      child: const Text('Adicionar carro'),
                    ),
                    OutlinedButton(
                      onPressed: _openDriverForm,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white24),
                      ),
                      child: const Text('Estou procurando carro'),
                    ),
                  ],
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alternar modulo',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ChoiceChip(
                        label: const Text('Carros disponiveis'),
                        selected: marketplace.mode == MarketplaceMode.carAds,
                        selectedColor: const Color(0xFFF4B83A),
                        onSelected: (_) => marketplace.setMode(MarketplaceMode.carAds),
                      ),
                      ChoiceChip(
                        label: const Text('Motoristas procurando carro'),
                        selected: marketplace.mode == MarketplaceMode.driverRequests,
                        selectedColor: const Color(0xFFF4B83A),
                        onSelected: (_) => marketplace.setMode(MarketplaceMode.driverRequests),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ];

          return vertical
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    content[0],
                    const SizedBox(height: 24),
                    content[1],
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: content[0]),
                    const SizedBox(width: 24),
                    Expanded(flex: 4, child: content[1]),
                  ],
                );
        },
      ),
    );
  }

  Widget _buildFilters(ThemeData theme, MarketplaceProvider marketplace) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filtros simples',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Pouca informacao inicial e busca direta por cidade, estado ou termo livre.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                SizedBox(
                  width: 160,
                  child: TextField(
                    controller: _stateController,
                    decoration: const InputDecoration(labelText: 'Estado'),
                  ),
                ),
                SizedBox(
                  width: 230,
                  child: TextField(
                    controller: _cityController,
                    decoration: const InputDecoration(labelText: 'Cidade'),
                  ),
                ),
                SizedBox(
                  width: 320,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText: marketplace.mode == MarketplaceMode.carAds
                          ? 'Marca, modelo ou cidade'
                          : 'Nome, tipo ou cidade',
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: _applyFilters,
                  child: const Text('Aplicar'),
                ),
                OutlinedButton(
                  onPressed: _clearFilters,
                  child: const Text('Limpar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, MarketplaceProvider marketplace) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                marketplace.mode == MarketplaceMode.carAds
                    ? 'Carros disponiveis para aluguel'
                    : 'Motoristas procurando carro',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                marketplace.mode == MarketplaceMode.carAds
                    ? 'A vitrine publica abre aqui por padrao.'
                    : 'Buscas publicas para proprietarios encontrarem o perfil ideal.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContent(ThemeData theme, MarketplaceProvider marketplace) {
    if (marketplace.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (marketplace.errorMessage != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: Color(0xFFB91C1C)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  marketplace.errorMessage!,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: marketplace.loadCurrent,
                child: const Text('Tentar de novo'),
              ),
            ],
          ),
        ),
      );
    }

    if (marketplace.mode == MarketplaceMode.carAds && marketplace.carAds.isEmpty) {
      return _buildEmptyState(theme, 'Nenhum carro encontrado com os filtros informados.');
    }

    if (marketplace.mode == MarketplaceMode.driverRequests && marketplace.driverRequests.isEmpty) {
      return _buildEmptyState(theme, 'Nenhuma busca encontrada com os filtros informados.');
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCars = marketplace.mode == MarketplaceMode.carAds;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 380,
            mainAxisSpacing: 18,
            crossAxisSpacing: 18,
            mainAxisExtent: isCars ? 560 : 430,
          ),
          itemCount: isCars ? marketplace.carAds.length : marketplace.driverRequests.length,
          itemBuilder: (context, index) {
            if (isCars) {
              return CarAdCard(carAd: marketplace.carAds[index]);
            }

            return DriverRequestCard(request: marketplace.driverRequests[index]);
          },
        );
      },
    );
  }

  Widget _buildEmptyState(ThemeData theme, String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
        child: Column(
          children: [
            const Icon(Icons.search_off_rounded, size: 44, color: Color(0xFF64748B)),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

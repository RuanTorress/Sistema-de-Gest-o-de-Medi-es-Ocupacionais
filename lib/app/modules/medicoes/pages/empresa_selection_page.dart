// lib/app/modules/medicoes/pages/empresa_selection_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';
import '../stores/medicoes_store.dart';

// ═══ Design Tokens ═══
class _DT {
  static const Color hdrStart = Color(0xFFE65100);
  static const Color hdrEnd = Color(0xFFFF8F00);
  static const Color bg = Color(0xFFF5F7FA);
  static const Color accent = Color(0xFFE65100);
  static const double cardR = 16;
  static BoxShadow cardShadow = BoxShadow(
    color: Colors.black.withOpacity(.06),
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
}

class EmpresaSelectionPage extends StatefulWidget {
  const EmpresaSelectionPage({Key? key}) : super(key: key);
  @override
  State<EmpresaSelectionPage> createState() => _EmpresaSelectionPageState();
}

class _EmpresaSelectionPageState extends State<EmpresaSelectionPage> {
  final store = Modular.get<MedicoesStore>();
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void initState() {
    super.initState();
    store.loadEmpresas();
    _searchCtrl.addListener(_onSearch);
  }

  void _onSearch() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      final q = _searchCtrl.text.trim();
      if (q != _query) setState(() => _query = q);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Helpers ──
  static String _maskCNPJ(String? cnpj) {
    if (cnpj == null || cnpj.isEmpty) return '—';
    final d = cnpj.replaceAll(RegExp(r'\D'), '');
    if (d.length != 14) return cnpj;
    return '${d.substring(0, 2)}.${d.substring(2, 5)}.${d.substring(5, 8)}/'
        '${d.substring(8, 12)}-${d.substring(12)}';
  }

  List<Map<String, dynamic>> _filtered(List items) {
    final list = items.cast<Map<String, dynamic>>();
    if (_query.isEmpty) return list;
    final q = _query.toLowerCase();
    return list.where((e) {
      final n = ('${e['nome'] ?? ''}').toLowerCase();
      final c = ('${e['cnpj'] ?? ''}').toLowerCase();
      return n.contains(q) || c.contains(q);
    }).toList();
  }

  // ── BUILD ──
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _DT.bg,
        body: SafeArea(
          top: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: _buildSearchBar(),
                ),
              ),
              Observer(builder: (_) {
                if (store.loading && store.empresas.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        CircularProgressIndicator(strokeWidth: 3),
                        SizedBox(height: 16),
                        Text('Carregando empresas…',
                            style: TextStyle(color: Colors.grey)),
                      ]),
                    ),
                  );
                }
                if (store.error != null && store.empresas.isEmpty) {
                  return SliverFillRemaining(child: _buildError());
                }
                final data = _filtered(store.empresas);
                if (data.isEmpty) {
                  return SliverFillRemaining(child: _buildEmpty());
                }
                return SliverMainAxisGroup(slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                      child: Text(
                        '${data.length} ${data.length == 1 ? 'empresa' : 'empresas'}',
                        style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate((ctx, i) {
                      final emp = data[i];
                      final nome = emp['nome'] as String? ?? '—';
                      final cnpj = _maskCNPJ(emp['cnpj'] as String?);
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: _EmpresaCard(
                          nome: nome,
                          cnpj: cnpj,
                          onTap: () async {
                            await store.selectEmpresa(emp['id'] as int);
                            Modular.to.pushNamed('./funcionarios');
                          },
                        ),
                      );
                    }, childCount: data.length),
                  ),
                  const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
                ]);
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ──
  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_DT.hdrStart, _DT.hdrEnd],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(children: [
            Row(children: [
              _hdrBtn(Icons.arrow_back_ios_new_rounded,
                  () => Navigator.of(context).pop()),
              const Spacer(),
              _hdrBtn(Icons.sync_rounded, store.loadEmpresas),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.analytics_rounded,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Medições',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.5)),
                      const SizedBox(height: 3),
                      Text('Selecione a empresa para medir',
                          style: TextStyle(
                              color: Colors.white.withOpacity(.85),
                              fontSize: 13)),
                    ]),
              ),
            ]),
            const SizedBox(height: 16),
            // Stepper indicator
            Row(children: [
              _stepDot('1', 'Empresa', true),
              _stepLine(false),
              _stepDot('2', 'Funcionário', false),
              _stepLine(false),
              _stepDot('3', 'Medição', false),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _stepDot(String num, String label, bool active) {
    return Expanded(
      child: Column(children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.white.withOpacity(.25),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(num,
              style: TextStyle(
                  color: active ? _DT.hdrStart : Colors.white.withOpacity(.7),
                  fontWeight: FontWeight.w700,
                  fontSize: 13)),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                color: active ? Colors.white : Colors.white.withOpacity(.6),
                fontSize: 10,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400)),
      ]),
    );
  }

  Widget _stepLine(bool done) => Expanded(
        child: Container(
          height: 2,
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: done ? Colors.white : Colors.white.withOpacity(.25),
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      );

  Widget _hdrBtn(IconData icon, VoidCallback onTap) => Material(
        color: Colors.white.withOpacity(.15),
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(icon, color: Colors.white, size: 20)),
        ),
      );

  // ── Search ──
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [_DT.cardShadow],
      ),
      child: Row(children: [
        const SizedBox(width: 16),
        Icon(Icons.search_rounded, color: Colors.grey.shade400, size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Buscar por nome ou CNPJ…',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        if (_query.isNotEmpty)
          IconButton(
            icon: Icon(Icons.close_rounded,
                color: Colors.grey.shade500, size: 20),
            splashRadius: 20,
            onPressed: () {
              _searchCtrl.clear();
              setState(() => _query = '');
            },
          ),
        const SizedBox(width: 8),
      ]),
    );
  }

  // ── States ──
  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _DT.accent.withOpacity(.08),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.business_rounded,
                size: 36, color: _DT.accent.withOpacity(.5)),
          ),
          const SizedBox(height: 20),
          Text(
            _query.isEmpty
                ? 'Nenhuma empresa encontrada'
                : 'Nenhum resultado para "$_query"',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _query.isEmpty
                ? 'Cadastre empresas antes de\niniciar as medições.'
                : 'Tente um termo diferente.',
            style: TextStyle(
                fontSize: 14, color: Colors.grey.shade600, height: 1.5),
            textAlign: TextAlign.center,
          ),
          if (_query.isNotEmpty) ...[
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                _searchCtrl.clear();
                setState(() => _query = '');
              },
              icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
              label: const Text('Limpar busca'),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
                color: Colors.red.shade50, shape: BoxShape.circle),
            child: Icon(Icons.cloud_off_rounded,
                size: 36, color: Colors.red.shade700),
          ),
          const SizedBox(height: 20),
          const Text('Erro ao carregar',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(store.error ?? '',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              textAlign: TextAlign.center),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: store.loadEmpresas,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Tentar novamente'),
          ),
        ]),
      ),
    );
  }
}

// ═══ Company Card ═══
class _EmpresaCard extends StatelessWidget {
  final String nome;
  final String cnpj;
  final VoidCallback onTap;
  const _EmpresaCard(
      {required this.nome, required this.cnpj, required this.onTap});

  @override
  Widget build(BuildContext ctx) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_DT.cardR),
        boxShadow: [_DT.cardShadow],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(_DT.cardR),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _DT.accent.withOpacity(.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child:
                    Icon(Icons.business_rounded, color: _DT.accent, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(nome,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.3),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Row(children: [
                        Icon(Icons.badge_rounded,
                            size: 14, color: Colors.grey.shade500),
                        const SizedBox(width: 5),
                        Text(cnpj,
                            style: TextStyle(
                                fontSize: 13, color: Colors.grey.shade600)),
                      ]),
                    ]),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _DT.accent.withOpacity(.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('Selecionar',
                      style: TextStyle(
                          color: _DT.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward_ios_rounded,
                      size: 12, color: _DT.accent),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// lib/app/modules/medicoes/pages/funcionario_selection_page.dart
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

// Status visual helpers
class _Status {
  final String label;
  final Color color;
  final IconData icon;
  const _Status(this.label, this.color, this.icon);

  static _Status from(String s) {
    switch (s) {
      case 'ABERTO':
        return const _Status(
            'Em aberto', Color(0xFFF57F17), Icons.timelapse_rounded);
      case 'CONCLUIDO':
        return const _Status(
            'Concluído', Color(0xFF2E7D32), Icons.check_circle_rounded);
      default:
        return const _Status('Nenhuma medição', Color(0xFF9E9E9E),
            Icons.radio_button_unchecked_rounded);
    }
  }
}

class FuncionarioSelectionPage extends StatefulWidget {
  const FuncionarioSelectionPage({Key? key}) : super(key: key);
  @override
  State<FuncionarioSelectionPage> createState() =>
      _FuncionarioSelectionPageState();
}

class _FuncionarioSelectionPageState extends State<FuncionarioSelectionPage> {
  final store = Modular.get<MedicoesStore>();
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void initState() {
    super.initState();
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

  List<Map<String, dynamic>> _filtered(List items) {
    final list = items.cast<Map<String, dynamic>>();
    if (_query.isEmpty) return list;
    final q = _query.toLowerCase();
    return list.where((f) {
      final nome = (f['nome'] as String? ?? '').toLowerCase();
      final matricula = (f['matricula'] as String? ?? '').toLowerCase();
      return nome.contains(q) || matricula.contains(q);
    }).toList();
  }

  // ═══ BUILD ═══
  @override
  Widget build(BuildContext context) {
    final empresaId = store.selectedEmpresaId;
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
              SliverToBoxAdapter(child: _buildHeader(empresaId)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: _buildSearchBar(),
                ),
              ),
              Observer(builder: (_) {
                if (store.loading && store.funcionarios.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        CircularProgressIndicator(strokeWidth: 3),
                        SizedBox(height: 16),
                        Text('Carregando funcionários…',
                            style: TextStyle(color: Colors.grey)),
                      ]),
                    ),
                  );
                }
                if (store.error != null && store.funcionarios.isEmpty) {
                  return SliverFillRemaining(child: _buildError(empresaId));
                }
                final data = _filtered(store.funcionarios);
                if (data.isEmpty)
                  return SliverFillRemaining(child: _buildEmpty());

                return SliverMainAxisGroup(slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                      child: Text(
                        '${data.length} ${data.length == 1 ? 'funcionário' : 'funcionários'}',
                        style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate((ctx, i) {
                      final f = data[i];
                      final nome = f['nome'] as String? ?? '—';
                      final matricula = f['matricula'] as String? ?? '';
                      final status =
                          (f['medicao_status'] as String? ?? 'NENHUMA')
                              .toUpperCase();
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: _FuncCard(
                          nome: nome,
                          matricula: matricula,
                          status: status,
                          onTap: () {
                            Modular.to.pushNamed(
                              '/medicoes/form',
                              arguments: {
                                'empresaId': store.selectedEmpresaId,
                                'funcionarioId': f['id'],
                              },
                            );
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

  // ═══ Header ═══
  Widget _buildHeader(int? empresaId) {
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
              if (empresaId != null)
                _hdrBtn(
                    Icons.sync_rounded, () => store.selectEmpresa(empresaId)),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.people_rounded,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Funcionários',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.5)),
                      const SizedBox(height: 3),
                      Text('Selecione o funcionário para medir',
                          style: TextStyle(
                              color: Colors.white.withOpacity(.85),
                              fontSize: 13)),
                    ]),
              ),
            ]),
            const SizedBox(height: 16),
            // Stepper indicator
            Row(children: [
              _stepDot('1', 'Empresa', false, true),
              _stepLine(true),
              _stepDot('2', 'Funcionário', true, false),
              _stepLine(false),
              _stepDot('3', 'Medição', false, false),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _stepDot(String num, String label, bool active, bool done) {
    final bg = done
        ? Colors.white
        : active
            ? Colors.white
            : Colors.white.withOpacity(.25);
    final fg = done || active ? _DT.hdrStart : Colors.white.withOpacity(.7);
    return Expanded(
      child: Column(children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: done
              ? Icon(Icons.check_rounded, color: fg, size: 16)
              : Text(num,
                  style: TextStyle(
                      color: fg, fontWeight: FontWeight.w700, fontSize: 13)),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                color: active || done
                    ? Colors.white
                    : Colors.white.withOpacity(.6),
                fontSize: 10,
                fontWeight:
                    active || done ? FontWeight.w600 : FontWeight.w400)),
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

  // ═══ Search ═══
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
              hintText: 'Buscar por nome ou matrícula…',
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

  // ═══ States ═══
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
            child: Icon(Icons.person_search_rounded,
                size: 36, color: _DT.accent.withOpacity(.5)),
          ),
          const SizedBox(height: 20),
          Text(
            _query.isEmpty
                ? 'Nenhum funcionário encontrado'
                : 'Nenhum resultado para "$_query"',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _query.isEmpty
                ? 'Cadastre funcionários nesta\nempresa antes de medir.'
                : 'Tente um termo diferente.',
            style: TextStyle(
                fontSize: 14, color: Colors.grey.shade600, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ]),
      ),
    );
  }

  Widget _buildError(int? empresaId) {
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
          if (empresaId != null)
            FilledButton.icon(
              onPressed: () => store.selectEmpresa(empresaId),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Tentar novamente'),
            ),
        ]),
      ),
    );
  }
}

// ═══ Funcionário Card ═══
class _FuncCard extends StatelessWidget {
  final String nome;
  final String matricula;
  final String status;
  final VoidCallback onTap;

  const _FuncCard({
    required this.nome,
    required this.matricula,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext ctx) {
    final st = _Status.from(status);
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
              // Avatar with status color
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: st.color.withOpacity(.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.person_rounded, color: st.color, size: 24),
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
                      const SizedBox(height: 6),
                      Wrap(spacing: 8, runSpacing: 4, children: [
                        if (matricula.isNotEmpty)
                          _pill(Icons.badge_rounded, 'Mat. $matricula',
                              Colors.grey.shade600),
                        _statusChip(st),
                      ]),
                    ]),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 16, color: Colors.grey.shade400),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _pill(IconData icon, String text, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: c.withOpacity(.08),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 12, color: c),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 11, color: c)),
        ]),
      );

  Widget _statusChip(_Status st) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: st.color.withOpacity(.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: st.color.withOpacity(.3)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(st.icon, size: 12, color: st.color),
          const SizedBox(width: 4),
          Text(st.label,
              style: TextStyle(
                  fontSize: 11, color: st.color, fontWeight: FontWeight.w600)),
        ]),
      );
}

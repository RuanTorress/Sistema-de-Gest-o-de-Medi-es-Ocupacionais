// lib/app/modules/empresas/pages/empresas_page.dart
import 'dart:async';
import 'package:englabor_app/app/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:flutter_modular/flutter_modular.dart';
import '../../../theme/app_theme.dart';
import '../stores/empresas_store.dart';

// ═══ Design tokens ═══
class _DT {
  static const Color hdrStart = Color(0xFF1565C0);
  static const Color hdrEnd = Color(0xFF1E88E5);
  static const Color bg = Color(0xFFF5F7FA);
  static const Color expBg = Color(0xFFFFEBEE);
  static const Color expFg = Color(0xFFC62828);
  static const double cardR = 16;
  static BoxShadow cardShadow = BoxShadow(
    color: Colors.black.withOpacity(.06),
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
  static BoxShadow subtleShadow = BoxShadow(
    color: Colors.black.withOpacity(.03),
    blurRadius: 8,
    offset: const Offset(0, 2),
  );
}

class EmpresasPage extends StatefulWidget {
  const EmpresasPage({Key? key}) : super(key: key);
  @override
  State<EmpresasPage> createState() => _EmpresasPageState();
}

class _EmpresasPageState extends State<EmpresasPage>
    with SingleTickerProviderStateMixin {
  final store = Modular.get<EmpresasStore>();
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _query = '';

  late AnimationController _fabAnim;
  late Animation<double> _fabScale;

  @override
  void initState() {
    super.initState();
    store.loadAll();
    _searchCtrl.addListener(_onSearch);
    _fabAnim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _fabScale = CurvedAnimation(parent: _fabAnim, curve: Curves.elasticOut);
    Future.delayed(const Duration(milliseconds: 500),
        () => mounted ? _fabAnim.forward() : null);
  }

  void _onSearch() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() => _query = _searchCtrl.text.trim());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _fabAnim.dispose();
    super.dispose();
  }

  // ═══ Helpers ═══
  List<dynamic> _filtered() {
    if (_query.isEmpty) return store.companies;
    final q = _query.toLowerCase();
    return store.companies.where((c) {
      final n = (c.nome).toLowerCase();
      final cj = (c.cnpj).toLowerCase();
      return n.contains(q) || cj.contains(q);
    }).toList();
  }

  static String _maskCNPJ(String? cnpj) {
    if (cnpj == null) return '—';
    final d = cnpj.replaceAll(RegExp(r'\D'), '');
    if (d.length != 14) return cnpj;
    return '${d.substring(0, 2)}.${d.substring(2, 5)}.${d.substring(5, 8)}/'
        '${d.substring(8, 12)}-${d.substring(12)}';
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  // ═══ Create form ═══
  void _openCreateForm() {
    final formKey = GlobalKey<FormState>();
    final nomeCtrl = TextEditingController();
    final cnpjCtrl = TextEditingController();
    final cnpjMask = MaskTextInputFormatter(
      mask: '##.###.###/####-##',
      filter: {"#": RegExp(r'\d')},
    );

    Future<void> onSave() async {
      if (!formKey.currentState!.validate()) return;
      await store.addCompany();
      if (!mounted) return;
      if (store.errorMessage == null) {
        Navigator.of(context).pop();
        _snack('Empresa criada com sucesso!');
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _grabHandle(),
          const SizedBox(height: 16),
          // Header
          Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient:
                    const LinearGradient(colors: [_DT.hdrStart, _DT.hdrEnd]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.add_business_rounded,
                  color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Nova Empresa',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('Preencha os dados da empresa',
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey.shade600)),
                  ]),
            ),
          ]),
          const SizedBox(height: 20),
          Form(
            key: formKey,
            child: Column(children: [
              _styledField(
                controller: nomeCtrl,
                label: 'Nome da empresa',
                icon: Icons.business_rounded,
                onChanged: (v) => store.newNome = v,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nome obrigatório' : null,
              ),
              const SizedBox(height: 14),
              _styledField(
                controller: cnpjCtrl,
                label: 'CNPJ',
                icon: Icons.badge_rounded,
                keyboard: TextInputType.number,
                formatters: [cnpjMask],
                onChanged: (v) => store.newCnpj = v,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'CNPJ obrigatório';
                  if (!isValidCNPJ(v)) return 'CNPJ inválido';
                  return null;
                },
              ),
            ]),
          ),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Cancelar'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed: onSave,
                icon: const Icon(Icons.check_rounded, size: 20),
                label: const Text('Salvar'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  // ═══ Delete ═══
  Future<void> _confirmDelete(int id, String nome) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: Container(
          padding: const EdgeInsets.all(12),
          decoration:
              const BoxDecoration(color: _DT.expBg, shape: BoxShape.circle),
          child: const Icon(Icons.delete_forever_rounded,
              color: _DT.expFg, size: 28),
        ),
        title: const Text('Confirmar exclusão'),
        content: Text(
          'Excluir "$nome"?\nIsso também removerá todos os funcionários vinculados.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: _DT.expFg),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await store.deleteCompany(id);
      if (!mounted) return;
      _snack('Empresa "$nome" excluída.');
    }
  }

  // ═══ BUILD ═══
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _DT.bg,
        floatingActionButton: ScaleTransition(
          scale: _fabScale,
          child: FloatingActionButton.extended(
            heroTag: 'fab_empresas',
            onPressed: _openCreateForm,
            icon: const Icon(Icons.add_rounded, size: 22),
            label: const Text('Nova'),
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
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
                if (store.loading && store.companies.isEmpty) {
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
                if (store.errorMessage != null && store.companies.isEmpty) {
                  return SliverFillRemaining(child: _buildError());
                }
                final data = _filtered();
                if (data.isEmpty) {
                  return SliverFillRemaining(child: _buildEmpty());
                }
                // Counter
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
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) {
                        final item = data[i];
                        return Padding(
                          padding:
                              EdgeInsets.fromLTRB(16, i == 0 ? 0 : 0, 16, 12),
                          child: _CompanyCard(
                            nome: item.nome,
                            cnpj: _maskCNPJ(item.cnpj),
                            onTap: () => Modular.to
                                .pushNamed('/funcionarios/${item.id}'),
                            onDelete: () => _confirmDelete(item.id, item.nome),
                          ),
                        );
                      },
                      childCount: data.length,
                    ),
                  ),
                  const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
                ]);
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ═══ Header ═══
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
              _hdrBtn(Icons.arrow_back_ios_new_rounded, () {
                Navigator.canPop(context)
                    ? Navigator.pop(context)
                    : Modular.to.pushReplacementNamed('/home/');
              }),
              const Spacer(),
              _hdrBtn(Icons.sync_rounded, store.loadAll, tip: 'Atualizar'),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.business_rounded,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Empresas',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.5)),
                      const SizedBox(height: 3),
                      Text('Cadastro e gestão de empresas',
                          style: TextStyle(
                              color: Colors.white.withOpacity(.85),
                              fontSize: 13)),
                    ]),
              ),
            ]),
            const SizedBox(height: 16),
            Observer(builder: (_) {
              return Row(children: [
                _counter(Icons.business_rounded, '${store.companies.length}',
                    'Cadastradas'),
                const SizedBox(width: 8),
                _counter(Icons.people_rounded, '—', 'Funcionários'),
              ]);
            }),
          ]),
        ),
      ),
    );
  }

  Widget _hdrBtn(IconData icon, VoidCallback onTap, {String? tip}) {
    final w = Material(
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
    return tip != null ? Tooltip(message: tip, child: w) : w;
  }

  Widget _counter(IconData icon, String val, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.18),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(height: 4),
          Text(val,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700)),
          Text(label,
              style:
                  TextStyle(color: Colors.white.withOpacity(.8), fontSize: 10)),
        ]),
      ),
    );
  }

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
              color: _DT.hdrStart.withOpacity(.08),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.business_rounded,
                size: 36, color: _DT.hdrStart.withOpacity(.5)),
          ),
          const SizedBox(height: 20),
          Text(
            _query.isEmpty
                ? 'Nenhuma empresa cadastrada'
                : 'Nenhum resultado encontrado',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _query.isEmpty
                ? 'Cadastre sua primeira empresa\ntocando no botão abaixo.'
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
            decoration:
                const BoxDecoration(color: _DT.expBg, shape: BoxShape.circle),
            child:
                const Icon(Icons.cloud_off_rounded, size: 36, color: _DT.expFg),
          ),
          const SizedBox(height: 20),
          const Text('Erro ao carregar',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(store.errorMessage ?? '',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              textAlign: TextAlign.center),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: store.loadAll,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Tentar novamente'),
          ),
        ]),
      ),
    );
  }

  // ═══ Tiny widgets ═══
  Widget _grabHandle() => Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );

  Widget _styledField({
    TextEditingController? controller,
    required String label,
    required IconData icon,
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    ValueChanged<String>? onChanged,
    FormFieldValidator<String>? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        filled: true,
        fillColor: const Color(0xFFF8F9FC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _DT.hdrStart, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      keyboardType: keyboard,
      inputFormatters: formatters,
      onChanged: onChanged,
      validator: validator,
    );
  }
}

// ═══ Company Card ═══
class _CompanyCard extends StatelessWidget {
  final String nome;
  final String cnpj;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _CompanyCard({
    required this.nome,
    required this.cnpj,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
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
          borderRadius: BorderRadius.circular(_DT.cardR),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _DT.hdrStart.withOpacity(.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child:
                    Icon(Icons.business_rounded, color: _DT.hdrStart, size: 24),
              ),
              const SizedBox(width: 14),
              // Info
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
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Actions
              _act(Icons.people_rounded, onTap, _DT.hdrStart),
              const SizedBox(width: 4),
              _act(Icons.delete_outline_rounded, onDelete, _DT.expFg),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _act(IconData icon, VoidCallback onTap, Color c) => Material(
        color: c.withOpacity(.08),
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
              width: 36, height: 36, child: Icon(icon, size: 18, color: c)),
        ),
      );
}

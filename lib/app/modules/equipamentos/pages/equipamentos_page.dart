// lib/app/modules/equipamentos/pages/equipamentos_page.dart
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../../../theme/app_theme.dart';
import '../stores/equipamentos_store.dart';

// ===== Design tokens =========================================================

class _DT {
  static const Color headerStart = Color(0xFF00A859);
  static const Color headerEnd = Color(0xFF00C96D);

  static const Color okBg = Color(0xFFE8F5E9);
  static const Color okFg = Color(0xFF2E7D32);
  static const Color warnBg = Color(0xFFFFF8E1);
  static const Color warnFg = Color(0xFFF57F17);
  static const Color expBg = Color(0xFFFFEBEE);
  static const Color expFg = Color(0xFFC62828);
  static const Color unkBg = Color(0xFFF5F5F5);
  static const Color unkFg = Color(0xFF9E9E9E);

  static const double cardR = 16;
  static const double chipR = 20;

  static BoxShadow cardShadow = BoxShadow(
    color: Colors.black.withOpacity(.06),
    blurRadius: 12,
    offset: const Offset(0, 4),
  );

  static BoxShadow subtleShadow = BoxShadow(
    color: Colors.black.withOpacity(.04),
    blurRadius: 8,
    offset: const Offset(0, 2),
  );
}

// ===== Page ==================================================================

class EquipamentosPage extends StatefulWidget {
  const EquipamentosPage({Key? key}) : super(key: key);

  @override
  State<EquipamentosPage> createState() => _EquipamentosPageState();
}

class _EquipamentosPageState extends State<EquipamentosPage>
    with SingleTickerProviderStateMixin {
  final store = Modular.get<EquipamentosStore>();

  final _formKey = GlobalKey<FormState>();
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';
  Timer? _debounce;
  Duration get _debounceDuration => const Duration(milliseconds: 300);

  _StatusFilter _status = _StatusFilter.all;
  _SortBy _sortBy = _SortBy.dueDateAsc;

  late AnimationController _fabAnim;
  late Animation<double> _fabScale;

  @override
  void initState() {
    super.initState();
    store.loadAll();

    _fabAnim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _fabScale = CurvedAnimation(parent: _fabAnim, curve: Curves.elasticOut);
    Future.delayed(const Duration(milliseconds: 500),
        () => mounted ? _fabAnim.forward() : null);

    _searchCtrl.addListener(() {
      _debounce?.cancel();
      _debounce = Timer(_debounceDuration, () {
        final q = _searchCtrl.text.trim();
        if (_query != q) setState(() => _query = q);
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    _fabAnim.dispose();
    super.dispose();
  }

  // ========= Import =========
  Future<void> _onImportPressed() async {
    final res = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: ['xlsx']);
    if (res == null) return;

    Uint8List? bytes = res.files.single.bytes;
    final name = res.files.single.name;
    if (bytes == null && res.files.single.path != null) {
      bytes = await File(res.files.single.path!).readAsBytes();
    }
    if (bytes == null) {
      if (!mounted) return;
      _snack('Não foi possível ler o arquivo.');
      return;
    }

    await store.importFile(bytes, name);
    if (!mounted) return;
    _snack(
      'Importados: ${store.importedCount} · '
      'Atualizados: ${store.updatedCount} · '
      'Erros: ${store.importErrors.length}',
      action: store.importErrors.isNotEmpty
          ? SnackBarAction(label: 'Ver erros', onPressed: _showImportErrors)
          : null,
    );
  }

  void _snack(String msg, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      action: action,
    ));
  }

  void _showImportErrors() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        final errs = store.importErrors;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(children: [
                _iconBox(Icons.warning_amber_rounded, _DT.expBg, _DT.expFg),
                const SizedBox(width: 12),
                Text('Erros de importação (${errs.length})',
                    style: Theme.of(context).textTheme.titleMedium),
              ]),
              const SizedBox(height: 16),
              SizedBox(
                height: 360,
                child: ListView.separated(
                  itemCount: errs.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: Colors.grey.shade100),
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _numCircle(i + 1, _DT.expBg, _DT.expFg),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text(errs[i].toString(),
                                style: Theme.of(context).textTheme.bodySmall)),
                      ],
                    ),
                  ),
                ),
              ),
            ]),
          ),
        );
      },
    );
  }

  // ========= Form =========
  Future<void> _showForm([Map<String, dynamic>? eq]) async {
    store.setEditing(eq);
    final isSmall = MediaQuery.of(context).size.width < 600;
    final form = _FormFields(formKey: _formKey, store: store);

    Future<void> onSave() async {
      if (!_formKey.currentState!.validate()) return;
      await store.save();
      if (!mounted) return;
      if (store.formError == null) {
        Navigator.of(context).pop();
        _snack(eq == null
            ? 'Equipamento criado com sucesso!'
            : 'Equipamento atualizado!');
      }
    }

    if (isSmall) {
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
            _formHeader(eq),
            const SizedBox(height: 20),
            form,
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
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
    } else {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: _formHeader(eq),
          content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560), child: form),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar')),
            FilledButton.icon(
              onPressed: onSave,
              icon: const Icon(Icons.check_rounded, size: 18),
              label: const Text('Salvar'),
            ),
          ],
        ),
      );
    }
  }

  Widget _formHeader(Map<String, dynamic>? eq) {
    final isNew = eq == null;
    return Row(children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient:
              const LinearGradient(colors: [_DT.headerStart, _DT.headerEnd]),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          isNew ? Icons.add_circle_outline_rounded : Icons.edit_rounded,
          color: Colors.white,
          size: 22,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(isNew ? 'Novo Equipamento' : 'Editar Equipamento',
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(
            isNew
                ? 'Preencha os dados do equipamento'
                : 'Altere as informações necessárias',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ]),
      ),
    ]);
  }

  // ========= Helpers =========
  DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    if (v is String && v.isNotEmpty) return DateTime.tryParse(v);
    return null;
  }

  _Validity _validityFrom(Map<String, dynamic> eq) {
    final venc = _parseDate(eq['data_vencimento']);
    if (venc == null) {
      return const _Validity(
          'Sem data', _DT.unkBg, _DT.unkFg, Icons.help_outline_rounded);
    }
    final diff = venc.difference(DateTime.now()).inDays;
    if (diff < 0)
      return const _Validity(
          'Vencido', _DT.expBg, _DT.expFg, Icons.cancel_rounded);
    if (diff <= 60)
      return _Validity(
          '${diff}d restantes', _DT.warnBg, _DT.warnFg, Icons.timer_outlined);
    return const _Validity(
        'Em dia', _DT.okBg, _DT.okFg, Icons.verified_rounded);
  }

  _StatusFilter _statusOf(Map<String, dynamic> eq) {
    final venc = _parseDate(eq['data_vencimento']);
    if (venc == null) return _StatusFilter.unknown;
    final diff = venc.difference(DateTime.now()).inDays;
    if (diff < 0) return _StatusFilter.expired;
    if (diff <= 60) return _StatusFilter.dueSoon;
    return _StatusFilter.ok;
  }

  List<Map<String, dynamic>> _filteredSorted() {
    final items = store.items.cast<Map<String, dynamic>>();
    Iterable<Map<String, dynamic>> res = items;
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      res = res.where((e) {
        final t = '${e['tipo'] ?? ''}'.toLowerCase();
        final m = '${e['marca'] ?? ''}'.toLowerCase();
        final mo = '${e['modelo'] ?? ''}'.toLowerCase();
        final s = '${e['numero_serie'] ?? ''}'.toLowerCase();
        return t.contains(q) ||
            m.contains(q) ||
            mo.contains(q) ||
            s.contains(q);
      });
    }
    res = res
        .where((e) => _status == _StatusFilter.all || _statusOf(e) == _status);
    final list = res.toList();
    if (_sortBy == _SortBy.typeAZ) {
      list.sort((a, b) => '${a['tipo'] ?? ''}'
          .toLowerCase()
          .compareTo('${b['tipo'] ?? ''}'.toLowerCase()));
    } else {
      list.sort((a, b) {
        final da = _parseDate(a['data_vencimento']);
        final db = _parseDate(b['data_vencimento']);
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      });
    }
    return list;
  }

  Future<void> _confirmDelete(int id, String titulo) async {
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
            'Deseja excluir "$titulo"?\nEssa ação não pode ser desfeita.',
            textAlign: TextAlign.center),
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
      await store.deleteItem(id);
      if (!mounted) return;
      _snack('Equipamento "$titulo" excluído.');
    }
  }

  Map<String, int> _statusCounts() {
    int ok = 0, soon = 0, exp = 0, unk = 0;
    for (final e in store.items) {
      final s = _statusOf(e.cast<String, dynamic>());
      if (s == _StatusFilter.ok) ok++;
      if (s == _StatusFilter.dueSoon) soon++;
      if (s == _StatusFilter.expired) exp++;
      if (s == _StatusFilter.unknown) unk++;
    }
    return {'ok': ok, 'soon': soon, 'expired': exp, 'unknown': unk};
  }

  // ========= BUILD =========
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        floatingActionButton: ScaleTransition(
          scale: _fabScale,
          child: FloatingActionButton.extended(
            heroTag: 'fab_equip',
            onPressed: () => _showForm(),
            icon: const Icon(Icons.add_rounded, size: 22),
            label: const Text('Novo'),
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
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: _buildFilters(),
                ),
              ),
              Observer(builder: (_) {
                if (store.loading && store.items.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        CircularProgressIndicator(strokeWidth: 3),
                        SizedBox(height: 16),
                        Text('Carregando equipamentos…',
                            style: TextStyle(color: Colors.grey)),
                      ]),
                    ),
                  );
                }
                if (store.error != null && store.items.isEmpty) {
                  return SliverFillRemaining(child: _buildErrorState());
                }
                final data = _filteredSorted();
                if (data.isEmpty) {
                  return SliverFillRemaining(child: _buildEmptyState());
                }
                return _buildCardList(data);
              }),
              // bottom padding for FAB
              const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
            ],
          ),
        ),
      ),
    );
  }

  // ===== Header =====
  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_DT.headerStart, _DT.headerEnd],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Column(children: [
            // Nav row
            Row(children: [
              _hdrBtn(Icons.arrow_back_ios_new_rounded, () {
                Navigator.canPop(context)
                    ? Navigator.pop(context)
                    : Modular.to.pushReplacementNamed('/home/');
              }),
              const Spacer(),
              _hdrBtn(Icons.file_upload_outlined, _onImportPressed,
                  tip: 'Importar Excel'),
              const SizedBox(width: 8),
              _hdrBtn(Icons.sync_rounded, store.loadAll, tip: 'Atualizar'),
            ]),
            const SizedBox(height: 16),
            // Title
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.precision_manufacturing_rounded,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Equipamentos',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.5)),
                      const SizedBox(height: 3),
                      Text('Calibrações, certificados e vencimentos',
                          style: TextStyle(
                              color: Colors.white.withOpacity(.85),
                              fontSize: 13)),
                    ]),
              ),
            ]),
            const SizedBox(height: 16),
            // Counters
            Observer(builder: (_) {
              final c = _statusCounts();
              return Row(children: [
                _counter(Icons.inventory_2_rounded, '${store.items.length}',
                    'Total'),
                const SizedBox(width: 8),
                _counter(Icons.verified_rounded, '${c['ok']}', 'Em dia'),
                const SizedBox(width: 8),
                _counter(Icons.timer_outlined, '${c['soon']}', 'Perto'),
                const SizedBox(width: 8),
                _counter(Icons.cancel_rounded, '${c['expired']}', 'Vencidos'),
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

  // ===== Search =====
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
            focusNode: _searchFocus,
            decoration: InputDecoration(
              hintText: 'Buscar tipo, marca, modelo ou série…',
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
        Container(
          margin: const EdgeInsets.only(right: 6),
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: PopupMenuButton<_SortBy>(
            tooltip: 'Ordenar',
            onSelected: (s) => setState(() => _sortBy = s),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            offset: const Offset(0, 44),
            itemBuilder: (_) => [
              _sortItem(
                  _SortBy.dueDateAsc, Icons.schedule_rounded, 'Vencimento'),
              _sortItem(
                  _SortBy.typeAZ, Icons.sort_by_alpha_rounded, 'Tipo A → Z'),
            ],
            child: Padding(
              padding: const EdgeInsets.all(8),
              child:
                  Icon(Icons.tune_rounded, color: AppTheme.primary, size: 20),
            ),
          ),
        ),
      ]),
    );
  }

  PopupMenuEntry<_SortBy> _sortItem(_SortBy v, IconData icon, String label) {
    final sel = _sortBy == v;
    return PopupMenuItem(
      value: v,
      child: Row(children: [
        Icon(icon,
            size: 18, color: sel ? AppTheme.primary : Colors.grey.shade600),
        const SizedBox(width: 10),
        Text(label,
            style: TextStyle(
              fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
              color: sel ? AppTheme.primary : null,
            )),
        if (sel) ...[
          const Spacer(),
          Icon(Icons.check_rounded, size: 16, color: AppTheme.primary)
        ],
      ]),
    );
  }

  // ===== Filters =====
  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Observer(builder: (_) {
        final c = _statusCounts();
        return Row(children: [
          _fChip('Todos', _StatusFilter.all, store.items.length,
              Icons.grid_view_rounded, null),
          const SizedBox(width: 8),
          _fChip('Em dia', _StatusFilter.ok, c['ok']!, Icons.verified_rounded,
              _DT.okFg),
          const SizedBox(width: 8),
          _fChip('Vencendo', _StatusFilter.dueSoon, c['soon']!,
              Icons.timer_outlined, _DT.warnFg),
          const SizedBox(width: 8),
          _fChip('Vencidos', _StatusFilter.expired, c['expired']!,
              Icons.cancel_rounded, _DT.expFg),
          const SizedBox(width: 8),
          _fChip('Sem data', _StatusFilter.unknown, c['unknown']!,
              Icons.help_outline_rounded, _DT.unkFg),
        ]);
      }),
    );
  }

  Widget _fChip(String label, _StatusFilter value, int count, IconData icon,
      Color? color) {
    final sel = _status == value;
    final ac = color ?? AppTheme.primary;
    return GestureDetector(
      onTap: () => setState(() => _status = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: sel ? ac.withOpacity(.12) : Colors.white,
          borderRadius: BorderRadius.circular(_DT.chipR),
          border: Border.all(
            color: sel ? ac.withOpacity(.5) : Colors.grey.shade200,
            width: sel ? 1.5 : 1,
          ),
          boxShadow: sel ? [_DT.subtleShadow] : null,
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 15, color: sel ? ac : Colors.grey.shade500),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: sel ? FontWeight.w600 : FontWeight.w500,
                color: sel ? ac : Colors.grey.shade700,
              )),
          if (count > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: sel ? ac.withOpacity(.18) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: sel ? ac : Colors.grey.shade500,
                  )),
            ),
          ],
        ]),
      ),
    );
  }

  // ===== Card list =====
  SliverList _buildCardList(List<Map<String, dynamic>> data) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (ctx, i) {
          final eq = data[i];
          return Padding(
            padding: EdgeInsets.fromLTRB(16, i == 0 ? 4 : 0, 16, 12),
            child: _EquipCard(
              eq: eq,
              validity: _validityFrom(eq),
              vencimento: _parseDate(eq['data_vencimento']),
              onEdit: () => _showForm(eq),
              onDelete: () =>
                  _confirmDelete(eq['id'] as int, '${eq['tipo'] ?? ''}'),
            ),
          );
        },
        childCount: data.length,
      ),
    );
  }

  // ===== Empty / Error =====
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(.08),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.precision_manufacturing_rounded,
                size: 36, color: AppTheme.primary.withOpacity(.5)),
          ),
          const SizedBox(height: 20),
          Text(
            _query.isEmpty
                ? 'Nenhum equipamento cadastrado'
                : 'Nenhum resultado encontrado',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _query.isEmpty
                ? 'Adicione seu primeiro equipamento\ntocando no botão abaixo.'
                : 'Tente um termo diferente ou\nlimpe os filtros.',
            style: TextStyle(
                fontSize: 14, color: Colors.grey.shade600, height: 1.5),
            textAlign: TextAlign.center,
          ),
          if (_query.isNotEmpty) ...[
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                _searchCtrl.clear();
                setState(() {
                  _query = '';
                  _status = _StatusFilter.all;
                });
              },
              icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
              label: const Text('Limpar filtros'),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _buildErrorState() {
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
          Text(store.error ?? '',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              textAlign: TextAlign.center),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: store.loadAll,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Tentar novamente'),
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ]),
      ),
    );
  }

  // ===== Tiny widgets =====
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

  Widget _iconBox(IconData icon, Color bg, Color fg) => Container(
        padding: const EdgeInsets.all(8),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: fg, size: 20),
      );

  Widget _numCircle(int n, Color bg, Color fg) => Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: Text('$n',
            style: TextStyle(
                color: fg, fontSize: 11, fontWeight: FontWeight.w600)),
      );
}

// ===== Equipment Card ========================================================

class _EquipCard extends StatelessWidget {
  final Map<String, dynamic> eq;
  final _Validity validity;
  final DateTime? vencimento;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EquipCard({
    required this.eq,
    required this.validity,
    required this.vencimento,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tipo = '${eq['tipo'] ?? '—'}';
    final marca = '${eq['marca'] ?? '—'}';
    final modelo = '${eq['modelo'] ?? '—'}';
    final numSerie = '${eq['numero_serie'] ?? '—'}';

    return Dismissible(
      key: ValueKey('equip_${eq['id']}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: _DT.expBg,
          borderRadius: BorderRadius.circular(_DT.cardR),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.delete_rounded, color: _DT.expFg, size: 24),
            SizedBox(height: 4),
            Text('Excluir',
                style: TextStyle(
                    color: _DT.expFg,
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
      child: Container(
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
            onTap: onEdit,
            borderRadius: BorderRadius.circular(_DT.cardR),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top: icon + tipo + badge
                  Row(children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            validity.fg.withOpacity(.14),
                            validity.fg.withOpacity(.04)
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child:
                          Icon(_equipIcon(tipo), color: validity.fg, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tipo,
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -.3),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 2),
                          Text('$marca · $modelo',
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey.shade600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _badge(validity),
                  ]),
                  const SizedBox(height: 14),
                  Container(height: 1, color: Colors.grey.shade100),
                  const SizedBox(height: 12),
                  // Bottom: pills + actions
                  Row(children: [
                    _pill(Icons.qr_code_2_rounded, 'Série: $numSerie', context),
                    if (vencimento != null) ...[
                      const SizedBox(width: 8),
                      _pill(Icons.event_rounded, 'Vence: ${_fmt(vencimento!)}',
                          context),
                    ],
                    const Spacer(),
                    _act(Icons.edit_rounded, onEdit, AppTheme.primary),
                    const SizedBox(width: 4),
                    _act(Icons.delete_outline_rounded, onDelete, _DT.expFg),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _badge(_Validity v) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: v.bg, borderRadius: BorderRadius.circular(_DT.chipR)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(v.icon, size: 14, color: v.fg),
          const SizedBox(width: 4),
          Text(v.label,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w700, color: v.fg)),
        ]),
      );

  Widget _pill(IconData icon, String text, BuildContext ctx) => Flexible(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F7FA),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 14, color: Colors.grey.shade500),
            const SizedBox(width: 5),
            Flexible(
              child: Text(text,
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1),
            ),
          ]),
        ),
      );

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

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  IconData _equipIcon(String tipo) {
    final t = tipo.toLowerCase();
    if (t.contains('balança') || t.contains('balanca'))
      return Icons.scale_rounded;
    if (t.contains('termômetro') ||
        t.contains('termometro') ||
        t.contains('temp')) return Icons.thermostat_rounded;
    if (t.contains('pipeta') || t.contains('bureta'))
      return Icons.science_rounded;
    if (t.contains('medidor') || t.contains('ph') || t.contains('condutiv'))
      return Icons.speed_rounded;
    if (t.contains('centrífuga') || t.contains('centrifuga'))
      return Icons.rotate_right_rounded;
    if (t.contains('estufa') || t.contains('forno') || t.contains('mufla'))
      return Icons.local_fire_department_rounded;
    if (t.contains('microscópio') || t.contains('microscopio'))
      return Icons.biotech_rounded;
    if (t.contains('câmara') ||
        t.contains('camara') ||
        t.contains('geladeira') ||
        t.contains('freezer')) return Icons.ac_unit_rounded;
    if (t.contains('agitador') || t.contains('shaker'))
      return Icons.waves_rounded;
    return Icons.precision_manufacturing_rounded;
  }
}

// ===== Form Fields ===========================================================

class _FormFields extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final EquipamentosStore store;
  const _FormFields({required this.formKey, required this.store});

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: SingleChildScrollView(
        child: Column(children: [
          _field(store.tipo, 'Tipo do equipamento',
              Icons.precision_manufacturing_rounded, (v) => store.tipo = v,
              req: true),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: _field(store.marca, 'Marca', Icons.business_rounded,
                  (v) => store.marca = v,
                  req: true),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field(store.modelo, 'Modelo', Icons.category_rounded,
                  (v) => store.modelo = v,
                  req: true),
            ),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: _field(store.numeroSerie, 'Nº Série',
                  Icons.qr_code_2_rounded, (v) => store.numeroSerie = v),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field(store.numeroCertificado, 'Nº Certificado',
                  Icons.verified_outlined, (v) => store.numeroCertificado = v),
            ),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: _DateField(
                  label: 'Última calibração',
                  icon: Icons.build_circle_rounded,
                  date: store.dataUltimaCalibracao,
                  onPick: (d) => store.dataUltimaCalibracao = d),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _DateField(
                  label: 'Vencimento',
                  icon: Icons.event_rounded,
                  date: store.dataVencimento,
                  onPick: (d) => store.dataVencimento = d),
            ),
          ]),
          const SizedBox(height: 8),
          Observer(builder: (_) {
            if (store.formError == null) return const SizedBox.shrink();
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _DT.expBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(children: [
                const Icon(Icons.error_outline_rounded,
                    color: _DT.expFg, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(store.formError!,
                      style: const TextStyle(color: _DT.expFg, fontSize: 13)),
                ),
              ]),
            );
          }),
        ]),
      ),
    );
  }

  Widget _field(
      String init, String label, IconData icon, ValueChanged<String> onChanged,
      {bool req = false}) {
    return TextFormField(
      initialValue: init,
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
          borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      onChanged: onChanged,
      validator: req
          ? (v) => (v == null || v.trim().isEmpty) ? 'Campo obrigatório' : null
          : null,
    );
  }
}

// ===== Date Field ============================================================

class _DateField extends StatelessWidget {
  final String label;
  final IconData icon;
  final DateTime? date;
  final ValueChanged<DateTime?> onPick;
  const _DateField(
      {required this.label,
      required this.icon,
      required this.date,
      required this.onPick});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        onPick(d);
      },
      child: InputDecorator(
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
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
        child: Text(
          date != null
              ? '${date!.day.toString().padLeft(2, '0')}/${date!.month.toString().padLeft(2, '0')}/${date!.year}'
              : 'Selecione',
          style: TextStyle(
              color: date != null ? null : Colors.grey.shade500, fontSize: 14),
        ),
      ),
    );
  }
}

// ===== Validity ==============================================================

class _Validity {
  final String label;
  final Color bg;
  final Color fg;
  final IconData icon;
  const _Validity(this.label, this.bg, this.fg, this.icon);
}

// ===== Enums =================================================================

enum _StatusFilter { all, ok, dueSoon, expired, unknown }

enum _SortBy { dueDateAsc, typeAZ }

// lib/app/modules/funcionarios/pages/funcionarios_page.dart
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:characters/characters.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../theme/app_theme.dart';
import '../stores/funcionarios_store.dart';
import '../../../models/funcionario.dart';

class FuncionariosPage extends StatefulWidget {
  final int empresaId;
  const FuncionariosPage({Key? key, required this.empresaId}) : super(key: key);

  @override
  State<FuncionariosPage> createState() => _FuncionariosPageState();
}

class _FuncionariosPageState extends State<FuncionariosPage> {
  final _formKey = GlobalKey<FormState>();
  late final FuncionariosStore store = Modular.get<FuncionariosStore>();

  // Edição
  bool _isEditing = false;
  int? _editingId;

  // Busca com debounce
  final _searchCtrl = TextEditingController();
  String _query = '';
  Duration get _debounceDuration => const Duration(milliseconds: 300);
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    store.loadByEmpresa(widget.empresaId);

    _searchCtrl.addListener(() {
      _debounce?.cancel();
      _debounce = Timer(_debounceDuration, () {
        final q = _searchCtrl.text.trim();
        if (_query != q) {
          setState(() => _query = q);
          store.setSearch(q);
        }
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  // ====== DIALOG/BOTTOM-SHEET: criar/editar ======
  void _showForm({Funcionario? f}) {
  store.clearForm();
  _isEditing = false;
  _editingId = null;

  if (f != null) {
    store.newNome = f.nome;
    store.newMatricula = f.matricula ?? '';
    store.newSetor = f.setor ?? '';
    store.newGhe = f.ghe ?? '';
    store.newCargo = f.cargo ?? '';
    _isEditing = true;
    _editingId = f.id;
  }

  final screenW = MediaQuery.of(context).size.width;
  final bool isSmall = screenW < 600;
  final bool isWide = screenW >= 520; // para organizar os campos lado a lado

  // Conteúdo observável do formulário (sem LayoutBuilder!)
  final Widget content = Observer(
    builder: (_) {
      return Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: isWide ? 320 : double.infinity,
                child: TextFormField(
                  initialValue: store.newNome,
                  decoration: const InputDecoration(labelText: 'Nome'),
                  onChanged: (v) => store.newNome = v,
                  validator: (_) => null, // validação no backend
                ),
              ),
              SizedBox(
                width: isWide ? 180 : double.infinity,
                child: TextFormField(
                  initialValue: store.newMatricula,
                  decoration: const InputDecoration(labelText: 'Matrícula'),
                  onChanged: (v) => store.newMatricula = v,
                  validator: (_) => null,
                ),
              ),
              SizedBox(
                width: isWide ? 220 : double.infinity,
                child: TextFormField(
                  initialValue: store.newSetor,
                  decoration: const InputDecoration(labelText: 'Setor'),
                  onChanged: (v) => store.newSetor = v,
                  validator: (_) => null,
                ),
              ),
              SizedBox(
                width: isWide ? 180 : double.infinity,
                child: TextFormField(
                  initialValue: store.newGhe,
                  decoration: const InputDecoration(labelText: 'GHE'),
                  onChanged: (v) => store.newGhe = v,
                  validator: (_) => null,
                ),
              ),
              SizedBox(
                width: isWide ? 220 : double.infinity,
                child: TextFormField(
                  initialValue: store.newCargo,
                  decoration: const InputDecoration(labelText: 'Cargo'),
                  onChanged: (v) => store.newCargo = v,
                  validator: (_) => null,
                ),
              ),

              if (store.errorMessage != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    store.errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
              if (store.fieldErrors.isNotEmpty) ...[
                SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: store.fieldErrors.map((fe) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${fe.field}: ${fe.message}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error.withOpacity(0.85),
                            fontSize: 12,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );

  if (isSmall) {
    // Bottom-sheet em telas pequenas (já estava OK)
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          top: 8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _isEditing ? 'Editar Funcionário' : 'Novo Funcionário',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            content,
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () async {
                      await (_isEditing
                          ? store.updateFuncionario(_editingId!, widget.empresaId)
                          : store.addFuncionario(widget.empresaId));
                      if (store.errorMessage == null && store.fieldErrors.isEmpty) {
                        store.clearForm();
                        if (!mounted) return;
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(_isEditing ? 'Funcionário atualizado' : 'Funcionário adicionado')),
                        );
                      }
                    },
                    child: const Text('Salvar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  } else {
    // Dialog em telas médias/grandes — fixa largura para evitar IntrinsicWidth no LayoutBuilder
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(_isEditing ? 'Editar Funcionário' : 'Novo Funcionário'),
        content: SizedBox(
          width: 560, // <- fixa a largura do conteúdo
          child: content,
        ),
        actions: [
          TextButton(
            onPressed: () {
              store.clearForm();
              Navigator.of(context).pop();
            },
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              await (_isEditing
                  ? store.updateFuncionario(_editingId!, widget.empresaId)
                  : store.addFuncionario(widget.empresaId));
              if (store.errorMessage == null && store.fieldErrors.isEmpty) {
                store.clearForm();
                if (!mounted) return;
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(_isEditing ? 'Funcionário atualizado' : 'Funcionário adicionado')),
                );
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}
  // ====== IMPORTAÇÃO ======
  Future<void> _onImportPressed() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'xlsx'],
    );
    if (res == null) return;

    final picked = res.files.single;
    Uint8List? bytes = picked.bytes;

    if (bytes == null && picked.path != null) {
      final fileOnDisk = File(picked.path!);
      bytes = await fileOnDisk.readAsBytes();
    }
    if (bytes == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível ler o arquivo.')),
      );
      return;
    }

    await store.importFile(widget.empresaId, bytes, picked.name);

    if (!mounted) return;
    final snack =
        'Importados: ${store.importedCount}, Atualizados: ${store.updatedCount}, Erros: ${store.importErrors.length}';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(snack),
      action: store.importErrors.isNotEmpty
          ? SnackBarAction(
              label: 'Ver erros',
              onPressed: _showImportErrors,
            )
          : null,
    ));
  }

  void _showImportErrors() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final errs = store.importErrors;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Erros de importação (${errs.length})',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                SizedBox(
                  height: 360,
                  child: ListView.separated(
                    itemCount: errs.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) => Text(
                      errs[i].toString(),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(Funcionario f) async {
    final isSmall = MediaQuery.of(context).size.width < 600;

    Future<void> doDelete() async {
      await store.deleteFuncionario(f.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Funcionário "${f.nome}" excluído.')),
      );
    }

    if (isSmall) {
      final ok = await showModalBottomSheet<bool>(
        context: context,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, size: 36),
              const SizedBox(height: 8),
              Text('Excluir "${f.nome}"?', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              const Text('Esta ação não pode ser desfeita.', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Excluir'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      if (ok == true) await doDelete();
    } else {
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Confirmar exclusão'),
          content: Text('Deseja excluir o funcionário "${f.nome}"?'),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Excluir')),
          ],
        ),
      );
      if (ok == true) await doDelete();
    }
  }

  // ====== UI ======
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Funcionários'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
            onPressed: () => store.loadByEmpresa(widget.empresaId),
          ),
          IconButton(
            icon: const Icon(Icons.upload_file),
            tooltip: 'Importar CSV/XLSX',
            onPressed: _onImportPressed,
          ),
        ],
      ),
      floatingActionButton: LayoutBuilder(
        builder: (context, c) {
          final isWide = MediaQuery.of(context).size.width >= 900;
          return isWide
              ? FloatingActionButton.extended(
                  onPressed: () => _showForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('Novo Funcionário'),
                )
              : FloatingActionButton(
                  onPressed: () => _showForm(),
                  child: const Icon(Icons.add),
                );
        },
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppTheme.pageMaxWidth),
            child: Column(
              children: [
                // Filtros / busca
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.search),
                            labelText: 'Pesquisar por nome',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Importar'),
                        onPressed: _onImportPressed,
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Observer(
                    builder: (_) {
                      if (store.loading && store.funcionarios.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (store.errorMessage != null && store.funcionarios.isEmpty) {
                        return _StateCard.error(
                          message: store.errorMessage!,
                          onRetry: () => store.loadByEmpresa(widget.empresaId),
                        );
                      }

                      final list = store.filtered;
                      if (list.isEmpty) {
                        return const _StateCard.empty(message: 'Nenhum funcionário.');
                      }

                      return RefreshIndicator(
                        onRefresh: () async => store.loadByEmpresa(widget.empresaId),
                        child: LayoutBuilder(
                          builder: (context, c) {
                            final w = c.maxWidth;
                            final orientation = MediaQuery.of(context).orientation;

                            // Breakpoints responsivos + landscape
                            int cross;
                            if (w < 620 && orientation == Orientation.portrait) {
                              cross = 1; // lista em portrait estreito
                            } else if (w < 900) {
                              cross = 2;
                            } else if (w < 1280) {
                              cross = 3;
                            } else {
                              cross = 4;
                            }

                            // Tiles mais altos para evitar overflow (sem switch expression)
                            double aspect;
                            if (cross == 1) {
                              aspect = 16 / 9.2;
                            } else if (cross == 2) {
                              aspect = (orientation == Orientation.landscape) ? 16 / 8.6 : 16 / 8.8;
                            } else if (cross == 3) {
                              aspect = 16 / 9.0;
                            } else {
                              aspect = 16 / 9.6;
                            }

                            return GridView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cross,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: aspect,
                              ),
                              itemCount: list.length,
                              itemBuilder: (_, i) {
                                final f = list[i];
                                return Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          child: Text(
                                            f.nome.isNotEmpty
                                                ? f.nome.characters.first.toUpperCase()
                                                : '?',
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                f.nome,
                                                style: Theme.of(context).textTheme.titleMedium,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 4),
                                              Wrap(
                                                spacing: 8,
                                                runSpacing: 4, // positivo evita “aperto”
                                                children: [
                                                  if ((f.matricula ?? '').isNotEmpty)
                                                    _pill(context, Icons.badge_outlined, f.matricula!),
                                                  if ((f.setor ?? '').isNotEmpty)
                                                    _pill(context, Icons.apartment_outlined, f.setor!),
                                                  if ((f.ghe ?? '').isNotEmpty)
                                                    _pill(context, Icons.shield_outlined, 'GHE ${f.ghe!}'),
                                                  if ((f.cargo ?? '').isNotEmpty)
                                                    _pill(context, Icons.work_outline, f.cargo!),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Editar',
                                          icon: const Icon(Icons.edit_outlined),
                                          onPressed: () => _showForm(f: f),
                                        ),
                                        IconButton(
                                          tooltip: 'Excluir',
                                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                                          onPressed: () => _confirmDelete(f),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pill(BuildContext context, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), // mais compacto
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 13),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 13),
          overflow: TextOverflow.ellipsis,
        ),
      ]),
    );
  }
}

// ---- States (empty / error) --------------------------------------------------

class _StateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const _StateCard._({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  // pode ser const
  const _StateCard.empty({required String message})
      : this._(
          icon: Icons.person_search_outlined,
          title: 'Nenhum registro',
          message: message,
        );

  // não const (tem callback)
  _StateCard.error({required String message, VoidCallback? onRetry})
      : this._(
          icon: Icons.error_outline,
          title: 'Ocorreu um erro',
          message: message,
          action: onRetry == null
              ? null
              : OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tentar novamente'),
                ),
        );

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 12),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(.7),
                      ),
                ),
                if (action != null) ...[
                  const SizedBox(height: 12),
                  action!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
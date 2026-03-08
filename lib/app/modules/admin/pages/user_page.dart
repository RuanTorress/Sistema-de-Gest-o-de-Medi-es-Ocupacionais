// lib/app/modules/admin/pages/users_page.dart
import 'dart:async';
import 'package:englabor_app/app/models/user.dart';
import 'package:englabor_app/app/modules/admin/stores/user_store.dart';
import 'package:englabor_app/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({Key? key}) : super(key: key);

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final store = Modular.get<UsersStore>();
  final searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    store.fetch();
    searchCtrl.addListener(() {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 500), () {
        store.setSearch(searchCtrl.text);
        store.setPage(1);
        store.fetch();
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openCreateDialog() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const UserFormDialog(),
    );
    if (created == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usuário criado com sucesso')),
      );
      store.fetch();
    }
  }

  Future<void> _openEditDialog(User user) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => UserFormDialog(user: user),
    );
    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Usuário atualizado com sucesso')),
      );
      store.fetch();
    }
  }

  Future<void> _resetPassword(User user) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Resetar senha'),
        content: const Text(
          'A senha do usuário será resetada para: 123mudar\nDeseja continuar?',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Resetar')),
        ],
      ),
    );
    if (ok == true) {
      final done = await store.resetPassword(user.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(done
              ? 'Senha resetada para 123mudar'
              : (store.errorMessage ?? 'Erro ao resetar senha')),
        ),
      );
    }
  }

  Future<bool?> _confirmDelete(User user) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar remoção'),
        content: Text('Deseja remover o usuário "${user.nome}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Remover')),
        ],
      ),
    );
  }

  Future<void> _removeUser(User user) async {
    final ok = await _confirmDelete(user);
    if (ok == true) {
      final removed = await store.remove(user.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(removed
                ? 'Usuário "${user.nome}" removido'
                : (store.errorMessage ?? 'Erro ao remover usuário'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Voltar',
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Modular.to.pushReplacementNamed('/home/');
            }
          },
        ),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Administrativo — Usuários',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: Colors.white)),
            const SizedBox(height: 2),
            Text('Gerencie usuários, perfis e permissões',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.white.withOpacity(.9))),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Recarregar',
            onPressed: store.fetch,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('Novo Usuário'),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppTheme.pageMaxWidth),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ===== Filtros =====
                  _FiltersCard(searchCtrl: searchCtrl, store: store),

                  const SizedBox(height: 12),

                  // ===== Conteúdo (tabela/lista) =====
                  Expanded(
                    child: Observer(
                      builder: (_) {
                        if (store.loading) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (store.errorMessage != null) {
                          return _EmptyState(
                            icon: Icons.error_outline,
                            title: 'Ocorreu um erro',
                            message: store.errorMessage!,
                            action: TextButton.icon(
                              onPressed: store.fetch,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Tentar novamente'),
                            ),
                          );
                        }
                        if (store.users.isEmpty) {
                          return const _EmptyState(
                            icon: Icons.person_search_outlined,
                            title: 'Nenhum usuário encontrado',
                            message: 'Ajuste os filtros ou tente outra busca.',
                          );
                        }

                        return LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth > 760;
                            return isWide
                                ? _UsersDataTableModern(
                                    users: store.users,
                                    onEdit: _openEditDialog,
                                    onResetPassword: _resetPassword,
                                    onDelete: _removeUser,
                                  )
                                : _UsersListModern(
                                    users: store.users,
                                    onEdit: _openEditDialog,
                                    onResetPassword: _resetPassword,
                                    onDelete: _removeUser,
                                  );
                          },
                        );
                      },
                    ),
                  ),

                  // ===== Paginação =====
                  const SizedBox(height: 12),
                  Observer(
                    builder: (_) {
                      if (store.total <= store.limit)
                        return const SizedBox.shrink();
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                tooltip: 'Anterior',
                                onPressed: store.page > 1
                                    ? () {
                                        store.setPage(store.page - 1);
                                        store.fetch();
                                      }
                                    : null,
                                icon: const Icon(Icons.chevron_left),
                              ),
                              Text(
                                  'Página ${store.page} de ${store.totalPages}'),
                              IconButton(
                                tooltip: 'Próxima',
                                onPressed: store.page < store.totalPages
                                    ? () {
                                        store.setPage(store.page + 1);
                                        store.fetch();
                                      }
                                    : null,
                                icon: const Icon(Icons.chevron_right),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FiltersCard extends StatelessWidget {
  const _FiltersCard({required this.searchCtrl, required this.store});

  final TextEditingController searchCtrl;
  final UsersStore store;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, c) {
            final isNarrow = c.maxWidth < 680;
            final inputs = <Widget>[
              // Busca
              Expanded(
                flex: isNarrow ? 0 : 2,
                child: TextField(
                  controller: searchCtrl,
                  decoration: InputDecoration(
                    labelText: 'Buscar por nome, CPF, e-mail ou telefone',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => searchCtrl.clear(),
                          )
                        : null,
                  ),
                ),
              ),
              if (!isNarrow) const SizedBox(width: 12),

              // Perfil
              SizedBox(
                width: isNarrow ? double.infinity : 200,
                child: DropdownButtonFormField<String>(
                  value: store.roleFilter.isEmpty ? null : store.roleFilter,
                  decoration: const InputDecoration(labelText: 'Perfil'),
                  items: const [
                    DropdownMenuItem(value: 'user', child: Text('Usuário')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  ],
                  onChanged: (v) {
                    store.setRoleFilter(v ?? '');
                    store.setPage(1);
                    store.fetch();
                  },
                ),
              ),
              if (!isNarrow) const SizedBox(width: 12),

              // Ordenação
              SizedBox(
                width: isNarrow ? double.infinity : 200,
                child: DropdownButtonFormField<String>(
                  value: store.sortBy,
                  decoration: const InputDecoration(labelText: 'Ordenar por'),
                  items: const [
                    DropdownMenuItem(
                        value: 'created_at', child: Text('Mais recentes')),
                    DropdownMenuItem(value: 'nome', child: Text('Nome')),
                    DropdownMenuItem(value: 'email', child: Text('E-mail')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      store.setSort(v, store.sortDir);
                      store.fetch();
                    }
                  },
                ),
              ),
              if (!isNarrow) const SizedBox(width: 8),

              // Direção
              SizedBox(
                width: isNarrow ? double.infinity : 56,
                child: Tooltip(
                  message: store.sortDir == 'desc' ? 'Ordem desc' : 'Ordem asc',
                  child: OutlinedButton(
                    onPressed: () {
                      store.setSort(store.sortBy,
                          store.sortDir == 'desc' ? 'asc' : 'desc');
                      store.fetch();
                    },
                    child: Icon(
                        store.sortDir == 'desc' ? Icons.south : Icons.north),
                  ),
                ),
              ),
            ];

            if (isNarrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  inputs[0],
                  const SizedBox(height: 8),
                  inputs[1],
                  const SizedBox(height: 8),
                  inputs[2],
                  const SizedBox(height: 8),
                  inputs[3],
                ],
              );
            } else {
              return Row(children: inputs);
            }
          },
        ),
      ),
    );
  }
}

// ===== DataTable (wide) com rolagem horizontal =====
class _UsersDataTableModern extends StatelessWidget {
  const _UsersDataTableModern({
    super.key,
    required this.users,
    required this.onEdit,
    required this.onResetPassword,
    required this.onDelete,
  });

  final List<User> users;
  final void Function(User) onEdit;
  final void Function(User) onResetPassword;
  final void Function(User) onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 700),
            child: DataTable(
              columnSpacing: 20,
              headingRowColor: MaterialStateProperty.resolveWith((states) =>
                  Theme.of(context).colorScheme.background.withOpacity(.6)),
              headingTextStyle: Theme.of(context).textTheme.labelLarge,
              dataTextStyle: Theme.of(context).textTheme.bodyMedium,
              columns: const [
                DataColumn(label: SizedBox(width: 40, child: Text(''))),
                DataColumn(label: Text('Nome')),
                DataColumn(label: Text('E-mail')),
                DataColumn(label: Text('Perfil')),
                DataColumn(label: Text('Ações')),
              ],
              rows: users.map((u) {
                final initial = u.nome.trim().isNotEmpty
                    ? u.nome.trim().substring(0, 1).toUpperCase()
                    : '?';
                return DataRow(cells: [
                  DataCell(CircleAvatar(
                    radius: 16,
                    backgroundColor: u.role == 'admin'
                        ? Colors.red.withOpacity(.14)
                        : Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(.14),
                    child: Text(initial,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  )),
                  DataCell(Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(u.nome),
                      const SizedBox(height: 4),
                      Text(u.cpf, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  )),
                  DataCell(Text(u.email)),
                  DataCell(Chip(
                    label: Text(u.role),
                    backgroundColor: u.role == 'admin'
                        ? Colors.red.withOpacity(.08)
                        : Colors.blue.withOpacity(.06),
                  )),
                  DataCell(Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                        tooltip: 'Editar',
                        onPressed: () => onEdit(u),
                        icon: const Icon(Icons.edit_outlined)),
                    IconButton(
                        tooltip: 'Resetar senha',
                        onPressed: () => onResetPassword(u),
                        icon: const Icon(Icons.restart_alt)),
                    PopupMenuButton<_RowAction>(
                        tooltip: 'Mais ações',
                        onSelected: (action) {
                          switch (action) {
                            case _RowAction.edit:
                              onEdit(u);
                              break;
                            case _RowAction.reset:
                              onResetPassword(u);
                              break;
                            case _RowAction.delete:
                              onDelete(u);
                              break;
                          }
                        },
                        itemBuilder: (context) => const [
                              PopupMenuItem(
                                  value: _RowAction.edit,
                                  child: ListTile(
                                      leading: Icon(Icons.edit_outlined),
                                      title: Text('Editar'),
                                      dense: true,
                                      contentPadding: EdgeInsets.zero)),
                              PopupMenuItem(
                                  value: _RowAction.reset,
                                  child: ListTile(
                                      leading: Icon(Icons.restart_alt),
                                      title: Text('Resetar senha'),
                                      dense: true,
                                      contentPadding: EdgeInsets.zero)),
                              PopupMenuItem(
                                  value: _RowAction.delete,
                                  child: ListTile(
                                      leading: Icon(Icons.delete_outline),
                                      title: Text('Excluir'),
                                      dense: true,
                                      contentPadding: EdgeInsets.zero)),
                            ],
                        child: const Icon(Icons.more_horiz)),
                  ])),
                ]);
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

// ===== Lista (narrow) com visual moderno =====
class _UsersListModern extends StatelessWidget {
  const _UsersListModern({
    super.key,
    required this.users,
    required this.onEdit,
    required this.onResetPassword,
    required this.onDelete,
  });

  final List<User> users;
  final void Function(User) onEdit;
  final void Function(User) onResetPassword;
  final void Function(User) onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: users.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final u = users[index];
        final initial = u.nome.trim().isNotEmpty
            ? u.nome.trim().substring(0, 1).toUpperCase()
            : '?';
        final bg = u.role == 'admin'
            ? Colors.red.withOpacity(.12)
            : Theme.of(context).colorScheme.primary.withOpacity(.10);
        return Card(
          elevation: 2,
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            title: Text(u.nome, style: Theme.of(context).textTheme.titleMedium),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(u.email, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 6),
                  Wrap(spacing: 8, runSpacing: 4, children: [
                    _pill(context, Icons.badge_outlined, u.cpf),
                    _pill(context, Icons.phone_outlined, u.telefone ?? '-'),
                    Chip(
                      label: Text(u.role),
                      backgroundColor: bg,
                    ),
                  ])
                ],
              ),
            ),
            leading: CircleAvatar(
              radius: 20,
              backgroundColor: bg,
              child: Text(initial,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                  tooltip: 'Editar',
                  onPressed: () => onEdit(u),
                  icon: const Icon(Icons.edit_outlined)),
              PopupMenuButton<_RowAction>(
                onSelected: (action) {
                  switch (action) {
                    case _RowAction.edit:
                      onEdit(u);
                      break;
                    case _RowAction.reset:
                      onResetPassword(u);
                      break;
                    case _RowAction.delete:
                      onDelete(u);
                      break;
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _RowAction.reset,
                    child: ListTile(
                      leading: Icon(Icons.restart_alt),
                      title: Text('Resetar senha'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: _RowAction.delete,
                    child: ListTile(
                      leading: Icon(Icons.delete_outline),
                      title: Text('Excluir'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
                child: const Icon(Icons.more_horiz),
              ),
            ]),
            onTap: () => onEdit(u),
            onLongPress: () => onDelete(u),
          ),
        );
      },
    );
  }

  Widget _pill(BuildContext context, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14),
        const SizedBox(width: 4),
        Text(text),
      ]),
    );
  }
}

// Ações possíveis por linha
enum _RowAction { edit, reset, delete }

// ===== Dialog de criação/edição (mesma lógica, visual levemente polido) =====
class UserFormDialog extends StatefulWidget {
  final User? user;
  const UserFormDialog({Key? key, this.user}) : super(key: key);

  @override
  State<UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<UserFormDialog> {
  final store = Modular.get<UsersStore>();
  final formKey = GlobalKey<FormState>();

  final nomeCtrl = TextEditingController();
  final cpfCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final telefoneCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  String role = 'user';

  @override
  void initState() {
    super.initState();
    final u = widget.user;
    if (u != null) {
      nomeCtrl.text = u.nome;
      cpfCtrl.text = u.cpf;
      emailCtrl.text = u.email;
      telefoneCtrl.text = u.telefone ?? '';
      role = u.role;
    }
  }

  @override
  void dispose() {
    nomeCtrl.dispose();
    cpfCtrl.dispose();
    emailCtrl.dispose();
    telefoneCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.user != null;
    return AlertDialog(
      title: Text(isEdit ? 'Editar usuário' : 'Novo usuário'),
      content: Builder(builder: (context) {
        final isMobile = MediaQuery.of(context).size.width < 520;
        Widget fields = Form(
          key: formKey,
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: nomeCtrl,
                      decoration: const InputDecoration(labelText: 'Nome'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Informe o nome'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: cpfCtrl,
                      decoration: const InputDecoration(labelText: 'CPF'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Informe o CPF'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emailCtrl,
                      decoration: const InputDecoration(labelText: 'E-mail'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty)
                          return 'Informe o e-mail';
                        if (!RegExp(r'^.+@.+\..+$').hasMatch(v))
                          return 'E-mail inválido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: telefoneCtrl,
                      decoration: const InputDecoration(labelText: 'Telefone'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: role,
                      items: const [
                        DropdownMenuItem(value: 'user', child: Text('Usuário')),
                        DropdownMenuItem(value: 'admin', child: Text('Admin')),
                      ],
                      onChanged: (v) => setState(() => role = v ?? 'user'),
                      decoration: const InputDecoration(labelText: 'Perfil'),
                    ),
                    const SizedBox(height: 12),
                    if (!isEdit)
                      TextFormField(
                        controller: passwordCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Senha'),
                        validator: (v) => (v == null || v.length < 6)
                            ? 'Mínimo 6 caracteres'
                            : null,
                      ),
                  ],
                )
              : Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: 360,
                      child: TextFormField(
                        controller: nomeCtrl,
                        decoration: const InputDecoration(labelText: 'Nome'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Informe o nome'
                            : null,
                      ),
                    ),
                    SizedBox(
                      width: 160,
                      child: TextFormField(
                        controller: cpfCtrl,
                        decoration: const InputDecoration(labelText: 'CPF'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Informe o CPF'
                            : null,
                      ),
                    ),
                    SizedBox(
                      width: 360,
                      child: TextFormField(
                        controller: emailCtrl,
                        decoration: const InputDecoration(labelText: 'E-mail'),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty)
                            return 'Informe o e-mail';
                          if (!RegExp(r'^.+@.+\..+$').hasMatch(v))
                            return 'E-mail inválido';
                          return null;
                        },
                      ),
                    ),
                    SizedBox(
                      width: 160,
                      child: TextFormField(
                        controller: telefoneCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Telefone'),
                      ),
                    ),
                    SizedBox(
                      width: 200,
                      child: DropdownButtonFormField<String>(
                        value: role,
                        items: const [
                          DropdownMenuItem(
                              value: 'user', child: Text('Usuário')),
                          DropdownMenuItem(
                              value: 'admin', child: Text('Admin')),
                        ],
                        onChanged: (v) => setState(() => role = v ?? 'user'),
                        decoration: const InputDecoration(labelText: 'Perfil'),
                      ),
                    ),
                    if (!isEdit)
                      SizedBox(
                        width: 200,
                        child: TextFormField(
                          controller: passwordCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(labelText: 'Senha'),
                          validator: (v) => (v == null || v.length < 6)
                              ? 'Mínimo 6 caracteres'
                              : null,
                        ),
                      ),
                  ],
                ),
        );

        return SizedBox(
          width: isMobile ? double.infinity : 560,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                fields,
                const SizedBox(height: 16),
                if (isMobile)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancelar')),
                      const SizedBox(height: 8),
                      Observer(
                        builder: (_) => FilledButton(
                          onPressed: store.loading
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  bool ok;
                                  if (isEdit) {
                                    ok = await store.update(
                                      widget.user!.id,
                                      nome: nomeCtrl.text.trim(),
                                      cpf: cpfCtrl.text.trim(),
                                      email: emailCtrl.text.trim(),
                                      telefone: telefoneCtrl.text.trim().isEmpty
                                          ? null
                                          : telefoneCtrl.text.trim(),
                                      role: role,
                                    );
                                  } else {
                                    ok = await store.create(
                                      nome: nomeCtrl.text.trim(),
                                      cpf: cpfCtrl.text.trim(),
                                      email: emailCtrl.text.trim(),
                                      telefone: telefoneCtrl.text.trim().isEmpty
                                          ? null
                                          : telefoneCtrl.text.trim(),
                                      password: passwordCtrl.text,
                                      role: role,
                                    );
                                  }
                                  if (!mounted) return;
                                  if (ok) {
                                    Navigator.pop(context, true);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                            content: Text(store.errorMessage ??
                                                'Erro ao salvar usuário')));
                                  }
                                },
                          child: Text(isEdit ? 'Salvar' : 'Criar'),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      }),
      actions: isEdit || MediaQuery.of(context).size.width >= 520
          ? [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancelar')),
              Observer(
                builder: (_) => FilledButton(
                  onPressed: store.loading
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          bool ok;
                          if (isEdit) {
                            ok = await store.update(
                              widget.user!.id,
                              nome: nomeCtrl.text.trim(),
                              cpf: cpfCtrl.text.trim(),
                              email: emailCtrl.text.trim(),
                              telefone: telefoneCtrl.text.trim().isEmpty
                                  ? null
                                  : telefoneCtrl.text.trim(),
                              role: role,
                            );
                          } else {
                            ok = await store.create(
                              nome: nomeCtrl.text.trim(),
                              cpf: cpfCtrl.text.trim(),
                              email: emailCtrl.text.trim(),
                              telefone: telefoneCtrl.text.trim().isEmpty
                                  ? null
                                  : telefoneCtrl.text.trim(),
                              password: passwordCtrl.text,
                              role: role,
                            );
                          }
                          if (!mounted) return;
                          if (ok) {
                            Navigator.pop(context, true);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(store.errorMessage ??
                                      'Erro ao salvar usuário')),
                            );
                          }
                        },
                  child: Text(isEdit ? 'Salvar' : 'Criar'),
                ),
              ),
            ]
          : null,
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox.expand(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 40, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 12),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withOpacity(.7),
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
    );
  }
}

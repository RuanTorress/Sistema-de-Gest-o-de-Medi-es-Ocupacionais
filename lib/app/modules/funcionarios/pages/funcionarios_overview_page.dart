// lib/app/modules/funcionarios/pages/funcionarios_overview_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';

// ═══ Design Tokens ═══
class _DT {
  static const Color hdrStart = Color(0xFF283593);
  static const Color hdrEnd = Color(0xFF5C6BC0);
  static const Color bg = Color(0xFFF5F7FA);
  static const Color accent = Color(0xFF283593);
  static const double cardR = 16;
  static BoxShadow cardShadow = BoxShadow(
    color: Colors.black.withOpacity(.06),
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
}

// ═══ Mock data ═══
class _MockFunc {
  final String nome;
  final String matricula;
  final String cargo;
  final String setor;
  final String ghe;
  final String empresa;
  final String status;
  final String dataAdmissao;
  final String telefone;

  const _MockFunc({
    required this.nome,
    required this.matricula,
    required this.cargo,
    required this.setor,
    required this.ghe,
    required this.empresa,
    required this.status,
    required this.dataAdmissao,
    required this.telefone,
  });
}

const _mockData = <_MockFunc>[
  _MockFunc(
    nome: 'Roberto Almeida Costa',
    matricula: '10254',
    cargo: 'Analista químico',
    setor: 'Laboratório',
    ghe: 'GHE-01',
    empresa: 'Indústria Química Nacional',
    status: 'ATIVO',
    dataAdmissao: '12/03/2019',
    telefone: '(11) 99876-1234',
  ),
  _MockFunc(
    nome: 'Fernanda Lima Santos',
    matricula: '10312',
    cargo: 'Operadora de envase',
    setor: 'Envase',
    ghe: 'GHE-03',
    empresa: 'Indústria Química Nacional',
    status: 'ATIVO',
    dataAdmissao: '05/07/2020',
    telefone: '(11) 98765-5678',
  ),
  _MockFunc(
    nome: 'Marcos Vinícius Souza',
    matricula: '20455',
    cargo: 'Soldador',
    setor: 'Soldagem',
    ghe: 'GHE-05',
    empresa: 'Metalúrgica São Paulo',
    status: 'ATIVO',
    dataAdmissao: '18/01/2018',
    telefone: '(11) 97654-9012',
  ),
  _MockFunc(
    nome: 'Ricardo Pereira Neto',
    matricula: '20601',
    cargo: 'Pintor industrial',
    setor: 'Pintura',
    ghe: 'GHE-07',
    empresa: 'Metalúrgica São Paulo',
    status: 'AFASTADO',
    dataAdmissao: '22/09/2021',
    telefone: '(11) 96543-3456',
  ),
  _MockFunc(
    nome: 'Antônio Carlos Dias',
    matricula: '30102',
    cargo: 'Pedreiro',
    setor: 'Obra civil',
    ghe: 'GHE-10',
    empresa: 'Construtora Engenharia Ltda',
    status: 'ATIVO',
    dataAdmissao: '03/05/2022',
    telefone: '(11) 95432-7890',
  ),
  _MockFunc(
    nome: 'Jorge Luís Martins',
    matricula: '30210',
    cargo: 'Pintor',
    setor: 'Pintura',
    ghe: 'GHE-11',
    empresa: 'Construtora Engenharia Ltda',
    status: 'ATIVO',
    dataAdmissao: '14/08/2023',
    telefone: '(11) 94321-4567',
  ),
  _MockFunc(
    nome: 'Carla Mendes Ferreira',
    matricula: '10401',
    cargo: 'Técnica de laboratório',
    setor: 'Laboratório',
    ghe: 'GHE-01',
    empresa: 'Indústria Química Nacional',
    status: 'ATIVO',
    dataAdmissao: '27/02/2021',
    telefone: '(11) 93210-1234',
  ),
  _MockFunc(
    nome: 'Paulo Henrique Silva',
    matricula: '20703',
    cargo: 'Operador de caldeira',
    setor: 'Caldeiraria',
    ghe: 'GHE-06',
    empresa: 'Metalúrgica São Paulo',
    status: 'INATIVO',
    dataAdmissao: '10/04/2017',
    telefone: '(11) 92109-5678',
  ),
];

// ═══ Status helpers ═══
class _St {
  final String label;
  final Color color;
  final IconData icon;
  const _St(this.label, this.color, this.icon);
  static _St from(String s) {
    switch (s) {
      case 'ATIVO':
        return const _St(
            'Ativo', Color(0xFF2E7D32), Icons.check_circle_rounded);
      case 'AFASTADO':
        return const _St(
            'Afastado', Color(0xFFF57F17), Icons.warning_amber_rounded);
      case 'INATIVO':
        return const _St('Inativo', Color(0xFF9E9E9E), Icons.cancel_rounded);
      default:
        return const _St('Pendente', Color(0xFFF9A825), Icons.pending_rounded);
    }
  }
}

// ═══ Page ═══
class FuncionariosOverviewPage extends StatefulWidget {
  const FuncionariosOverviewPage({Key? key}) : super(key: key);
  @override
  State<FuncionariosOverviewPage> createState() =>
      _FuncionariosOverviewPageState();
}

class _FuncionariosOverviewPageState extends State<FuncionariosOverviewPage> {
  String _filter = 'TODOS';
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchCtrl
        .addListener(() => setState(() => _query = _searchCtrl.text.trim()));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<_MockFunc> get _filtered {
    var list = _mockData.toList();
    if (_filter != 'TODOS')
      list = list.where((f) => f.status == _filter).toList();
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list
          .where((f) =>
              f.nome.toLowerCase().contains(q) ||
              f.matricula.toLowerCase().contains(q) ||
              f.cargo.toLowerCase().contains(q) ||
              f.setor.toLowerCase().contains(q) ||
              f.empresa.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final data = _filtered;
    final ativos = _mockData.where((f) => f.status == 'ATIVO').length;
    final afastados = _mockData.where((f) => f.status == 'AFASTADO').length;
    final inativos = _mockData.where((f) => f.status == 'INATIVO').length;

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
              SliverToBoxAdapter(
                  child: _buildHeader(ativos, afastados, inativos)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: _buildSearchBar(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: _buildFilters(ativos, afastados, inativos),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Text(
                    '${data.length} ${data.length == 1 ? 'funcionário' : 'funcionários'}',
                    style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              data.isEmpty
                  ? SliverFillRemaining(child: _buildEmpty())
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: _FuncCard(f: data[i]),
                        ),
                        childCount: data.length,
                      ),
                    ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
            ],
          ),
        ),
      ),
    );
  }

  // ═══ Header ═══
  Widget _buildHeader(int ativos, int afastados, int inativos) {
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
              _hdrBtn(Icons.person_add_alt_1_rounded, () {}),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.groups_rounded,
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
                      Text('Colaboradores de todas as empresas',
                          style: TextStyle(
                              color: Colors.white.withOpacity(.85),
                              fontSize: 13)),
                    ]),
              ),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              _counter(Icons.check_circle_rounded, '$ativos', 'Ativos'),
              const SizedBox(width: 8),
              _counter(Icons.warning_amber_rounded, '$afastados', 'Afastados'),
              const SizedBox(width: 8),
              _counter(Icons.groups_rounded, '${_mockData.length}', 'Total'),
            ]),
          ]),
        ),
      ),
    );
  }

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

  Widget _counter(IconData icon, String val, String label) => Expanded(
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
                style: TextStyle(
                    color: Colors.white.withOpacity(.8), fontSize: 10)),
          ]),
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
              hintText: 'Buscar nome, cargo, setor, empresa…',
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

  // ═══ Filters ═══
  Widget _buildFilters(int ativos, int afastados, int inativos) {
    Widget chip(String label, String val, int count) {
      final sel = _filter == val;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text('$label ($count)'),
          selected: sel,
          onSelected: (_) => setState(() => _filter = val),
          selectedColor: _DT.accent.withOpacity(.15),
          labelStyle: TextStyle(
            color: sel ? _DT.accent : Colors.grey.shade600,
            fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
            fontSize: 13,
          ),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          side: BorderSide(
              color: sel ? _DT.accent.withOpacity(.4) : Colors.grey.shade300),
          showCheckmark: false,
          padding: const EdgeInsets.symmetric(horizontal: 4),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: [
        chip('Todos', 'TODOS', _mockData.length),
        chip('Ativos', 'ATIVO', ativos),
        chip('Afastados', 'AFASTADO', afastados),
        chip('Inativos', 'INATIVO', inativos),
      ]),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: _DT.accent.withOpacity(.08),
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.groups_rounded,
              size: 36, color: _DT.accent.withOpacity(.5)),
        ),
        const SizedBox(height: 20),
        const Text('Nenhum funcionário encontrado',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ═══ Func Card ═══
class _FuncCard extends StatelessWidget {
  final _MockFunc f;
  const _FuncCard({required this.f});

  @override
  Widget build(BuildContext ctx) {
    final st = _St.from(f.status);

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
          onTap: () => _showDetail(ctx),
          child: Column(children: [
            // Status bar
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: st.color,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(_DT.cardR)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row
                    Row(children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _DT.accent.withOpacity(.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            _initials(f.nome),
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: _DT.accent),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(f.nome,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -.3),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text('Mat: ${f.matricula}',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600)),
                            ]),
                      ),
                      _statusChip(st),
                    ]),
                    const SizedBox(height: 14),
                    // Role card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _DT.accent.withOpacity(.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _DT.accent.withOpacity(.12)),
                      ),
                      child: Row(children: [
                        Icon(Icons.work_rounded, color: _DT.accent, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(f.cargo,
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 2),
                                Text('${f.setor} • ${f.ghe}',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade500)),
                              ]),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    // Info pills
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      _pill(Icons.business_rounded, f.empresa),
                      _pill(Icons.calendar_today_rounded, f.dataAdmissao),
                      _pill(Icons.phone_rounded, f.telefone),
                    ]),
                  ]),
            ),
          ]),
        ),
      ),
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return parts.first.substring(0, 2).toUpperCase();
  }

  Widget _statusChip(_St st) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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

  Widget _pill(IconData icon, String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 12, color: Colors.grey.shade500),
          const SizedBox(width: 4),
          Flexible(
            child: Text(text,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
        ]),
      );

  // ═══ Detail ═══
  void _showDetail(BuildContext ctx) {
    final st = _St.from(f.status);

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: .65,
        minChildSize: .4,
        maxChildSize: .9,
        expand: false,
        builder: (_, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Center(
                child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2)),
            )),
            const SizedBox(height: 20),
            // Header
            Row(children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient:
                      const LinearGradient(colors: [_DT.hdrStart, _DT.hdrEnd]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(_initials(f.nome),
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f.nome,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('Matrícula: ${f.matricula}',
                          style: TextStyle(
                              fontSize: 13, color: Colors.grey.shade600)),
                    ]),
              ),
              _statusChip(st),
            ]),
            const SizedBox(height: 24),
            _detailSection('Função', [
              _detailRow('Cargo', f.cargo),
              _detailRow('Setor', f.setor),
              _detailRow('GHE', f.ghe),
            ]),
            const SizedBox(height: 16),
            _detailSection('Empresa', [
              _detailRow('Nome', f.empresa),
              _detailRow('Admissão', f.dataAdmissao),
            ]),
            const SizedBox(height: 16),
            _detailSection('Contato', [
              _detailRow('Telefone', f.telefone),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _detailSection(String title, List<Widget> rows) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        ...rows,
      ]);

  Widget _detailRow(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Expanded(
              flex: 2,
              child: Text(label,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600))),
          Expanded(
              flex: 3,
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600))),
        ]),
      );
}

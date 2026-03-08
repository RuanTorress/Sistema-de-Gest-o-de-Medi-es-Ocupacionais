// lib/app/modules/ruido/pages/ruido_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';

// ═══ Design Tokens ═══
class _DT {
  static const Color hdrStart = Color(0xFFF57C00);
  static const Color hdrEnd = Color(0xFFFFB74D);
  static const Color bg = Color(0xFFF5F7FA);
  static const Color accent = Color(0xFFF57C00);
  static const double cardR = 16;
  static BoxShadow cardShadow = BoxShadow(
    color: Colors.black.withOpacity(.06),
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
}

// ═══ Mock data ═══
class _MockMedicao {
  final String empresa;
  final String funcionario;
  final String setor;
  final String funcao;
  final double nenQ5;
  final double lavgQ5;
  final double nenQ3;
  final double lavgQ3;
  final String equipamento;
  final String data;
  final String horaInicio;
  final String horaFim;
  final String tempoMostragem;
  final double calibInicial;
  final double calibFinal;
  final double desvio;
  final String status;
  final String jornada;

  const _MockMedicao({
    required this.empresa,
    required this.funcionario,
    required this.setor,
    required this.funcao,
    required this.nenQ5,
    required this.lavgQ5,
    required this.nenQ3,
    required this.lavgQ3,
    required this.equipamento,
    required this.data,
    required this.horaInicio,
    required this.horaFim,
    required this.tempoMostragem,
    required this.calibInicial,
    required this.calibFinal,
    required this.desvio,
    required this.status,
    required this.jornada,
  });
}

const _mockData = <_MockMedicao>[
  _MockMedicao(
    empresa: 'Metalúrgica São Paulo',
    funcionario: 'Carlos Eduardo Silva',
    setor: 'Produção',
    funcao: 'Operador de prensa',
    nenQ5: 87.2,
    lavgQ5: 85.6,
    nenQ3: 89.1,
    lavgQ3: 87.4,
    equipamento: 'DOS-600 • SN-2024-001',
    data: '05/03/2026',
    horaInicio: '08:15',
    horaFim: '14:30',
    tempoMostragem: '06:15:00',
    calibInicial: 114.0,
    calibFinal: 114.2,
    desvio: 0.2,
    status: 'CONCLUIDO',
    jornada: '08:00',
  ),
  _MockMedicao(
    empresa: 'Metalúrgica São Paulo',
    funcionario: 'Maria Aparecida Santos',
    setor: 'Expedição',
    funcao: 'Auxiliar de logística',
    nenQ5: 78.4,
    lavgQ5: 76.1,
    nenQ3: 80.2,
    lavgQ3: 78.0,
    equipamento: 'DOS-600 • SN-2024-001',
    data: '05/03/2026',
    horaInicio: '08:45',
    horaFim: '15:00',
    tempoMostragem: '06:15:00',
    calibInicial: 114.0,
    calibFinal: 114.1,
    desvio: 0.1,
    status: 'CONCLUIDO',
    jornada: '08:00',
  ),
  _MockMedicao(
    empresa: 'Construtora Engenharia Ltda',
    funcionario: 'José Antônio Pereira',
    setor: 'Obra civil',
    funcao: 'Carpinteiro',
    nenQ5: 92.8,
    lavgQ5: 91.3,
    nenQ3: 95.1,
    lavgQ3: 93.7,
    equipamento: 'DOS-700 • SN-2024-005',
    data: '04/03/2026',
    horaInicio: '07:00',
    horaFim: '13:15',
    tempoMostragem: '06:15:00',
    calibInicial: 114.0,
    calibFinal: 114.3,
    desvio: 0.3,
    status: 'CONCLUIDO',
    jornada: '08:48',
  ),
  _MockMedicao(
    empresa: 'Indústria Alimentícia Brasil',
    funcionario: 'Paulo Roberto Oliveira',
    setor: 'Envasamento',
    funcao: 'Operador de máquinas',
    nenQ5: 83.5,
    lavgQ5: 82.0,
    nenQ3: 85.8,
    lavgQ3: 84.2,
    equipamento: 'DOS-600 • SN-2024-002',
    data: '06/03/2026',
    horaInicio: '09:00',
    horaFim: '15:30',
    tempoMostragem: '06:30:00',
    calibInicial: 114.0,
    calibFinal: 114.0,
    desvio: 0.0,
    status: 'ABERTO',
    jornada: '08:00',
  ),
  _MockMedicao(
    empresa: 'Indústria Alimentícia Brasil',
    funcionario: 'Ana Cláudia Ferreira',
    setor: 'Moagem',
    funcao: 'Técnica de qualidade',
    nenQ5: 90.1,
    lavgQ5: 88.7,
    nenQ3: 92.5,
    lavgQ3: 91.0,
    equipamento: 'DOS-600 • SN-2024-002',
    data: '06/03/2026',
    horaInicio: '09:20',
    horaFim: '15:45',
    tempoMostragem: '06:25:00',
    calibInicial: 114.0,
    calibFinal: 114.1,
    desvio: 0.1,
    status: 'ABERTO',
    jornada: '08:00',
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
      case 'CONCLUIDO':
        return const _St(
            'Concluído', Color(0xFF2E7D32), Icons.check_circle_rounded);
      case 'ABERTO':
        return const _St(
            'Em aberto', Color(0xFFF57F17), Icons.timelapse_rounded);
      default:
        return const _St(
            'Rascunho', Color(0xFF9E9E9E), Icons.edit_note_rounded);
    }
  }
}

// ═══ NR-15 risk color ═══
Color _riskColor(double db) {
  if (db <= 80) return const Color(0xFF2E7D32);
  if (db <= 85) return const Color(0xFFF9A825);
  if (db <= 90) return const Color(0xFFEF6C00);
  return const Color(0xFFC62828);
}

String _riskLabel(double db) {
  if (db <= 80) return 'Aceitável';
  if (db <= 85) return 'Nível de ação';
  if (db <= 90) return 'Acima do limite';
  return 'Crítico';
}

// ═══ Page ═══
class RuidoPage extends StatefulWidget {
  const RuidoPage({Key? key}) : super(key: key);
  @override
  State<RuidoPage> createState() => _RuidoPageState();
}

class _RuidoPageState extends State<RuidoPage> {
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

  List<_MockMedicao> get _filtered {
    var list = _mockData.toList();
    if (_filter != 'TODOS')
      list = list.where((m) => m.status == _filter).toList();
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list
          .where((m) =>
              m.funcionario.toLowerCase().contains(q) ||
              m.empresa.toLowerCase().contains(q) ||
              m.setor.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final data = _filtered;
    final concluidos = _mockData.where((m) => m.status == 'CONCLUIDO').length;
    final abertos = _mockData.where((m) => m.status == 'ABERTO').length;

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
              // ── Header ──
              SliverToBoxAdapter(child: _buildHeader(concluidos, abertos)),

              // ── Search ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: _buildSearchBar(),
                ),
              ),

              // ── Filters ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: _buildFilters(concluidos, abertos),
                ),
              ),

              // ── Counter ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Text(
                    '${data.length} ${data.length == 1 ? 'medição' : 'medições'}',
                    style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ),

              // ── List ──
              data.isEmpty
                  ? SliverFillRemaining(child: _buildEmpty())
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: _MedicaoCard(m: data[i]),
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
  Widget _buildHeader(int concluidos, int abertos) {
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
            // Top row
            Row(children: [
              _hdrBtn(Icons.arrow_back_ios_new_rounded, () {
                Navigator.canPop(context)
                    ? Navigator.pop(context)
                    : Modular.to.pushReplacementNamed('/home/');
              }),
              const Spacer(),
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
                child: const Icon(Icons.hearing_rounded,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Medição de Ruído',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.5)),
                      const SizedBox(height: 3),
                      Text('Dosimetria de ruído ocupacional',
                          style: TextStyle(
                              color: Colors.white.withOpacity(.85),
                              fontSize: 13)),
                    ]),
              ),
            ]),
            const SizedBox(height: 16),
            // Stats
            Row(children: [
              _counter(Icons.assignment_turned_in_rounded, '$concluidos',
                  'Concluídas'),
              const SizedBox(width: 8),
              _counter(Icons.pending_actions_rounded, '$abertos', 'Em aberto'),
              const SizedBox(width: 8),
              _counter(Icons.analytics_rounded, '${_mockData.length}', 'Total'),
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
              hintText: 'Buscar funcionário, empresa, setor…',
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
  Widget _buildFilters(int concluidos, int abertos) {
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
        chip('Concluídos', 'CONCLUIDO', concluidos),
        chip('Em aberto', 'ABERTO', abertos),
      ]),
    );
  }

  // ═══ Empty ═══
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
          child: Icon(Icons.hearing_disabled_rounded,
              size: 36, color: _DT.accent.withOpacity(.5)),
        ),
        const SizedBox(height: 20),
        const Text('Nenhuma medição encontrada',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ═══ Medicao Card ═══
class _MedicaoCard extends StatelessWidget {
  final _MockMedicao m;
  const _MedicaoCard({required this.m});

  @override
  Widget build(BuildContext ctx) {
    final st = _St.from(m.status);
    final risk = _riskColor(m.nenQ5);
    final riskLbl = _riskLabel(m.nenQ5);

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
            // Top colored bar
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: risk,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(_DT.cardR)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name + status
                    Row(children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: risk.withOpacity(.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child:
                            Icon(Icons.person_rounded, color: risk, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.funcionario,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -.3),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text('${m.funcao} • ${m.setor}',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600)),
                            ]),
                      ),
                      _statusChip(st),
                    ]),
                    const SizedBox(height: 14),
                    // NEN value highlight
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: risk.withOpacity(.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: risk.withOpacity(.2)),
                      ),
                      child: Row(children: [
                        Icon(Icons.volume_up_rounded, color: risk, size: 20),
                        const SizedBox(width: 10),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('NEN Q5',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600)),
                              Text('${m.nenQ5.toStringAsFixed(1)} dB(A)',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: risk,
                                      letterSpacing: -.5)),
                            ]),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: risk.withOpacity(.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(riskLbl,
                              style: TextStyle(
                                  color: risk,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    // Data pills
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      _pill(Icons.business_rounded, m.empresa),
                      _pill(Icons.calendar_today_rounded, m.data),
                      _pill(Icons.access_time_rounded,
                          '${m.horaInicio} - ${m.horaFim}'),
                      _pill(Icons.build_rounded, m.equipamento),
                    ]),
                  ]),
            ),
          ]),
        ),
      ),
    );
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

  // ═══ Detail bottom sheet ═══
  void _showDetail(BuildContext ctx) {
    final st = _St.from(m.status);
    final risk = _riskColor(m.nenQ5);

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: .75,
        minChildSize: .5,
        maxChildSize: .95,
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
              ),
            ),
            const SizedBox(height: 20),
            // Header
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient:
                      const LinearGradient(colors: [_DT.hdrStart, _DT.hdrEnd]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.hearing_rounded,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.funcionario,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('${m.funcao} • ${m.setor}',
                          style: TextStyle(
                              fontSize: 13, color: Colors.grey.shade600)),
                    ]),
              ),
              _statusChip(st),
            ]),
            const SizedBox(height: 20),
            // Big value
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: risk.withOpacity(.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: risk.withOpacity(.2)),
              ),
              child: Column(children: [
                Text('NEN Q5',
                    style:
                        TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                const SizedBox(height: 4),
                Text('${m.nenQ5.toStringAsFixed(1)} dB(A)',
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: risk)),
                const SizedBox(height: 4),
                Text(_riskLabel(m.nenQ5),
                    style: TextStyle(
                        fontSize: 13,
                        color: risk,
                        fontWeight: FontWeight.w600)),
              ]),
            ),
            const SizedBox(height: 20),
            _detailSection('Dados Gerais', [
              _detailRow('Empresa', m.empresa),
              _detailRow('Data', m.data),
              _detailRow('Equipamento', m.equipamento),
              _detailRow('Jornada', m.jornada),
            ]),
            const SizedBox(height: 16),
            _detailSection('Horários', [
              _detailRow('Início', m.horaInicio),
              _detailRow('Fim', m.horaFim),
              _detailRow('Tempo Mostragem', m.tempoMostragem),
            ]),
            const SizedBox(height: 16),
            _detailSection('Resultados', [
              _detailRow('NEN Q5', '${m.nenQ5.toStringAsFixed(1)} dB(A)'),
              _detailRow('LAVG Q5', '${m.lavgQ5.toStringAsFixed(1)} dB(A)'),
              _detailRow('NEN Q3', '${m.nenQ3.toStringAsFixed(1)} dB(A)'),
              _detailRow('LAVG Q3', '${m.lavgQ3.toStringAsFixed(1)} dB(A)'),
            ]),
            const SizedBox(height: 16),
            _detailSection('Calibração', [
              _detailRow(
                  'Inicial', '${m.calibInicial.toStringAsFixed(1)} dB(A)'),
              _detailRow('Final', '${m.calibFinal.toStringAsFixed(1)} dB(A)'),
              _detailRow('Desvio', '${m.desvio.toStringAsFixed(1)} dB'),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _detailSection(String title, List<Widget> rows) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      ...rows,
    ]);
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Expanded(
          flex: 2,
          child: Text(label,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
        ),
        Expanded(
          flex: 3,
          child: Text(value,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}

// lib/app/modules/quimica/pages/quimica_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';

// ═══ Design Tokens ═══
class _DT {
  static const Color hdrStart = Color(0xFF7B1FA2);
  static const Color hdrEnd = Color(0xFFAB47BC);
  static const Color bg = Color(0xFFF5F7FA);
  static const Color accent = Color(0xFF7B1FA2);
  static const double cardR = 16;
  static BoxShadow cardShadow = BoxShadow(
    color: Colors.black.withOpacity(.06),
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
}

// ═══ Mock data ═══
class _MockQuimica {
  final String empresa;
  final String funcionario;
  final String setor;
  final String funcao;
  final String agenteQuimico;
  final String cas;
  final double concentracao;
  final double limiteTolerancia;
  final String unidade;
  final String metodologia;
  final String equipamento;
  final String data;
  final String horaInicio;
  final String horaFim;
  final String tempoAmostragem;
  final String tipoAmostra;
  final String meioColeta;
  final String vazao;
  final String status;

  const _MockQuimica({
    required this.empresa,
    required this.funcionario,
    required this.setor,
    required this.funcao,
    required this.agenteQuimico,
    required this.cas,
    required this.concentracao,
    required this.limiteTolerancia,
    required this.unidade,
    required this.metodologia,
    required this.equipamento,
    required this.data,
    required this.horaInicio,
    required this.horaFim,
    required this.tempoAmostragem,
    required this.tipoAmostra,
    required this.meioColeta,
    required this.vazao,
    required this.status,
  });
}

const _mockData = <_MockQuimica>[
  _MockQuimica(
    empresa: 'Indústria Química Nacional',
    funcionario: 'Roberto Almeida Costa',
    setor: 'Laboratório',
    funcao: 'Analista químico',
    agenteQuimico: 'Tolueno',
    cas: '108-88-3',
    concentracao: 42.5,
    limiteTolerancia: 78.0,
    unidade: 'ppm',
    metodologia: 'NIOSH 1501',
    equipamento: 'Bomba SKC-224 • SN-3021',
    data: '04/03/2026',
    horaInicio: '08:00',
    horaFim: '14:30',
    tempoAmostragem: '06:30',
    tipoAmostra: 'Pessoal',
    meioColeta: 'Tubo de carvão ativado',
    vazao: '0,2 L/min',
    status: 'CONCLUIDO',
  ),
  _MockQuimica(
    empresa: 'Indústria Química Nacional',
    funcionario: 'Fernanda Lima Santos',
    setor: 'Envase',
    funcao: 'Operadora de envase',
    agenteQuimico: 'Xileno',
    cas: '1330-20-7',
    concentracao: 56.3,
    limiteTolerancia: 78.0,
    unidade: 'ppm',
    metodologia: 'NIOSH 1501',
    equipamento: 'Bomba SKC-224 • SN-3021',
    data: '04/03/2026',
    horaInicio: '08:30',
    horaFim: '15:00',
    tempoAmostragem: '06:30',
    tipoAmostra: 'Pessoal',
    meioColeta: 'Tubo de carvão ativado',
    vazao: '0,2 L/min',
    status: 'CONCLUIDO',
  ),
  _MockQuimica(
    empresa: 'Metalúrgica São Paulo',
    funcionario: 'Marcos Vinícius Souza',
    setor: 'Soldagem',
    funcao: 'Soldador',
    agenteQuimico: 'Fumos metálicos (Fe)',
    cas: '1309-37-1',
    concentracao: 3.8,
    limiteTolerancia: 5.0,
    unidade: 'mg/m³',
    metodologia: 'NIOSH 7300',
    equipamento: 'Bomba Gilian-5000 • SN-5501',
    data: '05/03/2026',
    horaInicio: '07:30',
    horaFim: '13:45',
    tempoAmostragem: '06:15',
    tipoAmostra: 'Pessoal',
    meioColeta: 'Filtro MCE 0,8 μm',
    vazao: '2,0 L/min',
    status: 'CONCLUIDO',
  ),
  _MockQuimica(
    empresa: 'Metalúrgica São Paulo',
    funcionario: 'Ricardo Pereira Neto',
    setor: 'Pintura',
    funcao: 'Pintor industrial',
    agenteQuimico: 'Hidrocarbonetos aromáticos',
    cas: '—',
    concentracao: 120.0,
    limiteTolerancia: 78.0,
    unidade: 'ppm',
    metodologia: 'NIOSH 1501',
    equipamento: 'Bomba SKC-224 • SN-3022',
    data: '06/03/2026',
    horaInicio: '08:00',
    horaFim: '14:00',
    tempoAmostragem: '06:00',
    tipoAmostra: 'Pessoal',
    meioColeta: 'Tubo de carvão ativado',
    vazao: '0,2 L/min',
    status: 'ABERTO',
  ),
  _MockQuimica(
    empresa: 'Construtora Engenharia Ltda',
    funcionario: 'Antônio Carlos Dias',
    setor: 'Obra civil',
    funcao: 'Pedreiro',
    agenteQuimico: 'Poeira respirável (Sílica)',
    cas: '14808-60-7',
    concentracao: 0.035,
    limiteTolerancia: 0.05,
    unidade: 'mg/m³',
    metodologia: 'NIOSH 7602',
    equipamento: 'Bomba Gilian-5000 • SN-5502',
    data: '06/03/2026',
    horaInicio: '07:00',
    horaFim: '13:30',
    tempoAmostragem: '06:30',
    tipoAmostra: 'Pessoal',
    meioColeta: 'Ciclone + Filtro PVC',
    vazao: '1,7 L/min',
    status: 'ABERTO',
  ),
  _MockQuimica(
    empresa: 'Construtora Engenharia Ltda',
    funcionario: 'Jorge Luís Martins',
    setor: 'Pintura',
    funcao: 'Pintor',
    agenteQuimico: 'Benzeno',
    cas: '71-43-2',
    concentracao: 0.3,
    limiteTolerancia: 1.0,
    unidade: 'ppm',
    metodologia: 'NIOSH 1501',
    equipamento: 'Bomba SKC-224 • SN-3023',
    data: '07/03/2026',
    horaInicio: '08:00',
    horaFim: '14:00',
    tempoAmostragem: '06:00',
    tipoAmostra: 'Pessoal',
    meioColeta: 'Tubo de carvão ativado',
    vazao: '0,2 L/min',
    status: 'ABERTO',
  ),
];

// ═══ Risk helpers ═══
Color _riskColor(double conc, double lt) {
  final pct = conc / lt;
  if (pct <= 0.5) return const Color(0xFF2E7D32);
  if (pct <= 0.8) return const Color(0xFFF9A825);
  if (pct <= 1.0) return const Color(0xFFEF6C00);
  return const Color(0xFFC62828);
}

String _riskLabel(double conc, double lt) {
  final pct = conc / lt;
  if (pct <= 0.5) return 'Aceitável';
  if (pct <= 0.8) return 'Nível de ação';
  if (pct <= 1.0) return 'Próximo ao LT';
  return 'Acima do LT';
}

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

// ═══ Page ═══
class QuimicaPage extends StatefulWidget {
  const QuimicaPage({Key? key}) : super(key: key);
  @override
  State<QuimicaPage> createState() => _QuimicaPageState();
}

class _QuimicaPageState extends State<QuimicaPage> {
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

  List<_MockQuimica> get _filtered {
    var list = _mockData.toList();
    if (_filter != 'TODOS')
      list = list.where((m) => m.status == _filter).toList();
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list
          .where((m) =>
              m.funcionario.toLowerCase().contains(q) ||
              m.empresa.toLowerCase().contains(q) ||
              m.agenteQuimico.toLowerCase().contains(q) ||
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
              SliverToBoxAdapter(child: _buildHeader(concluidos, abertos)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: _buildSearchBar(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: _buildFilters(concluidos, abertos),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Text(
                    '${data.length} ${data.length == 1 ? 'amostra' : 'amostras'}',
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
                          child: _QuimicaCard(m: data[i]),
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
            Row(children: [
              _hdrBtn(Icons.arrow_back_ios_new_rounded, () {
                Navigator.canPop(context)
                    ? Navigator.pop(context)
                    : Modular.to.pushReplacementNamed('/home/');
              }),
              const Spacer(),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.science_rounded,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Medição Química',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.5)),
                      const SizedBox(height: 3),
                      Text('Agentes químicos e exposições',
                          style: TextStyle(
                              color: Colors.white.withOpacity(.85),
                              fontSize: 13)),
                    ]),
              ),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              _counter(Icons.assignment_turned_in_rounded, '$concluidos',
                  'Concluídas'),
              const SizedBox(width: 8),
              _counter(Icons.pending_actions_rounded, '$abertos', 'Em aberto'),
              const SizedBox(width: 8),
              _counter(Icons.science_outlined, '${_mockData.length}', 'Total'),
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
              hintText: 'Buscar agente, funcionário, empresa…',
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
          child: Icon(Icons.science_rounded,
              size: 36, color: _DT.accent.withOpacity(.5)),
        ),
        const SizedBox(height: 20),
        const Text('Nenhuma amostra encontrada',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ═══ Quimica Card ═══
class _QuimicaCard extends StatelessWidget {
  final _MockQuimica m;
  const _QuimicaCard({required this.m});

  @override
  Widget build(BuildContext ctx) {
    final st = _St.from(m.status);
    final risk = _riskColor(m.concentracao, m.limiteTolerancia);
    final riskLbl = _riskLabel(m.concentracao, m.limiteTolerancia);
    final pct = (m.concentracao / m.limiteTolerancia).clamp(0.0, 1.5);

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
            // Risk bar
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
                    // Header row
                    Row(children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _DT.accent.withOpacity(.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.science_rounded,
                            color: _DT.accent, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.agenteQuimico,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -.3),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 2),
                              Text('CAS: ${m.cas}',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600)),
                            ]),
                      ),
                      _statusChip(st),
                    ]),
                    const SizedBox(height: 14),
                    // Concentration bar
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: risk.withOpacity(.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: risk.withOpacity(.2)),
                      ),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Icon(Icons.science_rounded,
                                  color: risk, size: 18),
                              const SizedBox(width: 8),
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Concentração',
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade600)),
                                    Text(_formatConc(m.concentracao, m.unidade),
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            color: risk,
                                            letterSpacing: -.5)),
                                  ]),
                              const Spacer(),
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                        'LT: ${_formatConc(m.limiteTolerancia, m.unidade)}',
                                        style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade600)),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: risk.withOpacity(.12),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(riskLbl,
                                          style: TextStyle(
                                              color: risk,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700)),
                                    ),
                                  ]),
                            ]),
                            const SizedBox(height: 10),
                            // Progress bar (concentration vs LT)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: pct > 1.0 ? 1.0 : pct,
                                backgroundColor: Colors.grey.shade200,
                                color: risk,
                                minHeight: 6,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                                '${(pct * 100).toStringAsFixed(0)}% do limite de tolerância',
                                style: TextStyle(
                                    fontSize: 10, color: Colors.grey.shade500)),
                          ]),
                    ),
                    const SizedBox(height: 12),
                    // Info pills
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      _pill(Icons.person_rounded, m.funcionario),
                      _pill(Icons.business_rounded, m.empresa),
                      _pill(Icons.calendar_today_rounded, m.data),
                      _pill(Icons.biotech_rounded, m.metodologia),
                    ]),
                  ]),
            ),
          ]),
        ),
      ),
    );
  }

  static String _formatConc(double v, String unit) {
    if (v >= 1) return '${v.toStringAsFixed(1)} $unit';
    return '${v.toStringAsFixed(3)} $unit';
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
    final st = _St.from(m.status);
    final risk = _riskColor(m.concentracao, m.limiteTolerancia);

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
            )),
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
                child: const Icon(Icons.science_rounded,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.agenteQuimico,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('CAS: ${m.cas}',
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
                Text('Concentração',
                    style:
                        TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                const SizedBox(height: 4),
                Text(_formatConc(m.concentracao, m.unidade),
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: risk)),
                const SizedBox(height: 4),
                Text('Limite: ${_formatConc(m.limiteTolerancia, m.unidade)}',
                    style:
                        TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                const SizedBox(height: 4),
                Text(_riskLabel(m.concentracao, m.limiteTolerancia),
                    style: TextStyle(
                        fontSize: 13,
                        color: risk,
                        fontWeight: FontWeight.w600)),
              ]),
            ),
            const SizedBox(height: 20),
            _detailSection('Funcionário', [
              _detailRow('Nome', m.funcionario),
              _detailRow('Empresa', m.empresa),
              _detailRow('Setor', m.setor),
              _detailRow('Função', m.funcao),
            ]),
            const SizedBox(height: 16),
            _detailSection('Coleta', [
              _detailRow('Data', m.data),
              _detailRow('Início', m.horaInicio),
              _detailRow('Fim', m.horaFim),
              _detailRow('Tempo amostragem', m.tempoAmostragem),
              _detailRow('Tipo', m.tipoAmostra),
            ]),
            const SizedBox(height: 16),
            _detailSection('Análise', [
              _detailRow('Metodologia', m.metodologia),
              _detailRow('Equipamento', m.equipamento),
              _detailRow('Meio de coleta', m.meioColeta),
              _detailRow('Vazão', m.vazao),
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

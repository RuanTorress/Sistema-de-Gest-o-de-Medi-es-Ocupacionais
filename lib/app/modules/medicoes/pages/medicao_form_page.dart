// lib/app/modules/medicoes/pages/medicao_form_page.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:signature/signature.dart';

import '../stores/medicoes_store.dart';

// ═══ Design Tokens ═══
class _DT {
  static const Color hdrStart = Color(0xFFE65100);
  static const Color hdrEnd = Color(0xFFFF8F00);
  static const Color bg = Color(0xFFF5F7FA);
  static const Color accent = Color(0xFFE65100);
  static const Color success = Color(0xFF2E7D32);
  static const double cardR = 16;
  static BoxShadow cardShadow = BoxShadow(
    color: Colors.black.withOpacity(.06),
    blurRadius: 12,
    offset: const Offset(0, 4),
  );
}

class MedicaoFormPage extends StatefulWidget {
  const MedicaoFormPage({Key? key}) : super(key: key);
  @override
  State<MedicaoFormPage> createState() => _MedicaoFormPageState();
}

class _MedicaoFormPageState extends State<MedicaoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _store = Modular.get<MedicoesStore>();
  final _picker = ImagePicker();
  late final int _empresaId;
  late final int _funcionarioId;
  final _dateFmt = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    final args = Modular.args.data;
    if (args == null || args is! Map<String, dynamic>) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Parâmetros de medição ausentes')));
        Modular.to.pop();
      });
      _empresaId = -1;
      _funcionarioId = -1;
      return;
    }

    _empresaId = args['empresaId'] as int? ?? -1;
    _funcionarioId = args['funcionarioId'] as int? ?? -1;

    _store.resetForm();
    _store.loadEmpresas();
    _store.loadEquipamentos();
    _store.initMedicao(_funcionarioId);
  }

  // ── Pickers ──
  Future<TimeOfDay?> _pickTime(BuildContext ctx, TimeOfDay? initial) =>
      showTimePicker(context: ctx, initialTime: initial ?? TimeOfDay.now());

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _store.dataMedicao ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) _store.dataMedicao = d;
  }

  Future<void> _pickPhoto() async {
    final XFile? file =
        await _picker.pickImage(source: ImageSource.camera, imageQuality: 75);
    if (file != null) {
      final bytes = await File(file.path).readAsBytes();
      _store.setFoto(base64Encode(bytes));
    }
  }

  Future<void> _chooseFromGallery() async {
    final XFile? file =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (file != null) {
      final bytes = await File(file.path).readAsBytes();
      _store.setFoto(base64Encode(bytes));
    }
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));

  // ═══ BUILD ═══
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _DT.bg,
        body: Observer(builder: (_) {
          if (_store.loading) {
            return const Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                CircularProgressIndicator(strokeWidth: 3),
                SizedBox(height: 16),
                Text('Carregando…', style: TextStyle(color: Colors.grey)),
              ]),
            );
          }
          return SafeArea(
            top: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics()),
              slivers: [
                SliverToBoxAdapter(child: _buildHeader()),
                SliverToBoxAdapter(
                  child: Form(
                    key: _formKey,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildIdentificacao(),
                            const SizedBox(height: 16),
                            _buildHorarios(),
                            const SizedBox(height: 16),
                            _buildResultados(),
                            const SizedBox(height: 16),
                            _buildPausa(),
                            const SizedBox(height: 16),
                            _buildJornadaObs(),
                            const SizedBox(height: 16),
                            _buildProtetor(),
                            const SizedBox(height: 16),
                            _buildFoto(),
                            const SizedBox(height: 16),
                            _buildAssinatura(),
                            const SizedBox(height: 16),
                            _buildErrors(),
                            _buildActions(),
                            const SizedBox(height: 32),
                          ]),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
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
              _hdrBtn(Icons.arrow_back_ios_new_rounded,
                  () => Navigator.of(context).pop()),
              const Spacer(),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.assignment_rounded,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _store.currentMedicao == null
                            ? 'Nova Medição'
                            : 'Editar Medição',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -.5),
                      ),
                      const SizedBox(height: 3),
                      Text('Preencha os dados da medição',
                          style: TextStyle(
                              color: Colors.white.withOpacity(.85),
                              fontSize: 13)),
                    ]),
              ),
            ]),
            const SizedBox(height: 16),
            // Stepper
            Row(children: [
              _stepDot('1', 'Empresa', true),
              _stepLine(true),
              _stepDot('2', 'Funcionário', true),
              _stepLine(true),
              _stepDot('3', 'Medição', false, active: true),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _stepDot(String num, String label, bool done, {bool active = false}) {
    final bg = done || active ? Colors.white : Colors.white.withOpacity(.25);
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
                color: done || active
                    ? Colors.white
                    : Colors.white.withOpacity(.6),
                fontSize: 10,
                fontWeight:
                    done || active ? FontWeight.w600 : FontWeight.w400)),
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

  // ═══ Section Card helper ═══
  Widget _section({
    required IconData icon,
    required String title,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_DT.cardR),
        boxShadow: [_DT.cardShadow],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Section header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Text(title,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.3)),
          ]),
        ),
        Divider(height: 1, color: Colors.grey.shade100),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children),
        ),
      ]),
    );
  }

  // ═══ Styled Field ═══
  InputDecoration _fieldDeco(String label, {IconData? icon, String? suffix}) {
    return InputDecoration(
      labelText: label,
      suffixText: suffix,
      prefixIcon: icon != null ? Icon(icon, size: 20) : null,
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
        borderSide: const BorderSide(color: _DT.accent, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  Widget _timeField(String label, TimeOfDay? value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: _fieldDeco(label, icon: Icons.access_time_rounded),
        child: Text(
          value?.format(context) ?? 'Selecione',
          style: TextStyle(
              color: value != null ? Colors.black87 : Colors.grey.shade500),
        ),
      ),
    );
  }

  // ═══ Section: Identificação ═══
  Widget _buildIdentificacao() {
    return _section(
      icon: Icons.fingerprint_rounded,
      title: 'Identificação',
      color: const Color(0xFF1565C0),
      children: [
        DropdownButtonFormField<int>(
          isExpanded: true,
          decoration: _fieldDeco('Empresa', icon: Icons.business_rounded),
          items: _store.empresas
              .map((e) => DropdownMenuItem<int>(
                    value: e['id'] as int,
                    child: Text(e['nome'] as String),
                  ))
              .toList(),
          value: _store.selectedEmpresaId,
          onChanged: (v) {
            if (v != null) _store.selectEmpresa(v);
          },
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<int>(
          isExpanded: true,
          decoration: _fieldDeco('Equipamento', icon: Icons.build_rounded),
          items: _store.equipList
              .map((e) => DropdownMenuItem<int>(
                    value: e['id'] as int,
                    child: Text('${e['tipo']} • ${e['numero_serie']}'),
                  ))
              .toList(),
          value: _store.equipamentoId,
          onChanged: (v) => _store.equipamentoId = v,
          validator: (v) => v == null ? 'Selecione o equipamento' : null,
        ),
        const SizedBox(height: 14),
        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: _fieldDeco('Data', icon: Icons.calendar_today_rounded),
            child: Text(
              _store.dataMedicao != null
                  ? _dateFmt.format(_store.dataMedicao!)
                  : 'Selecione (opcional)',
              style: TextStyle(
                  color: _store.dataMedicao != null
                      ? Colors.black87
                      : Colors.grey.shade500),
            ),
          ),
        ),
      ],
    );
  }

  // ═══ Section: Horários ═══
  Widget _buildHorarios() {
    return _section(
      icon: Icons.schedule_rounded,
      title: 'Horários',
      color: const Color(0xFF00897B),
      children: [
        Row(children: [
          Expanded(
            child: _timeField('Hora Início', _store.horaInicio, () async {
              final t = await _pickTime(context, _store.horaInicio);
              if (t != null) _store.setHoraInicio(t);
            }),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _timeField('Hora Fim', _store.horaFim, () async {
              final t = await _pickTime(context, _store.horaFim);
              if (t != null) _store.setHoraFim(t);
            }),
          ),
        ]),
        const SizedBox(height: 14),
        TextFormField(
          controller: _store.tempoMostragemCtrl,
          decoration: _fieldDeco('Tempo Mostragem',
              icon: Icons.timer_rounded, suffix: '(hh:mm:ss)'),
          readOnly: true,
        ),
      ],
    );
  }

  // ═══ Section: Resultados ═══
  Widget _buildResultados() {
    return _section(
      icon: Icons.bar_chart_rounded,
      title: 'Resultados & Calibração',
      color: const Color(0xFF6A1B9A),
      children: [
        _dualField(
          TextFormField(
              controller: _store.nenQ5Ctrl,
              decoration: _fieldDeco('NEN Q5', suffix: 'dB(A)'),
              keyboardType: TextInputType.number),
          TextFormField(
              controller: _store.lavgQ5Ctrl,
              decoration: _fieldDeco('LAVG Q5', suffix: 'dB(A)'),
              keyboardType: TextInputType.number),
        ),
        const SizedBox(height: 14),
        _dualField(
          TextFormField(
              controller: _store.nenQ3Ctrl,
              decoration: _fieldDeco('NEN Q3', suffix: 'dB(A)'),
              keyboardType: TextInputType.number),
          TextFormField(
              controller: _store.lavgQ3Ctrl,
              decoration: _fieldDeco('LAVG Q3', suffix: 'dB(A)'),
              keyboardType: TextInputType.number),
        ),
        const SizedBox(height: 14),
        _dualField(
          TextFormField(
              controller: _store.calibInicialCtrl,
              decoration: _fieldDeco('Calib. Inicial', suffix: 'dB(A)'),
              keyboardType: TextInputType.number),
          TextFormField(
              controller: _store.calibFinalCtrl,
              decoration: _fieldDeco('Calib. Final', suffix: 'dB(A)'),
              keyboardType: TextInputType.number),
        ),
        const SizedBox(height: 14),
        _dualField(
          _timeField('Hora Calib. Início', _store.horaCalibracaoInicio,
              () async {
            final t = await _pickTime(context, _store.horaCalibracaoInicio);
            if (t != null) _store.setHoraCalibracaoInicio(t);
          }),
          _timeField('Hora Calib. Fim', _store.horaCalibracaoFim, () async {
            final t = await _pickTime(context, _store.horaCalibracaoFim);
            if (t != null) _store.setHoraCalibracaoFim(t);
          }),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _store.desvioCtrl,
          decoration: _fieldDeco('Desvio', icon: Icons.trending_flat_rounded),
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  Widget _dualField(Widget a, Widget b) => Row(children: [
        Expanded(child: a),
        const SizedBox(width: 12),
        Expanded(child: b)
      ]);

  // ═══ Section: Pausa ═══
  Widget _buildPausa() {
    return _section(
      icon: Icons.pause_circle_rounded,
      title: 'Pausa',
      color: const Color(0xFFF9A825),
      children: [
        TextFormField(
          controller: _store.tempoPausaCtrl,
          decoration: _fieldDeco('Tempo Pausa',
              icon: Icons.hourglass_bottom_rounded, suffix: '(hh:mm)'),
          readOnly: true,
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: _timeField('Início Pausa', _store.inicioPausa, () async {
              final t = await _pickTime(context, _store.inicioPausa);
              if (t != null) _store.setInicioPausa(t);
            }),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _timeField('Fim Pausa', _store.finalPausa, () async {
              final t = await _pickTime(context, _store.finalPausa);
              if (t != null) _store.setFinalPausa(t);
            }),
          ),
        ]),
      ],
    );
  }

  // ═══ Section: Jornada & Obs ═══
  Widget _buildJornadaObs() {
    return _section(
      icon: Icons.work_history_rounded,
      title: 'Jornada & Observações',
      color: const Color(0xFF00838F),
      children: [
        TextFormField(
          controller: _store.jornadaCtrl,
          decoration:
              _fieldDeco('Jornada de Trabalho', icon: Icons.work_rounded),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _store.obsCtrl,
          decoration: _fieldDeco('Observações', icon: Icons.notes_rounded),
          maxLines: 3,
        ),
      ],
    );
  }

  // ═══ Section: Protetor ═══
  Widget _buildProtetor() {
    return _section(
      icon: Icons.hearing_rounded,
      title: 'Protetor Auditivo',
      color: const Color(0xFFAD1457),
      children: [
        _dualField(
          TextFormField(
            controller: _store.protetorEquipCtrl,
            decoration: _fieldDeco('Equipamento'),
          ),
          TextFormField(
            controller: _store.protetorCaCtrl,
            decoration: _fieldDeco('CA'),
          ),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _store.protetorFabricanteCtrl,
          decoration: _fieldDeco('Fabricante', icon: Icons.factory_rounded),
        ),
        const SizedBox(height: 14),
        _dualField(
          InkWell(
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _store.protetorValidade ?? DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (d != null) setState(() => _store.protetorValidade = d);
            },
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: _fieldDeco('Validade', icon: Icons.event_rounded),
              child: Text(
                _store.protetorValidade != null
                    ? _dateFmt.format(_store.protetorValidade!)
                    : 'Selecione',
                style: TextStyle(
                    color: _store.protetorValidade != null
                        ? Colors.black87
                        : Colors.grey.shade500),
              ),
            ),
          ),
          DropdownButtonFormField<String>(
            value: _store.protetorSituacao,
            items: const [
              DropdownMenuItem(value: 'Adequado', child: Text('Adequado')),
              DropdownMenuItem(value: 'Inadequado', child: Text('Inadequado')),
              DropdownMenuItem(
                  value: 'Não utiliza', child: Text('Não utiliza')),
            ],
            onChanged: (v) => setState(() => _store.protetorSituacao = v),
            decoration: _fieldDeco('Situação'),
          ),
        ),
      ],
    );
  }

  // ═══ Section: Foto ═══
  Widget _buildFoto() {
    return _section(
      icon: Icons.camera_alt_rounded,
      title: 'Foto do Funcionário',
      color: const Color(0xFF37474F),
      children: [
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: const Color(0xFFF0F2F5),
            borderRadius: BorderRadius.circular(14),
          ),
          clipBehavior: Clip.antiAlias,
          child: _store.foto != null
              ? Image.memory(base64Decode(_store.foto!),
                  fit: BoxFit.cover, width: double.infinity)
              : Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.add_a_photo_rounded,
                      size: 36, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  Text('Nenhuma foto',
                      style:
                          TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                ])),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: _actionBtn(Icons.camera_alt_rounded, 'Câmera', _pickPhoto,
                filled: true),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _actionBtn(
                Icons.photo_library_rounded, 'Galeria', _chooseFromGallery),
          ),
        ]),
      ],
    );
  }

  Widget _actionBtn(IconData icon, String label, VoidCallback onTap,
      {bool filled = false}) {
    if (filled) {
      return FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ═══ Section: Assinatura ═══
  Widget _buildAssinatura() {
    return _section(
      icon: Icons.draw_rounded,
      title: 'Assinatura',
      color: const Color(0xFF4E342E),
      children: [
        Observer(builder: (_) {
          final bytes = _store.assinaturaBytes;
          if (bytes != null) {
            return Column(children: [
              Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F2F5),
                  borderRadius: BorderRadius.circular(14),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.memory(bytes, fit: BoxFit.contain),
              ),
              const SizedBox(height: 8),
              Text('Assinatura capturada',
                  style: TextStyle(
                      color: _DT.success,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
            ]);
          }
          return const SizedBox.shrink();
        }),
        FilledButton.icon(
          onPressed: () async {
            _store.assinaturaCtrl.clear();
            await showDialog(
              context: context,
              builder: (_) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                title: Row(children: [
                  Icon(Icons.draw_rounded, color: _DT.accent, size: 22),
                  const SizedBox(width: 10),
                  const Text('Assine abaixo', style: TextStyle(fontSize: 18)),
                ]),
                content: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.85,
                  height: 200,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Signature(
                      controller: _store.assinaturaCtrl,
                      backgroundColor: const Color(0xFFF0F2F5),
                    ),
                  ),
                ),
                actionsAlignment: MainAxisAlignment.center,
                actions: [
                  OutlinedButton.icon(
                    onPressed: () => _store.assinaturaCtrl.clear(),
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    label: const Text('Limpar'),
                  ),
                  FilledButton.icon(
                    onPressed: () async {
                      await _store.salvarAssinatura();
                      if (!mounted) return;
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Confirmar'),
                  ),
                ],
              ),
            );
          },
          icon: const Icon(Icons.edit_rounded, size: 18),
          label: const Text('Capturar Assinatura'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  // ═══ Errors ═══
  Widget _buildErrors() {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (_store.fieldErrors != null) ...[
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _store.fieldErrors!
                  .map((fe) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(children: [
                          Icon(Icons.warning_amber_rounded,
                              size: 14, color: Colors.red.shade700),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${fe.field}: ${fe.message}',
                              style: TextStyle(
                                  color: Colors.red.shade700, fontSize: 12),
                            ),
                          ),
                        ]),
                      ))
                  .toList()),
        ),
        const SizedBox(height: 12),
      ],
      if (_store.error != null) ...[
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Row(children: [
            Icon(Icons.error_outline_rounded,
                size: 18, color: Colors.red.shade700),
            const SizedBox(width: 8),
            Expanded(
              child: Text(_store.error!,
                  style: TextStyle(color: Colors.red.shade700, fontSize: 13)),
            ),
          ]),
        ),
        const SizedBox(height: 12),
      ],
    ]);
  }

  // ═══ Actions ═══
  Widget _buildActions() {
    return Row(children: [
      Expanded(
        child: OutlinedButton.icon(
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            await _store.submit(_funcionarioId, 'ABERTO');
            if (_store.error == null) {
              await _store.selectEmpresa(_empresaId);
              if (!mounted) return;
              _snack('Medição salva como rascunho');
              Modular.to.pop();
            }
          },
          icon: const Icon(Icons.save_rounded, size: 18),
          label: const Text('Salvar'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        flex: 2,
        child: FilledButton.icon(
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            await _store.submit(_funcionarioId, 'CONCLUIDO');
            if (_store.error == null) {
              await _store.selectEmpresa(_empresaId);
              if (!mounted) return;
              _snack('Medição finalizada com sucesso!');
              Modular.to.pop();
            }
          },
          icon: const Icon(Icons.check_circle_rounded, size: 18),
          label: const Text('Finalizar'),
          style: FilledButton.styleFrom(
            backgroundColor: _DT.success,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    ]);
  }
}

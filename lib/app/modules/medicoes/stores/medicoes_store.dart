import 'dart:convert';
import 'dart:typed_data';
import 'package:englabor_app/app/models/medicao.dart';
import 'package:englabor_app/app/modules/auth/stores/auth_store.dart';
import 'package:englabor_app/app/modules/equipamentos/services/equipamentos_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:mobx/mobx.dart';
import '../../empresas/services/empresas_service.dart';
import '../../funcionarios/services/funcionarios_service.dart';
import '../services/medicoes_service.dart';
import '../../../utils/api_exception.dart';
import 'package:signature/signature.dart';

part 'medicoes_store.g.dart';

class MedicoesStore = _MedicoesStore with _$MedicoesStore;

abstract class _MedicoesStore with Store {
  final EmpresasService _empService;
  final FuncionariosService _funcService;
  final MedicoesService _medService;
  final EquipamentosService _equipService;

  _MedicoesStore(
    this._empService,
    this._funcService,
    this._medService,
    this._equipService,
  );

  // --- listas para dropdowns e filtros ---
  @observable
  ObservableList<Map<String, dynamic>> empresas = ObservableList.of([]);
  @observable
  ObservableList<Map<String, dynamic>> funcionarios = ObservableList.of([]);
  @observable
  List<Map<String, dynamic>> equipList = [];

  @observable
  int? selectedEmpresaId;

  @action
  Future<void> loadEmpresas() async {
    loading = true;
    error = null;
    try {
      final list = await _empService.fetchRaw();
      empresas = ObservableList.of(list);
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
    }
  }

  @action
  Future<void> selectEmpresa(int id) async {
    selectedEmpresaId = id;
    loading = true;
    error = null;
    try {
      final list = await _funcService.fetchByEmpresa(id);
      funcionarios = ObservableList.of(list);
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
    }
  }

  // --- estado geral ---
  @observable
  bool loading = false;
  @observable
  String? error;
  @observable
  List<FieldError>? fieldErrors;
  @observable
  Medicao? currentMedicao;

  // --- campos do formulário ---
  @observable
  int? equipamentoId;
  @observable
  DateTime? dataMedicao;
  @observable
  TimeOfDay? horaInicio;
  @observable
  TimeOfDay? horaFim;
  @observable
  TimeOfDay? horaCalibracaoInicio;
  @observable
  TimeOfDay? horaCalibracaoFim;

  @observable
  TextEditingController tempoMostragemCtrl = TextEditingController();
  @observable
  TextEditingController nenQ5Ctrl = TextEditingController();
  @observable
  TextEditingController lavgQ5Ctrl = TextEditingController();
  @observable
  TextEditingController nenQ3Ctrl = TextEditingController();
  @observable
  TextEditingController lavgQ3Ctrl = TextEditingController();
  @observable
  TextEditingController calibInicialCtrl = TextEditingController();
  @observable
  TextEditingController calibFinalCtrl = TextEditingController();
  @observable
  TextEditingController desvioCtrl = TextEditingController();
  @observable
  TextEditingController tempoPausaCtrl = TextEditingController();
  @observable
  TextEditingController jornadaCtrl = TextEditingController();
  @observable
  TextEditingController obsCtrl = TextEditingController();

  @observable
  TimeOfDay? inicioPausa;
  @observable
  TimeOfDay? finalPausa;

  // --- Protetor Auditivo (NOVO) ---
  @observable
  TextEditingController protetorEquipCtrl = TextEditingController();
  @observable
  TextEditingController protetorCaCtrl = TextEditingController();
  @observable
  TextEditingController protetorFabricanteCtrl = TextEditingController();
  @observable
  DateTime? protetorValidade;
  @observable
  String? protetorSituacao;

  // --- foto/assinatura ---
  @observable
  String? foto; // base64
  @observable
  Uint8List? assinaturaBytes;

  final SignatureController assinaturaCtrl = SignatureController(
    penStrokeWidth: 2,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  @action
  Future<void> salvarAssinatura() async {
    if (assinaturaCtrl.isNotEmpty) {
      final img = await assinaturaCtrl.toPngBytes();
      if (img != null) assinaturaBytes = img;
    }
  }

  @action
  void setFoto(String b64) => foto = b64;

  // --- equipamentos ---
  @action
  Future<void> loadEquipamentos() async {
    loading = true;
    error = null;
    try {
      final list = await _equipService.list();
      equipList = list;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
    }
  }

  // --- inicialização/edição ---
  @action
  Future<void> initMedicao(int funcId) async {
    loading = true;
    error = null;
    try {
      final meds = await _medService.listByFuncionario(funcId);
      if (meds.isNotEmpty) {
        currentMedicao = Medicao.fromJson(meds.first);

        equipamentoId        = currentMedicao!.equipamentoId;
        dataMedicao          = currentMedicao!.dataMedicao;
        horaInicio           = _parseTime(currentMedicao!.horaInicio);
        horaFim              = _parseTime(currentMedicao!.horaFim);
        horaCalibracaoInicio = _parseTime(currentMedicao!.horaCalibracaoInicio);
        horaCalibracaoFim    = _parseTime(currentMedicao!.horaCalibracaoFim);

        tempoMostragemCtrl.text = currentMedicao!.tempoMostragem ?? '';
        nenQ5Ctrl.text          = currentMedicao!.nenQ5?.toString() ?? '';
        lavgQ5Ctrl.text         = currentMedicao!.lavgQ5?.toString() ?? '';
        nenQ3Ctrl.text          = currentMedicao!.nenQ3?.toString() ?? '';
        lavgQ3Ctrl.text         = currentMedicao!.lavgQ3?.toString() ?? '';
        calibInicialCtrl.text   = currentMedicao!.calibracaoInicial?.toString() ?? '';
        calibFinalCtrl.text     = currentMedicao!.calibracaoFinal?.toString() ?? '';
        desvioCtrl.text         = currentMedicao!.desvio?.toString() ?? '';

        tempoPausaCtrl.text     = currentMedicao!.tempoPausa ?? '';
        inicioPausa             = _parseTime(currentMedicao!.inicioPausa);
        finalPausa              = _parseTime(currentMedicao!.finalPausa);

        jornadaCtrl.text        = currentMedicao!.jornadaTrabalho ?? '';
        obsCtrl.text            = currentMedicao!.observacao ?? '';

        // Protetor (se vier do back; se não vier, fica vazio)
        protetorEquipCtrl.text      = currentMedicao!.protetorEquipamento ?? '';
        protetorCaCtrl.text         = currentMedicao!.protetorCa ?? '';
        protetorFabricanteCtrl.text = currentMedicao!.protetorFabricante ?? '';
        protetorValidade            = currentMedicao!.protetorValidade;
        protetorSituacao            = currentMedicao!.protetorSituacao;

        foto = currentMedicao!.foto_base64;

        // recalcula se necessário
        _updateTempoPausa();
        _updateTempoMostragem();
      } else {
        currentMedicao = null;
      }
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
    }
  }

  // ===== Helpers de parsing =====
  TimeOfDay? _parseTime(String? s) {
    if (s == null) return null;
    final parts = s.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    return TimeOfDay(hour: h, minute: m);
  }

  String? _formatTime(TimeOfDay? t) {
    if (t == null) return null;
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m:00';
  }

  /// Aceita "87,5", "87.5", "1.234,56", "1,234.56" etc.
  double? _parseFlexibleDouble(String? raw) {
    if (raw == null) return null;
    var t = raw.trim();
    if (t.isEmpty) return null;

    // mantém dígitos, vírgula, ponto e sinal
    t = t.replaceAll(RegExp(r'[^\d,.\-]'), '');

    final lastComma = t.lastIndexOf(',');
    final lastDot   = t.lastIndexOf('.');

    if (lastComma != -1 && lastDot != -1) {
      // há os dois -> o ÚLTIMO é o separador decimal
      if (lastComma > lastDot) {
        // vírgula = decimal; remove pontos (milhar) e troca vírgula por ponto
        t = t.replaceAll('.', '');
        t = t.replaceAll(',', '.');
      } else {
        // ponto = decimal; remove vírgulas (milhar)
        t = t.replaceAll(',', '');
      }
    } else if (lastComma != -1) {
      // só vírgula -> vira ponto
      t = t.replaceAll(',', '.');
    } else {
      // só ponto -> ok
    }

    return double.tryParse(t);
  }

  String _formatDuration(Duration d, {bool includeSeconds = true}) {
    int seconds = d.inSeconds;
    if (seconds < 0) seconds = 0;

    final h = (seconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((seconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return includeSeconds ? '$h:$m:$s' : '$h:$m';
  }

  Duration _diff(TimeOfDay a, TimeOfDay b) {
    int ma = a.hour * 60 + a.minute;
    int mb = b.hour * 60 + b.minute;
    int diff = mb - ma;
    if (diff < 0) diff += 24 * 60; // cruza meia-noite (fallback)
    return Duration(minutes: diff);
  }

  // setters para horários (atualizam tempos derivados)
  @action
  void setHoraInicio(TimeOfDay t) {
    horaInicio = t;
    _updateTempoMostragem();
  }

  @action
  void setHoraFim(TimeOfDay t) {
    horaFim = t;
    _updateTempoMostragem();
  }

  @action
  void setInicioPausa(TimeOfDay t) {
    inicioPausa = t;
    _updateTempoPausa();
    _updateTempoMostragem();
  }

  @action
  void setFinalPausa(TimeOfDay t) {
    finalPausa = t;
    _updateTempoPausa();
    _updateTempoMostragem();
  }

  @action
  void setHoraCalibracaoInicio(TimeOfDay t) => horaCalibracaoInicio = t;

  @action
  void setHoraCalibracaoFim(TimeOfDay t) => horaCalibracaoFim = t;

  // cálculo de pausa e mostragem
  void _updateTempoPausa() {
    if (inicioPausa != null && finalPausa != null) {
      final d = _diff(inicioPausa!, finalPausa!);
      tempoPausaCtrl.text = _formatDuration(d, includeSeconds: false);
    } else {
      tempoPausaCtrl.text = '';
    }
  }

  void _updateTempoMostragem() {
    if (horaInicio != null && horaFim != null) {
      var total = _diff(horaInicio!, horaFim!);
      if (inicioPausa != null && finalPausa != null) {
        total -= _diff(inicioPausa!, finalPausa!);
      }
      tempoMostragemCtrl.text = _formatDuration(total, includeSeconds: true);
    } else {
      tempoMostragemCtrl.text = '';
    }
  }

  // --- submete criação/atualização ---
  @action
  Future<void> submit(int funcId, String status) async {
    loading = true;
    error = null;
    fieldErrors = null;

    final dto = Medicao(
      id: currentMedicao?.id,
      funcionarioId: funcId,
      equipamentoId: equipamentoId,
      avaliadorId: 12,
      status: status,
      dataMedicao: dataMedicao,
      horaInicio: _formatTime(horaInicio),
      horaFim: _formatTime(horaFim),
      tempoMostragem: tempoMostragemCtrl.text.isNotEmpty ? tempoMostragemCtrl.text : null,
      tempoPausa: tempoPausaCtrl.text.isNotEmpty ? tempoPausaCtrl.text : null,
      jornadaTrabalho: jornadaCtrl.text.isNotEmpty ? jornadaCtrl.text : null,

      // ======= aqui usamos o parser flexível =======
      nenQ5:            nenQ5Ctrl.text.isNotEmpty ? _parseFlexibleDouble(nenQ5Ctrl.text) : null,
      lavgQ5:           lavgQ5Ctrl.text.isNotEmpty ? _parseFlexibleDouble(lavgQ5Ctrl.text) : null,
      nenQ3:            nenQ3Ctrl.text.isNotEmpty ? _parseFlexibleDouble(nenQ3Ctrl.text) : null,
      lavgQ3:           lavgQ3Ctrl.text.isNotEmpty ? _parseFlexibleDouble(lavgQ3Ctrl.text) : null,
      calibracaoInicial:calibInicialCtrl.text.isNotEmpty ? _parseFlexibleDouble(calibInicialCtrl.text) : null,
      calibracaoFinal:  calibFinalCtrl.text.isNotEmpty ? _parseFlexibleDouble(calibFinalCtrl.text)   : null,
      desvio:           desvioCtrl.text.isNotEmpty ? _parseFlexibleDouble(desvioCtrl.text)           : null,
      // =============================================

      horaCalibracaoInicio: _formatTime(horaCalibracaoInicio),
      horaCalibracaoFim:    _formatTime(horaCalibracaoFim),
      inicioPausa: _formatTime(inicioPausa),
      finalPausa:  _formatTime(finalPausa),
      observacao:  obsCtrl.text.isNotEmpty ? obsCtrl.text : null,
      foto_base64: foto,
      assinaturaBase64: assinaturaBytes != null ? base64Encode(assinaturaBytes!) : null,

      // Protetor (opcionais; back tratará compat)
      protetorEquipamento:   protetorEquipCtrl.text.isNotEmpty ? protetorEquipCtrl.text : null,
      protetorCa:            protetorCaCtrl.text.isNotEmpty ? protetorCaCtrl.text : null,
      protetorFabricante:    protetorFabricanteCtrl.text.isNotEmpty ? protetorFabricanteCtrl.text : null,
      protetorValidade:      protetorValidade,
      protetorSituacao:      protetorSituacao,
    ).toJson();

    try {
      if (currentMedicao == null) {
        await _medService.create(dto);
      } else {
        await _medService.update(currentMedicao!.id!, dto);
      }
      if (selectedEmpresaId != null) {
        await selectEmpresa(selectedEmpresaId!);
      }
    } on ApiException catch (e) {
      error = e.message;
      fieldErrors = e.errors;
    } catch (_) {
      error = 'Erro inesperado. Tente novamente.';
    } finally {
      loading = false;
    }
  }

  @action
  void resetForm() {
    // dispose antigos
    for (final ctrl in [
      tempoMostragemCtrl,
      nenQ5Ctrl,
      lavgQ5Ctrl,
      nenQ3Ctrl,
      lavgQ3Ctrl,
      calibInicialCtrl,
      calibFinalCtrl,
      desvioCtrl,
      tempoPausaCtrl,
      jornadaCtrl,
      obsCtrl,
      protetorEquipCtrl,
      protetorCaCtrl,
      protetorFabricanteCtrl,
    ]) {
      ctrl.dispose();
    }

    // recria
    tempoMostragemCtrl     = TextEditingController();
    nenQ5Ctrl              = TextEditingController();
    lavgQ5Ctrl             = TextEditingController();
    nenQ3Ctrl              = TextEditingController();
    lavgQ3Ctrl             = TextEditingController();
    calibInicialCtrl       = TextEditingController();
    calibFinalCtrl         = TextEditingController();
    desvioCtrl             = TextEditingController();
    tempoPausaCtrl         = TextEditingController();
    jornadaCtrl            = TextEditingController();
    obsCtrl                = TextEditingController();

    protetorEquipCtrl      = TextEditingController();
    protetorCaCtrl         = TextEditingController();
    protetorFabricanteCtrl = TextEditingController();
    protetorValidade       = null;
    protetorSituacao       = null;

    assinaturaCtrl.clear();
    assinaturaBytes        = null;

    equipamentoId           = null;
    dataMedicao             = null;
    horaInicio              = null;
    horaFim                 = null;
    inicioPausa             = null;
    finalPausa              = null;
    horaCalibracaoInicio    = null;
    horaCalibracaoFim       = null;
    foto                    = null;
    currentMedicao          = null;
    fieldErrors             = null;
    error                   = null;
  }

  void disposeForm() {
    tempoMostragemCtrl.dispose();
    nenQ5Ctrl.dispose();
    lavgQ5Ctrl.dispose();
    nenQ3Ctrl.dispose();
    lavgQ3Ctrl.dispose();
    calibInicialCtrl.dispose();
    calibFinalCtrl.dispose();
    desvioCtrl.dispose();
    tempoPausaCtrl.dispose();
    jornadaCtrl.dispose();
    obsCtrl.dispose();

    protetorEquipCtrl.dispose();
    protetorCaCtrl.dispose();
    protetorFabricanteCtrl.dispose();
  }
}
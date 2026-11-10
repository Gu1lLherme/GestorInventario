import 'package:flutter/foundation.dart';
import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InventarioRepository {
  InventarioRepository(this._client);

  final SupabaseClient _client;
  final ValueNotifier<int> dataRevision = ValueNotifier(0);

  void _notifyDataChanged() => dataRevision.value++;

  User? get currentUser => _client.auth.currentUser;
  Session? get currentSession => _client.auth.currentSession;
  Stream<AuthState> get authChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signIn(String email, String password) =>
      _client.auth.signInWithPassword(email: email, password: password);

  Future<AuthResponse> signUp(String email, String password, String nome) =>
      _client.auth.signUp(
        email: email,
        password: password,
        data: {'display_name': nome.trim()},
      );

  Future<void> signOut() => _client.auth.signOut();

  Future<List<Inventario>> listarInventarios() async {
    final rows = await _client
        .from('inventarios')
        .select()
        .order('nome_falecido');
    return rows.map(Inventario.fromJson).toList();
  }

  Future<bool> temPlanoPremium() async {
    final result = await _client.rpc('tem_plano_premium');
    return result == true;
  }

  Future<Inventario> criarInventario(Map<String, dynamic> values) async {
    final userId = currentUser?.id;
    if (userId == null) throw const AuthException('Sessão expirada.');
    final row = await _client
        .from('inventarios')
        .insert({...values, 'inventariante_id': userId})
        .select()
        .single();
    _notifyDataChanged();
    return Inventario.fromJson(row);
  }

  Future<void> atualizarInventario(
    String id,
    Map<String, dynamic> values,
  ) async {
    await _client.from('inventarios').update(values).eq('id', id);
    _notifyDataChanged();
  }

  Future<void> excluirInventario(String id) async {
    await _client.from('inventarios').delete().eq('id', id);
    _notifyDataChanged();
  }

  Future<ResumoInventario> obterResumo(String id) async {
    final row = await _client
        .from('vw_resumo_inventario')
        .select()
        .eq('inventario_id', id)
        .single();
    return ResumoInventario.fromJson(row);
  }

  Future<DashboardInventario> obterDashboard(String inventarioId) async {
    final result = await _client.rpc(
      'obter_dashboard_inventario',
      params: {'p_inventario_id': inventarioId},
    );
    if (result is! Map) {
      throw const FormatException('Dashboard inválido.');
    }
    return DashboardInventario.fromJson(Map<String, dynamic>.from(result));
  }

  Future<void> selecionarBemContabil(String inventarioId, String bemId) async {
    await _client.rpc(
      'selecionar_bem_contabil',
      params: {'p_inventario_id': inventarioId, 'p_bem_id': bemId},
    );
    _notifyDataChanged();
  }

  Future<void> registrarInteresseUpgrade(String funcionalidade) async {
    await _client.rpc(
      'registrar_interesse_upgrade',
      params: {'p_funcionalidade': funcionalidade},
    );
  }

  Future<List<Bem>> listarBens(String inventarioId) async {
    final rows = await _client
        .from('bens')
        .select()
        .eq('inventario_id', inventarioId)
        .order('descricao');
    return rows.map(Bem.fromJson).toList();
  }

  Future<Bem> obterBem(String id) async =>
      Bem.fromJson(await _client.from('bens').select().eq('id', id).single());

  Future<Bem> criarBem(Map<String, dynamic> values) async {
    final item = Bem.fromJson(
      await _client.from('bens').insert(values).select().single(),
    );
    _notifyDataChanged();
    return item;
  }

  Future<void> atualizarBem(String id, Map<String, dynamic> values) async {
    await _client.from('bens').update(values).eq('id', id);
    _notifyDataChanged();
  }

  Future<void> excluirBem(String id) async {
    await _client.from('bens').delete().eq('id', id);
    _notifyDataChanged();
  }

  Future<List<Herdeiro>> listarHerdeiros(String inventarioId) async {
    final rows = await _client
        .from('herdeiros')
        .select()
        .eq('inventario_id', inventarioId)
        .order('nome');
    return rows.map(Herdeiro.fromJson).toList();
  }

  Future<Herdeiro> criarHerdeiro(Map<String, dynamic> values) async {
    final item = Herdeiro.fromJson(
      await _client.from('herdeiros').insert(values).select().single(),
    );
    _notifyDataChanged();
    return item;
  }

  Future<void> atualizarHerdeiro(String id, Map<String, dynamic> values) async {
    await _client.from('herdeiros').update(values).eq('id', id);
    _notifyDataChanged();
  }

  Future<void> excluirHerdeiro(String id) async {
    await _client.from('herdeiros').delete().eq('id', id);
    _notifyDataChanged();
  }

  Future<List<Transacao>> listarTransacoes(
    String inventarioId, {
    String? bemId,
  }) async {
    var query = _client
        .from('transacoes')
        .select()
        .eq('inventario_id', inventarioId);
    if (bemId != null) query = query.eq('bem_id', bemId);
    final rows = await query.order('data_transacao', ascending: false);
    return rows.map(Transacao.fromJson).toList();
  }

  Future<Transacao> criarTransacao(Map<String, dynamic> values) async {
    final item = Transacao.fromJson(
      await _client.from('transacoes').insert(values).select().single(),
    );
    _notifyDataChanged();
    return item;
  }

  Future<void> atualizarTransacao(
    String id,
    Map<String, dynamic> values,
  ) async {
    await _client.from('transacoes').update(values).eq('id', id);
    _notifyDataChanged();
  }

  Future<void> excluirTransacao(String id) async {
    await _client.from('transacoes').delete().eq('id', id);
    _notifyDataChanged();
  }

  Future<PainelAuditoria> obterPainelHerdeiro(String token) async {
    final result = await _client.rpc(
      'obter_painel_herdeiro',
      params: {'p_token': token},
    );
    if (result is! Map) throw const FormatException('Painel inválido.');
    return PainelAuditoria.fromJson(Map<String, dynamic>.from(result));
  }
}

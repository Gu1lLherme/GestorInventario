import 'package:gestor_inventario_domain/gestor_inventario_domain.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InventarioRepository {
  InventarioRepository(this._client);

  final SupabaseClient _client;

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

  Future<Inventario> criarInventario(Map<String, dynamic> values) async {
    final userId = currentUser?.id;
    if (userId == null) throw const AuthException('Sessão expirada.');
    final row = await _client
        .from('inventarios')
        .insert({...values, 'inventariante_id': userId})
        .select()
        .single();
    return Inventario.fromJson(row);
  }

  Future<void> atualizarInventario(String id, Map<String, dynamic> values) =>
      _client.from('inventarios').update(values).eq('id', id);

  Future<void> excluirInventario(String id) =>
      _client.from('inventarios').delete().eq('id', id);

  Future<ResumoInventario> obterResumo(String id) async {
    final row = await _client
        .from('vw_resumo_inventario')
        .select()
        .eq('inventario_id', id)
        .single();
    return ResumoInventario.fromJson(row);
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

  Future<Bem> criarBem(Map<String, dynamic> values) async =>
      Bem.fromJson(await _client.from('bens').insert(values).select().single());

  Future<void> atualizarBem(String id, Map<String, dynamic> values) =>
      _client.from('bens').update(values).eq('id', id);

  Future<void> excluirBem(String id) =>
      _client.from('bens').delete().eq('id', id);

  Future<List<Herdeiro>> listarHerdeiros(String inventarioId) async {
    final rows = await _client
        .from('herdeiros')
        .select()
        .eq('inventario_id', inventarioId)
        .order('nome');
    return rows.map(Herdeiro.fromJson).toList();
  }

  Future<Herdeiro> criarHerdeiro(Map<String, dynamic> values) async =>
      Herdeiro.fromJson(
        await _client.from('herdeiros').insert(values).select().single(),
      );

  Future<void> atualizarHerdeiro(String id, Map<String, dynamic> values) =>
      _client.from('herdeiros').update(values).eq('id', id);

  Future<void> excluirHerdeiro(String id) =>
      _client.from('herdeiros').delete().eq('id', id);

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

  Future<Transacao> criarTransacao(Map<String, dynamic> values) async =>
      Transacao.fromJson(
        await _client.from('transacoes').insert(values).select().single(),
      );

  Future<void> atualizarTransacao(String id, Map<String, dynamic> values) =>
      _client.from('transacoes').update(values).eq('id', id);

  Future<void> excluirTransacao(String id) =>
      _client.from('transacoes').delete().eq('id', id);

  Future<PainelAuditoria> obterPainelHerdeiro(String token) async {
    final result = await _client.rpc(
      'obter_painel_herdeiro',
      params: {'p_token': token},
    );
    if (result is! Map) throw const FormatException('Painel inválido.');
    return PainelAuditoria.fromJson(Map<String, dynamic>.from(result));
  }
}

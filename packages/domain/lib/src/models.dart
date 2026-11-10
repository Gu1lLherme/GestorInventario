double _number(dynamic value) => value is num
    ? value.toDouble()
    : double.tryParse(value?.toString() ?? '') ?? 0;

DateTime? _date(dynamic value) =>
    value == null ? null : DateTime.tryParse(value.toString());

class Inventario {
  const Inventario({
    required this.id,
    required this.nomeFalecido,
    required this.cpfFalecido,
    required this.dataObito,
    required this.regimeBens,
    required this.statusPagamento,
    required this.onboardingConcluido,
    this.inventarianteId,
    this.tokenAuditoria,
    this.observacoes,
    this.bemContabilFreemiumId,
  });

  final String id;
  final String? inventarianteId;
  final String nomeFalecido;
  final String cpfFalecido;
  final DateTime dataObito;
  final String regimeBens;
  final String? tokenAuditoria;
  final bool statusPagamento;
  final bool onboardingConcluido;
  final String? observacoes;
  final String? bemContabilFreemiumId;

  factory Inventario.fromJson(Map<String, dynamic> json) => Inventario(
    id: json['id'].toString(),
    inventarianteId: json['inventariante_id']?.toString(),
    nomeFalecido: json['nome_falecido']?.toString() ?? '',
    cpfFalecido: json['cpf_falecido']?.toString() ?? '',
    dataObito: _date(json['data_obito']) ?? DateTime.now(),
    regimeBens: json['regime_bens']?.toString() ?? 'comunhao_parcial',
    tokenAuditoria: json['token_auditoria']?.toString(),
    statusPagamento: json['status_pagamento'] as bool? ?? false,
    onboardingConcluido: json['onboarding_concluido'] as bool? ?? false,
    observacoes: json['observacoes']?.toString(),
    bemContabilFreemiumId: json['bem_contabil_freemium_id']?.toString(),
  );

  Map<String, dynamic> toJson() => {
    if (inventarianteId != null) 'inventariante_id': inventarianteId,
    'nome_falecido': nomeFalecido,
    'cpf_falecido': cpfFalecido,
    'data_obito': dataObito.toIso8601String().split('T').first,
    'regime_bens': regimeBens,
    'onboarding_concluido': onboardingConcluido,
    'observacoes': observacoes,
    'bem_contabil_freemium_id': bemContabilFreemiumId,
  };
}

class Herdeiro {
  const Herdeiro({
    required this.id,
    required this.inventarioId,
    required this.nome,
    required this.parentesco,
    required this.papelEspolio,
    required this.percentualPartilha,
    this.cpf,
    this.telefone,
    this.email,
  });

  final String id;
  final String inventarioId;
  final String nome;
  final String? cpf;
  final String parentesco;
  final String papelEspolio;
  final double percentualPartilha;
  final String? telefone;
  final String? email;

  factory Herdeiro.fromJson(Map<String, dynamic> json) => Herdeiro(
    id: json['id'].toString(),
    inventarioId: json['inventario_id'].toString(),
    nome: json['nome']?.toString() ?? '',
    cpf: json['cpf']?.toString(),
    parentesco: json['parentesco']?.toString() ?? 'outro',
    papelEspolio: json['papel_espolio']?.toString() ?? 'herdeiro',
    percentualPartilha: _number(json['percentual_partilha']),
    telefone: json['telefone']?.toString(),
    email: json['email']?.toString(),
  );

  Map<String, dynamic> toJson() => {
    'inventario_id': inventarioId,
    'nome': nome,
    'cpf': cpf,
    'parentesco': parentesco,
    'papel_espolio': papelEspolio,
    'percentual_partilha': percentualPartilha,
    'telefone': telefone,
    'email': email,
  };
}

class Bem {
  const Bem({
    required this.id,
    required this.inventarioId,
    required this.natureza,
    required this.tipo,
    required this.descricao,
    required this.valor,
    this.identificacao,
    this.documentoUrl,
    this.observacoes,
    this.cep,
    this.logradouro,
    this.numero,
    this.complemento,
    this.bairro,
    this.cidade,
    this.uf,
  });

  final String id;
  final String inventarioId;
  final String natureza;
  final String tipo;
  final String descricao;
  final String? identificacao;
  final double valor;
  final String? documentoUrl;
  final String? observacoes;
  final String? cep;
  final String? logradouro;
  final String? numero;
  final String? complemento;
  final String? bairro;
  final String? cidade;
  final String? uf;

  factory Bem.fromJson(Map<String, dynamic> json) => Bem(
    id: json['id'].toString(),
    inventarioId: json['inventario_id'].toString(),
    natureza: json['natureza']?.toString() ?? 'ativo',
    tipo: json['tipo']?.toString() ?? 'outros',
    descricao: json['descricao']?.toString() ?? '',
    identificacao: json['identificacao']?.toString(),
    valor: _number(json['valor']),
    documentoUrl: json['documento_url']?.toString(),
    observacoes: json['observacoes']?.toString(),
    cep: json['cep']?.toString(),
    logradouro: json['logradouro']?.toString(),
    numero: json['numero']?.toString(),
    complemento: json['complemento']?.toString(),
    bairro: json['bairro']?.toString(),
    cidade: json['cidade']?.toString(),
    uf: json['uf']?.toString(),
  );

  Map<String, dynamic> toJson() => {
    'inventario_id': inventarioId,
    'natureza': natureza,
    'tipo': tipo,
    'descricao': descricao,
    'identificacao': identificacao,
    'valor': valor,
    'documento_url': documentoUrl,
    'observacoes': observacoes,
    'cep': cep,
    'logradouro': logradouro,
    'numero': numero,
    'complemento': complemento,
    'bairro': bairro,
    'cidade': cidade,
    'uf': uf,
  };
}

class Transacao {
  const Transacao({
    required this.id,
    required this.inventarioId,
    required this.tipo,
    required this.categoria,
    required this.titulo,
    required this.valor,
    required this.dataTransacao,
    this.bemId,
    this.comprovanteUrl,
  });

  final String id;
  final String inventarioId;
  final String? bemId;
  final String tipo;
  final String categoria;
  final String titulo;
  final double valor;
  final DateTime dataTransacao;
  final String? comprovanteUrl;

  factory Transacao.fromJson(Map<String, dynamic> json) => Transacao(
    id: json['id'].toString(),
    inventarioId: json['inventario_id'].toString(),
    bemId: json['bem_id']?.toString(),
    tipo: json['tipo']?.toString() ?? 'receita',
    categoria: json['categoria']?.toString() ?? 'outros',
    titulo: json['titulo']?.toString() ?? '',
    valor: _number(json['valor']),
    dataTransacao: _date(json['data_transacao']) ?? DateTime.now(),
    comprovanteUrl: json['comprovante_url']?.toString(),
  );

  Map<String, dynamic> toJson() => {
    'inventario_id': inventarioId,
    'bem_id': bemId,
    'tipo': tipo,
    'categoria': categoria,
    'titulo': titulo,
    'valor': valor,
    'data_transacao': dataTransacao.toIso8601String().split('T').first,
    'comprovante_url': comprovanteUrl,
  };
}

class ResumoInventario {
  const ResumoInventario({
    required this.inventarioId,
    required this.nomeFalecido,
    required this.totalBens,
    required this.totalDividas,
    required this.patrimonioLiquido,
    required this.entradasMesAtual,
    required this.saidasMesAtual,
    required this.saldoCaixaTotal,
    this.tokenAuditoria,
  });

  final String inventarioId;
  final String nomeFalecido;
  final String? tokenAuditoria;
  final double totalBens;
  final double totalDividas;
  final double patrimonioLiquido;
  final double entradasMesAtual;
  final double saidasMesAtual;
  final double saldoCaixaTotal;

  factory ResumoInventario.fromJson(Map<String, dynamic> json) =>
      ResumoInventario(
        inventarioId: (json['inventario_id'] ?? json['id']).toString(),
        nomeFalecido: json['nome_falecido']?.toString() ?? '',
        tokenAuditoria: json['token_auditoria']?.toString(),
        totalBens: _number(json['total_bens']),
        totalDividas: _number(json['total_dividas']),
        patrimonioLiquido: _number(json['patrimonio_liquido']),
        entradasMesAtual: _number(json['entradas_mes_atual']),
        saidasMesAtual: _number(json['saidas_mes_atual']),
        saldoCaixaTotal: _number(json['saldo_caixa_total']),
      );
}

class PainelAuditoria {
  const PainelAuditoria({
    required this.resumo,
    required this.herdeiros,
    required this.bens,
    required this.transacoes,
  });

  final ResumoInventario resumo;
  final List<Herdeiro> herdeiros;
  final List<Bem> bens;
  final List<Transacao> transacoes;

  factory PainelAuditoria.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> list(String key) =>
        ((json[key] as List<dynamic>?) ?? const [])
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
    return PainelAuditoria(
      resumo: ResumoInventario.fromJson(
        Map<String, dynamic>.from(json['resumo'] as Map),
      ),
      herdeiros: list('herdeiros').map(Herdeiro.fromJson).toList(),
      bens: list('bens').map(Bem.fromJson).toList(),
      transacoes: list('transacoes').map(Transacao.fromJson).toList(),
    );
  }
}

class AcessoPlano {
  const AcessoPlano({
    required this.premium,
    required this.entradasUsadas,
    required this.saidasUsadas,
    required this.limitePorTipo,
    this.bemContabilFreemiumId,
  });

  final bool premium;
  final String? bemContabilFreemiumId;
  final int entradasUsadas;
  final int saidasUsadas;
  final int limitePorTipo;

  bool get possuiBemSelecionado => bemContabilFreemiumId != null;
  bool get podeAdicionarEntrada => premium || entradasUsadas < limitePorTipo;
  bool get podeAdicionarSaida => premium || saidasUsadas < limitePorTipo;

  factory AcessoPlano.fromJson(Map<String, dynamic> json) => AcessoPlano(
    premium: json['premium'] as bool? ?? false,
    bemContabilFreemiumId: json['bem_contabil_freemium_id']?.toString(),
    entradasUsadas: (json['entradas_usadas'] as num?)?.toInt() ?? 0,
    saidasUsadas: (json['saidas_usadas'] as num?)?.toInt() ?? 0,
    limitePorTipo: (json['limite_por_tipo'] as num?)?.toInt() ?? 5,
  );
}

class DashboardInventario {
  const DashboardInventario({
    required this.resumo,
    required this.bens,
    required this.transacoes,
    required this.acesso,
  });

  final ResumoInventario resumo;
  final List<Bem> bens;
  final List<Transacao> transacoes;
  final AcessoPlano acesso;

  factory DashboardInventario.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> list(String key) =>
        ((json[key] as List<dynamic>?) ?? const [])
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
    return DashboardInventario(
      resumo: ResumoInventario.fromJson(
        Map<String, dynamic>.from(json['resumo'] as Map),
      ),
      bens: list('bens').map(Bem.fromJson).toList(),
      transacoes: list('transacoes').map(Transacao.fromJson).toList(),
      acesso: AcessoPlano.fromJson(
        Map<String, dynamic>.from(json['acesso'] as Map),
      ),
    );
  }
}

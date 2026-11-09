class OnboardingFamilyDraft {
  const OnboardingFamilyDraft({
    required this.name,
    required this.kinship,
    this.cpf,
    this.phone,
  });

  final String name;
  final String? cpf;
  final String kinship;
  final String? phone;

  Map<String, dynamic> toValues(String inventoryId) => {
    'inventario_id': inventoryId,
    'nome': name,
    'cpf': cpf,
    'parentesco': kinship,
    'papel_espolio': 'herdeiro',
    'percentual_partilha': 0,
    'telefone': phone,
  };
}

class OnboardingAddressDraft {
  const OnboardingAddressDraft({
    this.cep,
    this.street,
    this.number,
    this.complement,
    this.neighborhood,
    this.city,
    this.state,
  });

  final String? cep;
  final String? street;
  final String? number;
  final String? complement;
  final String? neighborhood;
  final String? city;
  final String? state;

  bool get isEmpty => [
    cep,
    street,
    number,
    complement,
    neighborhood,
    city,
    state,
  ].every((value) => value == null || value.trim().isEmpty);

  String? get formatted {
    if (isEmpty) return null;
    final firstLine = [
      street,
      if (number != null && number!.trim().isNotEmpty) 'nº $number',
      complement,
    ].whereType<String>().where((value) => value.trim().isNotEmpty).join(', ');
    final cityState = [
      city,
      state,
    ].whereType<String>().where((value) => value.trim().isNotEmpty).join(' - ');
    final parts = [
      firstLine,
      neighborhood,
      cityState,
      if (cep != null && cep!.trim().isNotEmpty) 'CEP $cep',
    ].whereType<String>().where((value) => value.trim().isNotEmpty);
    return 'Endereço: ${parts.join(', ')}';
  }

  Map<String, dynamic> toValues() => {
    'cep': cep?.replaceAll(RegExp(r'\D'), ''),
    'logradouro': street,
    'numero': number,
    'complemento': complement,
    'bairro': neighborhood,
    'cidade': city,
    'uf': state,
  };
}

class OnboardingAssetDraft {
  const OnboardingAssetDraft({
    required this.type,
    required this.description,
    required this.value,
    this.address,
  });

  final String type;
  final String description;
  final double value;
  final OnboardingAddressDraft? address;

  Map<String, dynamic> toValues(String inventoryId) => {
    'inventario_id': inventoryId,
    'natureza': 'ativo',
    'tipo': type,
    'descricao': description,
    'valor': value,
    ...?address?.toValues(),
  };
}

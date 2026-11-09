# API Dart

Serviço HTTP para operações que não podem ser confiadas ao cliente Flutter,
como checkout, webhooks, compartilhamentos, operações contábeis transacionais,
convites e integrações externas.

O Supabase continua responsável por autenticação, PostgreSQL e RLS. Chaves de
`service_role` e segredos de pagamento devem existir somente nas variáveis de
ambiente deste serviço.

## Execução local no PowerShell

```powershell
cd services/api
dart pub get
$env:HOST = '127.0.0.1'
$env:PORT = '8080'
dart run bin/server.dart
```

Verificação:

```powershell
Invoke-RestMethod http://localhost:8080/health
```

## Desenvolvimento

```powershell
dart format .
dart analyze
dart test
```

Ao implementar endpoints de negócio, organize cada módulo em controller,
service, repository e DTO. Regras puras e entidades compartilhadas pertencem a
`packages/domain`.

O contrato REST será documentado com OpenAPI 3.1 e Swagger UI. Consulte o
`docs/RefatoraçãoEstrutura.md` para limites de responsabilidade e estratégia de
deploy.

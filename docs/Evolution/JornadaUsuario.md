# Jornada do Usuário — Primeiro acesso

## Objetivo

Reduzir a fricção entre a descoberta do produto e o primeiro inventário utilizável. A jornada deve conduzir o usuário por uma única ação principal em cada etapa, sem remover definitivamente recursos que serão necessários depois do primeiro contato.

Fluxo alvo:

```text
/login → /auth → /inventarios → /onboarding → /inventario/{id}/home
                      │
                      └─ sem inventários: redirecionamento automático
```

## Diagnóstico do fluxo atual

- `/login` possui cards com mais de três blocos visuais; o acesso da família aceita submissão mesmo antes de o token estar válido.
- `/auth` exige somente seis caracteres e não comunica os critérios de senha forte.
- A antiga seleção de inventários possuía uma ação de saída concorrendo com o próximo passo e mostrava um estado vazio que exigia outro clique.
- `/onboarding` cria apenas um familiar e um bem. Todos os dados são enviados somente ao final.
- Os modelos atuais do Supabase já aceitam CPF e telefone opcionais em `herdeiros`, mas `bens` não possui campos próprios para endereço.
- A API pública de CEP escolhida é o ViaCEP: a consulta usa oito dígitos em `https://viacep.com.br/ws/{cep}/json/`; CEP inexistente retorna `erro: true`.

## Regras da experiência

### 1. Portal `/login`

Cada card terá exatamente três linhas semânticas:

1. ícone e título lado a lado;
2. texto curto de orientação;
3. ação principal.

No card do inventariante, a terceira linha será o botão para acessar/criar a conta. No card da família, será o conjunto token + botão. Em largura expandida, input e botão ficam lado a lado; em compacta e média, ficam empilhados e ocupam a mesma largura.

O botão de auditoria ficará habilitado somente quando o token atingir 16 caracteres, que é o mínimo já definido em `AppValidators.auditToken`. A validação completa continua sendo executada antes da navegação. O estado será atualizado a cada edição, sem chamada de rede.

Os cards usarão o movimento vertical sutil já padronizado em `MotionSurface`, respeitando `MediaQuery.disableAnimations`. A logo terá sombra suave e localizada apenas no portal, sem alterar sua imagem original.

### 2. Autenticação `/auth`

A senha terá, no mínimo:

- oito caracteres;
- uma letra minúscula;
- uma letra maiúscula;
- um caractere especial.

Essa regra será aplicada no campo de senha tanto no cadastro quanto no login. Isso torna a interface coerente, mas significa que contas antigas com senha fora do padrão precisarão redefini-la; quando houver recuperação de senha, essa mensagem deve ser apresentada nesse fluxo.

O botão terá resposta visual de hover/press e, durante a submissão, substituirá o texto por um indicador circular branco animado. Com animações reduzidas, o indicador continua comunicando processamento, sem transição adicional.

Após autenticação válida, o destino canônico passa a ser `/inventarios`.

### 3. Seleção `/inventarios`

- `/inventarios` será a única rota da seleção de inventários.
- A ação `Sair` não pertence a esta tela; o encerramento de sessão permanece na área de Configurações.
- Se a consulta retornar uma lista vazia, a tela navegará automaticamente para `/onboarding`, exibindo apenas um estado transitório de carregamento para evitar o clique extra.
- Se houver inventários, permanecem somente `Novo inventário` e `Acessar gestão`.
- Erros de carregamento não redirecionam: continuam oferecendo nova tentativa.

### 4. Onboarding `/onboarding`

O onboarding não exibirá uma ação de cancelamento. O botão `Voltar` entre etapas permanece.

#### Etapa 1 — Dados do espólio

Sem mudança funcional.

#### Etapa 2 — Família

1. Cadastro obrigatório do inventariante:
   - nome obrigatório, inicialmente preenchido pelos metadados da conta quando disponível;
   - CPF obrigatório, com máscara e validador;
   - persistência com `papel_espolio: inventariante`, `parentesco: outro` e percentual inicial `0`.
2. Botão `Adicionar familiar` abre modal adaptativo:
   - Nome*;
   - CPF opcional;
   - Parentesco*;
   - WhatsApp opcional, persistido no campo existente `telefone`;
   - papel `herdeiro` e percentual inicial `0`.
3. Familiares adicionados aparecem em uma lista de resumo e podem ser removidos antes da conclusão.
4. `Salvar e avançar` exige o inventariante válido; familiares adicionais são opcionais, mas podem ser incluídos sem limite artificial nesta etapa.

#### Etapa 3 — Bens

O formulário seguirá esta ordem:

1. Categoria*;
2. Descrição do bem*;
3. Valor estimado*;
4. CEP opcional;
5. Logradouro, número, complemento, bairro, cidade e UF, preenchidos automaticamente ou editáveis manualmente.

Ao completar oito dígitos, o usuário poderá acionar `Buscar CEP`. Respostas inválidas, inexistentes ou falhas de rede não bloqueiam o preenchimento manual. A integração será isolada em um serviço, com timeout e mensagens compreensíveis.

`Adicionar bem` valida o formulário atual e inclui um resumo na lista local. O usuário poderá remover rascunhos antes de `Concluir cadastro`. Pelo menos um bem continua obrigatório para concluir esta versão da jornada.

O contrato de `bens` será ampliado com as colunas opcionais `cep`, `logradouro`, `numero`, `complemento`, `bairro`, `cidade` e `uf`. O aplicativo envia esses campos separadamente e não reutiliza `observacoes`. A mudança deve ser aplicada pela migration Supabase antes de publicar esta versão do Flutter.

## Estratégia técnica

### Componentes e responsabilidades

- `PortalScreen`: composição dos três blocos dos cards, habilitação local do token e responsividade da ação.
- `AuthScreen` e `AppValidators`: política de senha e estados visuais de submissão.
- `InventoryListScreen` e `app_router.dart`: rota canônica e salto do estado vazio.
- `OnboardingScreen`: coordenação das etapas e dos rascunhos.
- widgets de onboarding: modais e campos isolados para família e bem, evitando ampliar novamente uma única classe.
- serviço de CEP: consulta e conversão da resposta externa, sem dependência do widget.
- `InventarioRepository`: permanece responsável somente pelas gravações no Supabase.

### Persistência

Os rascunhos de familiares e bens permanecem em memória durante o onboarding. Na conclusão:

1. cria o inventário;
2. cria o inventariante e os familiares;
3. cria todos os bens;
4. marca `onboarding_concluido: true`;
5. abre `/inventario/{id}/home`.

Não há transação distribuída no cliente. A solução definitiva para atomicidade é uma função RPC no Supabase que receba o agregado completo. Isso fica fora desta alteração, pois exige contrato e migração de banco. Nesta etapa, falhas mantêm o usuário na tela e exibem mensagem sem limpar os rascunhos.

## Responsividade e acessibilidade

- Compacta (`< 600`): controles empilhados e modais como bottom sheet.
- Média (`600–1023`): maior largura útil, sem forçar linhas apertadas.
- Expandida (`>= 1024`): controles relacionados lado a lado e modais centralizados.
- Touch targets seguem o mínimo do Material.
- Estados desabilitados impedem submissões precoces sem ocultar a ação.
- Carregamento, erro e sucesso serão anunciados pela semântica dos widgets Material.
- Todo movimento respeita `MediaQuery.disableAnimations`.

## Critérios de aceite

- Portal com três linhas por card, token bloqueado abaixo de 16 caracteres, ação responsiva, hover vertical e sombra na logo.
- Senhas fora de qualquer requisito são rejeitadas antes da chamada ao Supabase.
- Botão de autenticação apresenta hover e indicador branco enquanto aguarda.
- `/inventarios` substitui a rota antiga, que continua redirecionando.
- Usuário sem inventários chega ao onboarding automaticamente.
- `Sair` e `Cancelar` não aparecem na jornada inicial.
- Etapa Família aceita inventariante com CPF obrigatório e vários familiares com CPF/WhatsApp opcionais.
- Etapa Bens aceita vários itens, busca CEP e permite edição manual do endereço.
- Não há overflow nas larguras 390, 768 e 1440 px.
- `flutter analyze`, `flutter test` e `flutter build web --release` finalizam sem erro.

## Fora do escopo desta entrega

- RPC transacional para concluir onboarding;
- recuperação de senha;
- alteração de regras de negócio de partilha ou percentuais;
- remoção definitiva de logout/cancelamento em outros contextos.


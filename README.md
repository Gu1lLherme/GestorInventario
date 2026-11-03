# GestorInventario

O Gestor de Inventário é um sistema projetado para resolver um problema crítico
na gestão patrimonial: a transparência durante o processo de partilha e execução
de espólios.

## Deploy na Vercel

O arquivo `vercel.json` na raiz instala o Flutter 3.47.4, compila o projeto em
`frontend/build/web` e configura o fallback de rotas da aplicação web.

Ao importar o repositório na Vercel, use:

- Framework Preset: `Other`;
- Root Directory: raiz do repositório (`.`) ou `frontend`; a configuração
  detecta automaticamente as duas estruturas;
- Build Command e Output Directory: não sobrescrever; são definidos pelo
  `vercel.json`.

Depois de enviar uma alteração para a branch vinculada, execute um novo deploy
sem reutilizar o cache caso o projeto tenha sido implantado anteriormente com
configurações diferentes.

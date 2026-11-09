# Supabase

Fonte versionada do backend gerenciado. Este diretório deve concentrar:

- migrations do PostgreSQL;
- views, funções RPC e políticas RLS;
- seeds sem dados pessoais;
- testes de acesso e isolamento entre inventários.

O schema do projeto remoto deve ser capturado com a CLI do Supabase antes da
primeira alteração estrutural. Não recrie tabelas manualmente sem comparar o
estado remoto, para evitar divergências.

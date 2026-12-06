# DITEO Orçamentos IA — Plataforma SaaS

Aplicação Next.js inicial adicionada à branch de desenvolvimento, com autenticação Supabase, área de seleção de escritórios e rota reservada para administração central.

## Estado desta entrega
- Landing page inicial.
- Login por e-mail e senha via Supabase Auth.
- Sessão atualizada por middleware.
- Consulta de vínculos ativos em `company_members` e empresas associadas.
- Rota de administração central protegida pela RPC `is_platform_admin()` e consulta de diretórios pela RPC `platform_admin_directory()`.
- Não contém chave `service_role` no navegador nem dados simulados.

## Configuração local
1. Instale Node.js 20 LTS ou superior.
2. Copie `.env.example` para `.env.local`.
3. Preencha `NEXT_PUBLIC_SUPABASE_URL` e `NEXT_PUBLIC_SUPABASE_ANON_KEY` com as credenciais do projeto de teste.
4. Execute `npm install`, `npm run dev` e abra `http://localhost:3000`.

## Limitações explícitas
- O projeto Supabase precisa ter as migrations aplicadas antes de as consultas funcionarem.
- A conta precisa existir no Supabase Auth e ter vínculo em `company_members`.
- O painel central ainda não apresenta tabelas detalhadas nem filtros/exportações.
- A tela de aceite dos termos, criação de empresas/convites, CRUD comercial, editor de orçamento, geração de PDF e testes E2E ainda não foram implementados.
- Nenhuma migration foi executada nesta entrega; nenhuma hospedagem ou banco foi alterado.
- Não usar dados reais até validar política, aceite obrigatório, controles de acesso e auditoria.

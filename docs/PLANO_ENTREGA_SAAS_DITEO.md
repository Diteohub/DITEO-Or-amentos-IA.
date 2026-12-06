# Plano de entrega — DITEO Orçamentos IA SaaS

## Fase 1 — Fundação multiempresa e governança
- [x] Branch isolada para desenvolvimento.
- [x] Modelo inicial de administração central e diretórios.
- [x] Modelo inicial de áreas de atendimento e categorias/subcategorias.
- [ ] Revisão SQL e testes em Supabase local.
- [ ] Consentimento versionado no onboarding.

## Fase 2 — Aplicação web/PWA
- [ ] Next.js/TypeScript responsivo.
- [ ] Autenticação e recuperação de acesso.
- [ ] Criação de empresa e convites de usuários.
- [ ] Escritório virtual por empresa.
- [ ] Upload seguro de logomarca.
- [ ] CRUD de clientes, fornecedores, produtos e categorias.
- [ ] Cadastro de áreas de atendimento.

## Fase 3 — Orçamentos
- [ ] Editor integrado às RPCs existentes.
- [ ] Itens de catálogo e itens avulsos por RPC segura.
- [ ] Cálculo financeiro exclusivamente autoritativo no banco.
- [ ] Versões, armazenamento privado, hash e emissão de PDF.
- [ ] Painel operacional com métricas que o schema realmente sustenta.

## Fase 4 — Administração DITEO
- [ ] Login com papel central.
- [ ] Diretório de empresas, usuários e áreas.
- [ ] Diretório de clientes e categorias.
- [ ] Diretório de fornecedores, produtos e histórico de preços.
- [ ] Diretório de orçamentos e destinatários.
- [ ] Busca, filtros, exportações autorizadas e trilha de auditoria.
- [ ] Indicadores agregados e inteligência comercial.

## Fase 5 — Segurança e publicação
- [ ] Testes RLS entre pelo menos dois tenants.
- [ ] Testes de autorização da administração central.
- [ ] Testes de privacidade sem aceite e após revogação/alteração de versão.
- [ ] Testes E2E web/PWA e PDF.
- [ ] Homologação com dados fictícios.
- [ ] Configuração de domínio, DNS, hospedagem e segredos.
- [ ] Aprovação expressa antes de produção.

## Critério de pronto
Não considerar concluído por documentação ou telas estáticas. Exigir aplicação executável, backend integrado, testes automatizados aprovados e homologação real.

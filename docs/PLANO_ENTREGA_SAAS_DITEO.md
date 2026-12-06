# Plano de entrega — DITEO Orçamentos IA SaaS

## Requisitos inegociáveis
- A DITEO terá acesso administrativo global aos dados da plataforma, conforme as finalidades e limites descritos de forma transparente nos Termos e na Política de Privacidade.
- Uma empresa usuária não terá acesso aos dados de outra empresa.
- O aceite informado dos termos será etapa obrigatória de ativação, após apresentação clara do acesso administrativo global da DITEO.
- O acesso central será autenticado, auditado e limitado a contas DITEO explicitamente autorizadas.
- A entrega será preparada para a DITEO hospedar e testar; não publicar em produção sem autorização expressa.

## Fase 1 — Fundação multiempresa e governança
- [x] Branch isolada para desenvolvimento.
- [x] Modelo inicial de administração central e diretórios.
- [x] Modelo inicial de áreas de atendimento e categorias/subcategorias.
- [ ] Revisão SQL e testes em Supabase local.
- [ ] Consentimento/aceite versionado e obrigatório no onboarding.
- [ ] Auditoria de consultas e exportações administrativas.

## Fase 2 — Aplicação web/PWA
- [ ] Next.js/TypeScript responsivo.
- [ ] Autenticação e recuperação de acesso.
- [ ] Criação de empresa e convites de usuários.
- [ ] Escritório virtual por empresa.
- [ ] Upload seguro de logomarca.
- [ ] CRUD de clientes, fornecedores, produtos e categorias.
- [ ] Cadastro de áreas de atendimento.
- [ ] Bloqueio de uso até aceite válido dos termos.

## Fase 3 — Orçamentos
- [ ] Editor integrado às RPCs existentes.
- [ ] Itens de catálogo e itens avulsos por RPC segura.
- [ ] Cálculo financeiro exclusivamente autoritativo no banco.
- [ ] Versões, armazenamento privado, hash e emissão de PDF.
- [ ] Painel operacional com métricas que o schema realmente sustenta.

## Fase 4 — Administração DITEO
- [ ] Login com papel central.
- [ ] Diretório global de empresas, usuários e áreas.
- [ ] Diretório global de clientes e categorias.
- [ ] Diretório global de fornecedores, produtos e histórico de preços.
- [ ] Diretório global de orçamentos e destinatários.
- [ ] Busca, filtros e exportações autorizadas.
- [ ] Auditoria de consultas, visualizações e exportações.
- [ ] Indicadores agregados e inteligência comercial.

## Fase 5 — Segurança e entrega para teste
- [ ] Testes RLS entre pelo menos dois tenants.
- [ ] Testes de autorização da administração central.
- [ ] Testes de aceite ausente, válido e versão expirada/alterada.
- [ ] Testes de auditoria e exportação.
- [ ] Testes E2E web/PWA e PDF.
- [ ] Pacote de instalação/configuração para hospedagem da DITEO.
- [ ] Homologação com dados fictícios.
- [ ] Checklist de variáveis, DNS, storage, backups e monitoramento.
- [ ] Aprovação expressa antes de qualquer publicação em produção.

## Critério de pronto
Não considerar concluído por documentação ou telas estáticas. Exigir aplicação executável, backend integrado, testes automatizados aprovados e pacote de implantação reproduzível para a DITEO hospedar e testar.

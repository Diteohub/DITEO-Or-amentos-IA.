# Plataforma SaaS e Administração Central DITEO

## Objetivo
Hospedar o DITEO Orçamentos IA no domínio da DITEO LTDA, permitindo cadastro de múltiplas empresas com escritórios virtuais isolados e administração central da plataforma.

## Modelo de acesso
- **DITEO Platform Admin:** acesso administrativo global a todos os dados armazenados na plataforma: empresas, usuários, clientes, contatos, fornecedores, produtos, serviços, preços, históricos, orçamentos, destinatários, regiões, categorias, arquivos e metadados operacionais.
- **Administrador da empresa:** administra apenas a própria empresa conforme papéis existentes.
- **Usuário da empresa:** acessa somente os dados permitidos no tenant ao qual pertence.
- **Uma empresa cadastrada nunca recebe acesso aos dados de outra empresa.**
- O acesso global da DITEO é uma função privilegiada da operadora da plataforma, não uma permissão concedida a outros tenants. Será autenticado, auditado e protegido por controles de acesso.
- O isolamento entre tenants deve ser garantido por RLS e RPCs verificadas no banco, não por filtros de interface.

## Transparência, política e dados
A condição comercial e funcional do produto é que a DITEO, como administradora e operadora da plataforma, possa consultar globalmente os dados inseridos pelos tenants para administração, suporte, segurança, prevenção a fraude, análise operacional e inteligência comercial, observadas as finalidades informadas nos termos e a legislação aplicável.

O cadastro e a ativação de uma empresa devem exigir a apresentação prévia dos termos e o registro verificável do aceite por representante autorizado. A plataforma não deve sugerir que os dados são inacessíveis à DITEO. Também não deve prometer segurança absoluta ou afirmar que nenhum operador autorizado poderá acessar os dados.

### Texto curto proposto para o aceite
> **Privacidade e segurança:** A DITEO adota medidas técnicas e administrativas para proteger os dados armazenados. As informações da sua empresa não ficam disponíveis para outras empresas usuárias da plataforma. Você reconhece, porém, que a DITEO, como administradora do serviço, possui acesso administrativo global aos dados cadastrados — incluindo usuários, clientes, fornecedores, produtos, preços, regiões e orçamentos — para as finalidades descritas na Política de Privacidade e nos Termos de Uso. O tratamento é realizado conforme esses documentos e a legislação aplicável.

O texto acima é uma proposta funcional, não parecer jurídico. Antes da abertura pública, a Política de Privacidade e os Termos devem detalhar controlador/operador conforme cada operação, finalidades, bases legais, categorias de dados, compartilhamentos com provedores de infraestrutura, retenção, segurança, direitos dos titulares, canal de contato e responsabilidades. A assessoria jurídica deve validar especialmente a inteligência comercial com dados identificáveis e a obrigatoriedade do aceite como condição de uso.

## Diretórios administrativos
A RPC `platform_admin_directory()` retorna quatro coleções relacionadas:
1. empresas/usuários/áreas de atendimento e contagens;
2. clientes e categorias;
3. fornecedores, categorias, produtos e histórico de preços;
4. orçamentos, cliente destinatário, status, valor e data.

**Requisito de produto:** o painel DITEO deve apresentar os dados globais sem ocultação por tenant depois que o fluxo obrigatório de aceite estiver implantado e validado. O aceite precisa ser registrado antes de permitir a utilização da plataforma. Até que isso esteja implementado e juridicamente validado, a proteção condicional existente na RPC permanece ativa; não remover essa barreira como atalho.

Nunca expor a RPC a `anon`, usuários sem registro ativo em `platform_admins` ou chaves privilegiadas no navegador. O acesso administrativo deve gerar trilha de auditoria, inclusive consultas e exportações de dados sensíveis.

## Taxonomia
- `service_areas`: áreas e hierarquia de atendimento compartilhadas.
- `company_service_areas`: áreas atendidas por empresa.
- `company_categories`: categorias e subcategorias próprias de cada empresa.
- `customer_categories`, `supplier_categories`, `catalog_item_categories`: relações para navegação por listas e subcategorias.
- `price_history`: fonte histórica de preço de compra por produto/fornecedor/empresa.

## Implantação no site
A aplicação será entregue para que a DITEO faça a hospedagem e os testes no ambiente escolhido:
- site institucional existente permanece no domínio raiz;
- aplicação SaaS em subdomínio dedicado (recomendado: `app.diteo.com.br`) ou rota reversa `/orcamentos`;
- Supabase/PostgreSQL como backend gerenciado inicialmente;
- domínio, hospedagem, DNS, variáveis e chaves serão configurados no ambiente de teste, sem incluir segredos no repositório;
- nenhuma publicação em produção será feita automaticamente.

## Pendências antes de homologar
1. Executar a migration em Supabase isolado e validar sintaxe/compatibilidade.
2. Criar testes negativos e positivos para admin, duas empresas, papéis e aceite obrigatório.
3. Implementar tela de termos e registrar versão, data/hora, usuário, empresa e evidência do aceite.
4. Construir frontend Next.js/PWA, autenticação, escritórios virtuais e painel administrativo.
5. Implementar auditoria de consultas, visualizações e exportações feitas pela administração DITEO.
6. Proteger dados pessoais, trilhas de auditoria, exportação, retenção e solicitações de titulares.
7. Validar política de privacidade, termos SaaS e bases legais com assessoria jurídica.
8. Homologar fluxo completo com dados fictícios antes de qualquer uso real.

## Regra de segurança
Apenas DITEO Platform Admin pode consultar a RPC central. A concessão inicial deve ser feita por SQL administrativo com UUID confirmado do usuário DITEO; nunca automatizar a partir de um endereço de e-mail presumido.

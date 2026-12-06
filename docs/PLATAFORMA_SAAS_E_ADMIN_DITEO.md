# Plataforma SaaS e Administração Central DITEO

## Objetivo
Hospedar o DITEO Orçamentos IA no domínio da DITEO LTDA, permitindo cadastro de múltiplas empresas com escritórios virtuais isolados e administração central da plataforma.

## Modelo de acesso
- **DITEO Platform Admin:** acesso administrativo global por registro explícito em `public.platform_admins`; nenhuma conta recebe esse papel por e-mail, domínio ou cadastro público.
- **Administrador da empresa:** administra apenas a própria empresa conforme papéis existentes.
- **Usuário da empresa:** acessa somente os dados permitidos no tenant ao qual pertence.
- O isolamento deve ser garantido por RLS e RPCs verificadas no banco, não por filtros de interface.

## Compartilhamento e LGPD
A administração central não deve coletar ou exibir automaticamente dados identificáveis de clientes e fornecedores de empresas cadastradas sem transparência e base legal apropriada. A migration adiciona `platform_data_sharing_accepted_at` e `platform_data_sharing_version`. Até o aceite, o diretório central pode mostrar métricas operacionais agregadas e a existência dos registros, mas oculta nomes, contatos e valores de compra/venda identificáveis. O fluxo de cadastro deve apresentar a política, registrar versão, data, usuário e evidência do aceite. A redação final da política/termos precisa de revisão jurídica antes de produção.

## Diretórios administrativos
A RPC `platform_admin_directory()` retorna quatro coleções relacionadas:
1. empresas/usuários/áreas de atendimento e contagens;
2. clientes e categorias;
3. fornecedores, categorias, produtos e histórico de preços;
4. orçamentos, cliente destinatário, status, valor e data.

Dados identificáveis e preços individuais são condicionados ao aceite registrado pela empresa. Nunca expor a RPC a `anon`, `service_role` no navegador ou a usuários sem registro ativo em `platform_admins`.

## Taxonomia
- `service_areas`: áreas e hierarquia de atendimento compartilhadas.
- `company_service_areas`: áreas atendidas por empresa.
- `company_categories`: categorias e subcategorias próprias de cada empresa.
- `customer_categories`, `supplier_categories`, `catalog_item_categories`: relações para navegação por listas e subcategorias.
- `price_history`: fonte histórica de preço de compra por produto/fornecedor/empresa.

## Implantação no site
Arquitetura de publicação pretendida:
- site institucional existente permanece no domínio raiz;
- aplicação SaaS em subdomínio dedicado (recomendado: `app.diteo.com.br`) ou rota reversa `/orcamentos`;
- Supabase/PostgreSQL como backend gerenciado inicialmente;
- domínio, hospedagem, DNS, variáveis e chaves serão configurados após homologação, sem incluir segredos no repositório.

## Pendências antes de homologar
1. Executar a migration em Supabase local isolado e validar sintaxe/compatibilidade.
2. Criar testes negativos e positivos para admin, duas empresas, papéis e ausência de aceite.
3. Implementar tela de consentimento e registrar aceite verificável.
4. Construir frontend Next.js/PWA, autenticação, escritórios virtuais e painel administrativo.
5. Proteger dados pessoais, trilhas de auditoria, exportação, retenção e solicitações de titulares.
6. Definir política de privacidade, termos SaaS e base legal com assessoria jurídica.
7. Homologar fluxo completo antes de publicar no domínio DITEO.

## Regra de segurança
Apenas DITEO Platform Admin pode consultar a RPC central. A concessão inicial deve ser feita por SQL administrativo com UUID confirmado do usuário DITEO; nunca automatizar a partir de um endereço de e-mail presumido.

# Auditoria de integração — bloqueios para o produto funcional

**Data da inspeção:** 30/11/2026  
**Base:** migrations `20261126000100_migration_v0519.sql` e `20261126000200_security_hardening_v0520.sql`, além dos requisitos do protótipo Python.  
**Escopo:** leitura estática; nenhuma migration ou teste foi executado nesta inspeção.

## Conclusão executiva

O repositório já contém um núcleo de banco de dados considerável, mas não contém uma aplicação web/PWA. A camada SQL não cobre integralmente o fluxo demonstrado no protótipo. Portanto, ainda não é correto declarar o produto pronto nem prometer uma homologação de ponta a ponta.

## Lacunas funcionais verificadas

1. **Itens avulsos:** o protótipo permite adicionar itens que não existem no catálogo. A migration oferece `add_quote_item` vinculado a `catalog_item_id`; não foi localizada RPC equivalente para item avulso. O acesso direto de escrita em `quote_items` também não é concedido a `authenticated`.
2. **Status pago/recebido:** o protótipo inclui `paid`, mas a constraint de `quotes.status` aceita `draft, review, sent, approved, rejected, expired, cancelled`. Não há, neste schema, entidade de recebimentos/faturas. Não se deve mostrar “recebido” inferindo a partir de “approved”.
3. **Painel financeiro:** o schema armazena totais e estados de orçamento, mas não oferece base suficiente para afirmar valores faturados ou recebidos. O painel inicial deve limitar-se a métricas sustentadas pelos dados e nomeá-las corretamente.
4. **Edição de clientes:** há RPC `update_customer`, inserção e exclusão sob RLS; a interface deve chamar a RPC para edição, não tentar UPDATE direto.
5. **Configuração da empresa:** atualização de configurações e dados cadastrais é feita por RPCs com papéis específicos; não implementar escrita direta no cliente.
6. **PDF e versões:** o fluxo depende de `emit_quote_version`, upload para bucket privado `proposals`, Edge Function de confirmação e `transition_quote_status`. A interface deve respeitar essa sequência e não marcar como emitido só porque gerou um arquivo local.
7. **Custos internos:** v0.5.20 restringe colunas sensíveis em SELECT direto. A interface não pode depender de ler `purchase_cost`, `labor_cost`, `unit_cost`, `total_cost`, `estimated_profit`, taxas aplicadas ou snapshot diretamente pelo usuário autenticado.
8. **Snapshot canônico:** `get_canonical_quote_snapshot` contém custos e lucro no JSON e tem EXECUTE concedido apenas a `service_role` na migration-base. Manter essa função estritamente server-side; nunca chamar com chave privilegiada no navegador.

## Regras financeiras observadas no banco

- O cálculo SQL usa NUMERIC, soma vendas e custos, subtrai desconto, calcula imposto e comissão sobre a venda após desconto e obtém lucro estimado subtraindo custo, imposto e comissão.
- A inclusão de item de catálogo calcula preço unitário dividindo custo total (compra + mão de obra) por `1 - margem - imposto - comissão`.
- A margem líquida mínima está fixada em 10% na função `recalculate_quote_totals`; exceções exigem papel owner/admin/manager e justificativa com pelo menos 10 caracteres.
- A taxa tributária e comissão vêm de `company_settings.tax_config`; a margem padrão vem de `default_margin`.
- Não substituir estas regras por cálculo JavaScript paralelo. A interface deve apresentar os resultados retornados pelo banco e cobrir as regras com testes SQL/integrados antes de homologar.

## Pontos de segurança e homologação ainda necessários

- Executar migrations em Supabase local isolado e validar grants/RLS por papel e por duas empresas distintas.
- Testar a função de snapshot e confirmar que o endpoint privilegiado não pode ser invocado por usuário final.
- Validar CORS da Edge Function por allowlist no ambiente de deploy.
- Testar o fluxo completo de PDF: versão pendente, upload privado, hash SHA-256, confirmação atômica e transição para emitido.
- Testar concorrência de numeração e emissão de versões.
- Cobrir criação/edição/exclusão de clientes e catálogo, orçamento, itens de catálogo e avulsos, desconto e exceção de margem.
- Definir se o produto terá contas a receber/baixa de recebimento; até lá, não apresentar “recebido” ou “pago”.
- Construir e testar frontend web/PWA. Nenhum frontend foi localizado na branch examinada.

## Critério para declarar entrega

Só declarar pronto após autenticação real, isolamento multiempresa, CRUD, orçamento com itens de catálogo e avulsos, cálculo autoritativo, salvamento/reabertura, PDF privado com hash, permissões por papel e testes executados em ambiente de homologação. Documentação, protótipos visuais ou código não executado não satisfazem esse critério.

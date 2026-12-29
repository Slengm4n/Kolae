# Proposta: Kolae 2.0 em Laravel

**Situação:** aprovada pelo João em 28/12/2026 (vira a **D68**). Nada mudou no código ainda.
**Prazo:** até a **volta às aulas** (meados de fevereiro de 2027). Cerca de 7 semanas.
**Esforço:** G. Uma pessoa no backend (João), o Rafael testa o app contra a versão nova.

## O que é

Reescrever o site e a API do Kolae em **Laravel 13**, **sem mudar nada para quem usa**: as mesmas
telas, as mesmas regras e o **mesmo contrato da API** (`docs/api.md`), para o app do Rafael
continuar funcionando sem nenhuma alteração. Funcionalidades novas (login com Google, 2FA, cadastro
em 3 passos, push) só **depois** da troca.

**Por quê:** o MVC próprio cumpriu o papel na entrega (D01), mas cada funcionalidade nova pede
código que o Laravel já traz (validação, filas, e-mail, autenticação, testes). A 2.0 é a base
para as próximas versões e para o portfólio.

## Decisões (28/12)

| Tema | Decisão | Por quê |
| :---- | :---- | :---- |
| Escopo | **Paridade primeiro**, novidades depois | Se algo quebrar, a culpa é da migração, não da novidade |
| Login da API | **JWT mantido**, com o mesmo `JWT_SECRET` | O app não muda e ninguém é deslogado na troca |
| Hospedagem | **HostGator** (a mesma), sem Redis, filas e WebSocket | Cache e fila no banco, com Tarefa Cron; o chat segue por consulta periódica |
| Base | **Laravel 13 limpo**; a branch `v2.0-laravel` (abril, Laravel 12) só como consulta | Ela ficou 217 commits atrás, com Docker e Redis |
| Versões (29/12) | **Laravel 13**, funcionando no **PHP 8.3** (o da conta na HostGator) e no 8.4 | O Laravel 12 perde as correções de segurança em 24/02/2027, logo depois da troca; o 13 vai até 17/03/2028. A HostGator oferece do PHP 8.1 ao 8.5, por domínio; o site atual segue no 8.3 |
| Site atual | **Continua no ar**, só com correções (v1.7.x), até a troca | A produção não para durante a migração |

## Como, em uma frase

O Laravel **usa o mesmo banco de hoje**, do jeito que ele está: nenhuma tabela muda na migração.
Ele roda primeiro **na homologação**, os mesmos testes de hoje rodam contra ele, e a troca na
produção é só mudar a pasta do domínio, com o PHP atual guardado para voltar em minutos.

## Armadilhas (o que pode quebrar)

| Armadilha | Como evitar |
| :---- | :---- |
| **CNPJ criptografado** com `openssl` e `ENCRYPTION_KEY`/`ENCRYPTION_IV` próprios | Portar a mesma função com as mesmas chaves; **não** usar o `Crypt` do Laravel para o CNPJ |
| **Tokens do app (JWT, 30 dias)** | Mesma biblioteca (`firebase/php-jwt`), mesmo segredo, mesmo formato de resposta |
| **Banco com dados reais** | Nada de `migrate:fresh` fora do local. A primeira *migration* é o banco atual (`schema.sql`), marcada como já aplicada na produção |
| **Senhas** | Já são bcrypt (`password_hash`), o mesmo do Laravel: nada a fazer |
| **Sessão do site e "lembrar de mim"** | Na troca, quem estava logado no **site** entra de novo (o app não é afetado). Avisar antes |
| **Pasta `public/`** | O domínio aponta para `public/`; `.env`, `vendor` e o resto ficam fora do alcance do navegador |
| **URLs** | As mesmas rotas de hoje (`/dashboard/quadras/{id}/visao-geral`, `/quadra/{id}`...): links salvos, QR Codes impressos e o app continuam valendo |
| **Arquivos enviados** | A pasta `uploads/` fica onde está; o Laravel lê do mesmo lugar |

## Mapa da migração

| Hoje (PHP próprio) | No Laravel |
| :---- | :---- |
| `index.php` + `App\Core\Router` | `routes/web.php` e `routes/api.php` |
| `app/Controllers/*` (23) | `app/Http/Controllers` (site) e `app/Http/Controllers/Api` (API) |
| `app/Models/*` (14, PDO estático) | Eloquent, nas tabelas que já existem |
| Regras em `app/Core` (`VenueSchedule`, `PremiumPlan`, `ChatRules`, `MatchRequests`, `VenueStats`, `VenueAds`...) | Classes em `app/Domain` ou `app/Services`, **copiadas com o mínimo de mudança** (os testes PHP delas viram testes do PHPUnit) |
| `BaseApiController` + `ApiResponse` + `ApiFormat` | Middleware de JWT, `JsonResource` e um formato de erro igual ao do `api.md` |
| `AuthHelper`, `Csrf`, `LoginThrottle` | Auth do Laravel (sessão), CSRF nativo, `RateLimiter` |
| `Flash` + `partials/toasts.php` | `session()->flash()` com os mesmos códigos |
| `app/views/*.php` (66) | Blade (`resources/views`), com o mesmo HTML e o mesmo Tailwind |
| `Mailer` (PHPMailer + Titan) | `Mail` do Laravel com o mesmo SMTP |
| `lang/*.php` (7 idiomas) | `lang/` do Laravel (mesmas chaves) |
| Tarefas que hoje rodam na hora (e-mail de pedido) | Fila no banco (`database` driver) + Tarefa Cron |

## Testes: a rede de segurança

- **Testes PHP** (`tests/*_test.php`, 12): viram testes do PHPUnit, com os mesmos casos.
- **Testes de clique** (`tests/e2e`, 32): já aceitam outro endereço (`KOLAE_URL`). Rodam **contra o
  Laravel** sem mudar uma linha; os da API (`chat_api`, `pedidos_api`, `anuncio_api`...) primeiro.
- **App do Rafael** apontado para a homologação do Laravel antes da troca.
- **Regra:** uma parte só conta como pronta quando os testes dela passam contra o Laravel.

## Partes (uma PR cada, na `develop`, conferida na homologação)

| Parte | O quê | Pronta quando |
| :---- | :---- | :---- |
| **A** | Esta proposta e a D68 | Aprovada |
| **B** | Esqueleto: Laravel 13 limpo na pasta `v2/` do repositório, conexão ao banco atual, *migration* inicial do `schema.sql`, CI com PHPUnit, deploy num subdomínio de homologação próprio (`v2.teste.kolae.online` → pasta `public/`) | Página inicial abrindo na homologação |
| **C** | **API de contas:** login, cadastro, esqueci a senha, `/me`, foto, senha (JWT igual) | Testes de conta da API passando |
| **D** | **API de quadras:** lista, detalhe com status ao vivo, horário do dia, eventos, anúncios, esportes | Testes de quadras e anúncios da API passando |
| **E** | **API de chat, pedidos e notificações** | `chat_api` e `pedidos_api` passando; **app do Rafael funcionando inteiro na homologação** |
| **F** | **Site público:** home, `/quadras` com mapa, página da quadra, termos, privacidade, entrar, cadastro, esqueci a senha | Testes de clique dessas telas |
| **G** | **Painel do dono:** painel "Hoje", quadras e abas (Visão geral, Dados, Fotos, Horário, Agenda, Estatísticas, Anúncio), cadastro, Mensagens, Notificações, Configurações, Premium | Testes de clique do painel |
| **H** | **Admin** | Testes de clique do admin |
| **I** | **Troca:** backup, domínio apontando para o Laravel, PHP antigo guardado, conferência na produção | Produção no Laravel, tudo verde |

## Datas (até a volta às aulas)

| Quando | Partes |
| :---- | :---- |
| Semana de 28/12 | A e B |
| Semana de 04/01 | C e D |
| Semana de 11/01 | E (e o Rafael testa o app) |
| Semana de 18/01 | F |
| Semana de 25/01 | G |
| Semana de 01/02 | H |
| Semana de 08/02, até a volta às aulas | I e folga para imprevistos |

## Se der errado (plano B)

- **A API fica pronta e o site não:** troca **só a API**. O `.htaccess` manda `/api/v1/*` para o
  Laravel e o resto continua no PHP atual; os dois usam o mesmo banco, então funciona. O site
  migra depois, com calma.
- **Algo quebra depois da troca:** volta a pasta do domínio para o PHP atual (minutos). O banco é
  o mesmo, então nada se perde.
- **O prazo aperta no meio:** o que estiver pronto fica na homologação; a produção continua na
  v1.7, que funciona. Não há troca pela metade fora do plano acima.

## Depois da troca (2.1 em diante)

Na ordem combinada: login com Google (D65) → 2FA → cadastro em 3 passos (D67, parte D) → push no
celular. Depois, as ideias de `docs/sugestoes.md` (partidas com jogadores, favoritos na conta...).

## Registro do andamento

| Data | O quê | Resultado |
| :---- | :---- | :---- |
| 28/12 | Homologação montada (`teste.kolae.online`, cópia anonimizada do banco, deploy pela `develop`) e pastas internas fora do ar na produção. `.env` e `vendor` tirados da `v2.0-laravel` | ✅ |
| 28/12 | Proposta escrita com as decisões do João: paridade primeiro, JWT mantido, prazo até a volta às aulas | Aprovada (D68) |
| 29/12 | Versão corrigida antes de começar: a proposta dizia Laravel 12, escolhido sem conferir o prazo de suporte. SSH: a chave foi aceita, mas o acesso ao shell vem desligado no plano (pedir ao suporte da HostGator) | Laravel 13 + PHP 8.4, confirmado pelo João |
| 29/12 | **Parte B** (`feat/laravel-base`): Laravel 13 em `v2/`, migration inicial, `/up` conferindo o banco, 8 testes. Provado num banco descartável já com dados: `migrate` manteve tudo e `migrate:fresh`, `migrate:rollback` e `db:wipe` foram recusados. As tabelas internas do Laravel (`cache`, `jobs`...) são novas; nenhuma do Kolae muda | Pronta no código; falta o subdomínio para publicar (`docs/hospedagem.md`) |
| 29/12 | Primeiro deploy em `v2.teste.kolae.online` (1h25, só na primeira vez). O site não abria: a escolha do PHP 8.4 se perdia no deploy, e o bloco do cPanel fixado no repositório deu 404 | Dependências refeitas para o PHP 8.3 e o 8.4; os testes rodam nas duas versões |

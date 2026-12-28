# Kolae 🏅

[![Versão](https://img.shields.io/github/v/release/Slengm4n/Kolae?label=vers%C3%A3o)](https://github.com/Slengm4n/Kolae/releases/latest)
![PHP](https://img.shields.io/badge/php-%3E%3D%208.2-777bb4)
[![Licença](https://img.shields.io/badge/licen%C3%A7a-todos%20os%20direitos%20reservados-red)](LICENSE)

O **Kolae** conecta atletas a quadras esportivas particulares. Quem joga encontra quadras perto de si e vê **na hora** se cada uma está livre, em uso ou fechada; quem é dono de quadra cadastra o espaço, define o horário de funcionamento e agenda as partidas, e o status muda sozinho no site e no app.

Pelo próprio Kolae, quem joga também **conversa com o dono** e **pede um horário**; o dono responde, aprova e, no plano **Kolae Premium**, acompanha as estatísticas da quadra e anuncia na vitrine do site e do app.

Projeto Integrador da FATEC Ferraz de Vasconcelos: este repositório é o **site e a API**; o app mobile (React Native + Expo) fica em [`Thesatiru/kolae-mobile`](https://github.com/Thesatiru/kolae-mobile) e consome a API daqui.

🔗 **[Acesse o projeto ao vivo](https://kolae.online)**

![Página inicial do Kolae: "Cole com quem ama esporte", com a prévia do app mostrando quadras no mapa e o status de cada uma](docs/img/home.jpg)

| Painel do dono, com o status de cada quadra ao vivo | Entrada no Kolae |
| :---: | :---: |
| ![Painel do dono com quadras Em uso, Disponível e Fechada](docs/img/painel-dono.jpg) | ![Tela de login com a foto da marca e o formulário](docs/img/login.jpg) |

---

## 🆕 Novidades da v1.7 (versão de entrega)

* **Kolae Premium do dono:** plano ativado pelo admin, que vale para todas as quadras do dono, com **estatísticas** no estilo YouTube Analytics (visualizações, visitantes, contatos, origem das visitas e mapa de calor) e **anúncios** "Patrocinado" na home, na página Quadras, na página da quadra e no app.
* **Mensagens:** quem usa o app conversa com o dono da quadra pelo próprio Kolae; o dono responde pelo painel do site, com as não lidas no cabeçalho e bloqueio.
* **Pedidos de horário:** o jogador pede um horário pelo app e o dono aprova ou recusa no painel, com sino de notificações e e-mail.
* **Painéis revistos:** bloco "Hoje" no painel do dono (pedidos, mensagens, partidas do dia e Premium) e o painel do admin no mesmo visual do site, com "Precisa de atenção".
* **Acabamento:** redes sociais da quadra, animações na troca de telas e de tema, Termos e Privacidade atualizados.

Antes, na v1.6: status ao vivo das quadras, painel do dono completo, página Quadras com mapa, página pública com WhatsApp e QR Code, e a segurança essencial.

Histórico completo no [CHANGELOG](CHANGELOG.md).

---

## ✨ Funcionalidades

### 🏃 Para quem joga
* **Quadras perto de você:** lista e mapa com filtros (esporte, disponível agora, coberta, iluminação, preço) e "Perto de mim".
* **Página da quadra:** fotos, estrutura, preço, horário, horários ocupados do dia (sem nomes) e contato com o dono pelo WhatsApp; o link mostra foto e nome na prévia do WhatsApp.
* **Conta:** cadastro com confirmação de e-mail, login com "lembrar de mim", esqueci a senha por e-mail, perfil com foto, troca de senha, tema claro, escuro ou automático e 7 idiomas.

### 🏟️ Para donos de quadra
* **Validação de CNPJ:** obrigatória para cadastrar e gerenciar quadras.
* **Cadastro em passos:** piso, capacidade, comodidades, esportes, preço (valor, grátis ou não informado), descrição, endereço pelo CEP e fotos.
* **Horário e agenda:** horário de funcionamento por dia da semana e partidas agendadas, que mudam o status da quadra na hora.
* **Fotos:** até 10 por quadra, com capa e ordem, otimizadas no envio.
* **Visão geral:** a quadra como aparece no app, o dia de hoje, a lista "Quadra completa" e o QR Code.
* **Painel "Hoje":** pedidos de horário esperando, mensagens não lidas, partidas do dia e o plano.
* **Mensagens e pedidos:** conversa com quem pergunta pelo app e aprovação dos pedidos de horário, com notificações.
* **Kolae Premium:** estatísticas da quadra e anúncio "Patrocinado".

### 🛠️ Painel administrativo
* "Precisa de atenção" no início; usuários, modalidades esportivas, quadras e mapa; Kolae Premium (ativar e desativar), anúncios (remover com motivo) e fotos (otimizar).

---

## 🛠️ Tecnologias

Arquitetura **MVC própria** em PHP, sem framework.

* **Backend:** PHP 8.2+
* **API:** REST em `/api/v1` no formato do Laravel, autenticação JWT ([contrato da API](docs/api.md))
* **Frontend:** HTML, Tailwind CSS v4, Vite e JavaScript puro; mapas com Leaflet + OpenStreetMap
* **Banco:** MySQL / MariaDB, modelado em [`database/kolae.dbml`](database/kolae.dbml); mudanças por scripts em [`database/patches/`](database/patches/)
* **E-mail:** PHPMailer pelo Titan (`nao-responda@kolae.online`)
* **Internacionalização:** 7 idiomas (`lang/`)
* **Testes:** scripts PHP em `tests/` (rodam no GitHub Actions antes de cada deploy) e testes de clique com Puppeteer em `tests/e2e/`
* **CI/CD:** GitHub Actions → testes → deploy por FTP na HostGator

---

## 🚀 Como rodar localmente

Toda a documentação (decisões, contrato da API, modelo de status, hospedagem) está indexada em **[docs/README.md](docs/README.md)**. O passo a passo completo (XAMPP, banco, `config.php`, problemas comuns e como conectar o app) está em **[docs/setup.md](docs/setup.md)**. Resumo:

### Pré-requisitos
* XAMPP (ou similar) com PHP 8.2+ e MySQL/MariaDB
* Composer
* Node.js, só para alterar CSS/JS ou rodar os testes de clique (os arquivos compilados já estão no repositório)

### Instalação

1. **Clone o repositório** e deixe-o acessível em `/kolae` no Apache (no XAMPP, `htdocs/kolae`):
```bash
git clone https://github.com/Slengm4n/Kolae.git
```

2. **Dependências PHP:**
```bash
composer install
```

3. **Banco:** crie o banco `kolae_db` (`utf8mb4_unicode_ci`) e importe [`database/schema.sql`](database/schema.sql).

4. **Configuração:** copie `config.example.php` para `config.php` e preencha banco, chaves de criptografia, `JWT_SECRET` e, se quiser enviar e-mails, o bloco `SMTP_*`.

5. **Assets (opcional):**
```bash
npm install
npm run build   # ou npm run watch durante o desenvolvimento
```

6. **Acesse** `http://localhost/kolae` (ou `http://localhost:8080/kolae`, se o Apache estiver na 8080).

### Testes
```bash
php tests/venue_schedule_test.php   # um dos 12 testes PHP (regras do status e da agenda, sem banco)
npm run test:e2e                    # testes de clique no navegador (32 roteiros)
```
Detalhes em [docs/setup.md](docs/setup.md#testes) e [tests/e2e/README.md](tests/e2e/README.md).

---

## ☁️ Deploy

Cada `push` na branch `main` publica na produção (`https://kolae.online`) pelo GitHub Actions:

1. **Testes:** sintaxe de todo o PHP e os testes de `tests/` num banco descartável. **Se algum falhar, a produção não muda.**
2. Dependências (`composer install --no-dev`).
3. Envio dos arquivos por FTP.

Em pull request para a `main`, roda só a etapa de testes (o PR mostra ✓ ou ✗ antes do merge). Mudanças no banco não entram no deploy: os scripts de `database/patches/` são aplicados à mão no phpMyAdmin da produção ([docs/hospedagem.md](docs/hospedagem.md)).

---

## 🔭 Trabalhos futuros

Ficaram de fora da entrega, por decisão, para não arriscar a estabilidade perto do prazo:

* **Entrar com Google** ([proposta](docs/proposta-login-google.md)) e verificação em duas etapas.
* **Cadastro de quadra em 3 passos**, começando pelo essencial ([proposta](docs/proposta-rework-painel.md)).
* **Notificação no celular** para mensagens e pedidos de horário.
* **Partidas com jogadores**: achar gente para completar o time, com o dono aprovando o que entra na agenda ([proposta](docs/proposta-partidas.md)).
* **Kolae 2.0 em Laravel** (branch `v2.0-laravel`), aproveitando o contrato da API, que já segue o formato do Laravel.

Outras ideias em [docs/sugestoes.md](docs/sugestoes.md).

---

## 👥 Equipe

| | Papel |
| :---- | :---- |
| **João Slengman** ([@Slengm4n](https://github.com/Slengm4n)) | Site, API, banco de dados, servidor e deploy |
| **Rafael Lana dos Santos** ([@Thesatiru](https://github.com/Thesatiru)) | App mobile ([kolae-mobile](https://github.com/Thesatiru/kolae-mobile)) |
| **Prof. Jeferson Roberto de Lima** | Orientador |

Trabalho desenvolvido na **FATEC Ferraz de Vasconcelos**, 2026.

---

## 🤝 Contribuição

Fluxo baseado em Pull Requests:

* Uma branch por tarefa (`feat/...`, `fix/...`, `docs/...`, `ci/...`, `chore/...`, `release/...`), com PR para a `main`. A `main` vai direto para produção.
* A `develop` é a **homologação**: a PR entra primeiro nela, que publica em `teste.kolae.online` para conferir, e depois vai para a `main` ([como montar](docs/hospedagem.md#homologação-testekolaeonline)).
* Versionamento [SemVer](https://semver.org/lang/pt-BR/) com tags `vX.Y.Z`: minor para entregas de sprint, patch para correções. Mudanças registradas no [CHANGELOG](CHANGELOG.md).

---

## 📄 Licença

**Todos os direitos reservados** a João Slengman e Rafael Lana dos Santos. O código está público apenas para consulta, avaliação acadêmica e portfólio: copiar, modificar, distribuir ou usar exige autorização por escrito dos autores. Detalhes em [LICENSE](LICENSE).

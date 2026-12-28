-- =====================================================================
-- Anonimiza a cópia da produção usada na homologação (teste.kolae.online)
-- =====================================================================
-- Rodar LOGO DEPOIS de importar a cópia, ANTES de abrir o site de teste.
--
-- O que faz:
--   * Contas (menos as de @manter): nome "Usuário N", e-mail usuarioN@kolae.invalid (o Mailer
--     nunca envia para .invalid, então a homologação não manda e-mail para ninguém real),
--     sem WhatsApp, sem foto e com a senha de teste "teste123".
--   * Apaga sessões, "lembrar de mim", tokens de troca de senha e tentativas de login.
--   * Troca o texto das mensagens do chat e dos pedidos de horário de quem não está em @manter.
--   * O CNPJ continua criptografado (o config.php da homologação usa as mesmas chaves, senão os
--     donos não conseguem gerenciar as quadras).
--
-- TRAVA: só roda num banco com "teste" no nome (ex.: joao5502_kolae_teste). Em qualquer outro
-- banco, inclusive o da produção, todos os comandos são pulados e aparece um aviso.
--
-- Como usar: phpMyAdmin > clicar no banco DE TESTE > aba Importar (ou SQL) > este arquivo.
-- Antes, troque a lista de @manter pelos e-mails das contas que devem continuar como estão.
-- =====================================================================

SET @manter := 'COLOQUE-SEU-EMAIL-AQUI,COLOQUE-O-EMAIL-DO-RAFAEL-AQUI';
SET @senha_teste := '$2y$10$p7R5ZugVeuH8TjuF64hxs.0W8RiZZWw1t.DqhNTD9SacydupbyVq2'; -- teste123

SET @ok := (DATABASE() IS NOT NULL AND DATABASE() LIKE '%teste%');
SELECT IF(@ok, CONCAT('Anonimizando o banco ', DATABASE()),
          CONCAT('PARADO: o banco "', IFNULL(DATABASE(), 'nenhum'), '" não tem "teste" no nome. Nada foi alterado.')) AS aviso;

-- Contas
SET @sql := IF(@ok, CONCAT(
  "UPDATE users SET name = CONCAT('Usuário ', id), email = CONCAT('usuario', id, '@kolae.invalid'),
          whatsapp = NULL, avatar_path = NULL, remember_token = NULL, password = '", @senha_teste, "'
    WHERE NOT FIND_IN_SET(email, @manter)"), "SELECT 'pulado' AS contas");
PREPARE passo FROM @sql; EXECUTE passo; DEALLOCATE PREPARE passo;

-- Sessões e tokens
SET @sql := IF(@ok, 'DELETE FROM user_tokens', "SELECT 'pulado' AS tokens");
PREPARE passo FROM @sql; EXECUTE passo; DEALLOCATE PREPARE passo;
SET @sql := IF(@ok, 'DELETE FROM password_reset_tokens', "SELECT 'pulado' AS troca_de_senha");
PREPARE passo FROM @sql; EXECUTE passo; DEALLOCATE PREPARE passo;
SET @sql := IF(@ok, 'DELETE FROM sessions', "SELECT 'pulado' AS sessoes");
PREPARE passo FROM @sql; EXECUTE passo; DEALLOCATE PREPARE passo;
SET @sql := IF(@ok, 'DELETE FROM login_attempts', "SELECT 'pulado' AS tentativas_de_login");
PREPARE passo FROM @sql; EXECUTE passo; DEALLOCATE PREPARE passo;

-- Conversas e pedidos de quem não está em @manter
SET @sql := IF(@ok,
  "UPDATE messages m JOIN users u ON u.id = m.sender_id SET m.body = CONCAT('Mensagem de teste ', m.id)
    WHERE u.email LIKE '%@kolae.invalid'", "SELECT 'pulado' AS mensagens");
PREPARE passo FROM @sql; EXECUTE passo; DEALLOCATE PREPARE passo;
SET @sql := IF(@ok,
  "UPDATE match_requests r JOIN users u ON u.id = r.user_id SET r.message = NULL, r.response_note = NULL
    WHERE u.email LIKE '%@kolae.invalid'", "SELECT 'pulado' AS pedidos");
PREPARE passo FROM @sql; EXECUTE passo; DEALLOCATE PREPARE passo;

SELECT IF(@ok, CONCAT('Pronto: ', (SELECT COUNT(*) FROM users WHERE email LIKE '%@kolae.invalid'),
          ' contas anonimizadas (senha de todas: teste123); ',
          (SELECT COUNT(*) FROM users WHERE FIND_IN_SET(email, @manter)), ' mantidas.'),
          'Nada foi alterado.') AS resultado;

# Kolae 2.0 (Laravel 13)

Reescrita do Kolae em Laravel, com as mesmas telas, regras, URLs e contrato da API (D68). Plano,
partes e andamento em [`docs/proposta-laravel.md`](../docs/proposta-laravel.md). O site no ar ainda
é o da raiz do repositório.

**Precisa de PHP 8.3 ou 8.4.** No PC de casa: `F:\Programas\php84\php.exe` (separado do XAMPP).

```bash
composer install
cp .env.example .env
php artisan key:generate
php artisan serve
```

**Testes:** precisam de um MySQL/MariaDB com um banco vazio chamado `kolae_v2_teste` (o
`phpunit.xml` sempre usa esse nome, nunca o do `.env`).

```bash
php vendor/bin/phpunit
```

**Banco:** é o mesmo do site atual. Quando o `database/schema.sql` da raiz mudar, copie para
`v2/database/base/schema.sql`; um teste avisa se esquecer.

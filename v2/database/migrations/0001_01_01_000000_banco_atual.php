<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Ponto de partida (D68): o banco do Kolae como ele já é. Num banco vazio (testes, PC novo), cria
 * tudo pelo base/schema.sql. Num banco que já existe (homologação, produção), não muda nada: a
 * migration só fica marcada como aplicada.
 */
return new class extends Migration
{
    public function up(): void
    {
        if (Schema::hasTable('users')) {
            return;
        }
        DB::unprepared(file_get_contents(database_path('base/schema.sql')));
    }

    public function down(): void
    {
        throw new RuntimeException('A migration do banco atual não pode ser desfeita: apagaria os dados do Kolae.');
    }
};

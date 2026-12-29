<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class BancoAtualTest extends TestCase
{
    use RefreshDatabase;

    private function migration(): object
    {
        return require database_path('migrations/0001_01_01_000000_banco_atual.php');
    }

    public function test_copia_do_schema_igual_a_do_site_atual(): void
    {
        $ler = fn (string $f) => str_replace("\r\n", "\n", file_get_contents($f));
        $this->assertSame($ler(base_path('../database/schema.sql')), $ler(database_path('base/schema.sql')),
            'O database/schema.sql mudou: copie para v2/database/base/schema.sql.');
    }

    public function test_banco_vazio_recebe_todas_as_tabelas(): void
    {
        preg_match_all('/CREATE TABLE(?: IF NOT EXISTS)? `(\w+)`/', file_get_contents(database_path('base/schema.sql')), $m);
        $this->assertGreaterThan(20, count($m[1]));
        foreach ($m[1] as $tabela) {
            $this->assertTrue(Schema::hasTable($tabela), "Faltou a tabela $tabela");
        }
    }

    public function test_banco_existente_nao_perde_dados(): void
    {
        DB::table('users')->insert(['name' => 'Dono', 'email' => 'dono@kolae.test', 'password' => 'x', 'birthdate' => '2000-01-01']);
        $this->migration()->up();
        $this->assertSame(1, DB::table('users')->count());
    }

    public function test_migration_nao_pode_ser_desfeita(): void
    {
        $this->expectException(\RuntimeException::class);
        $this->migration()->down();
    }

    public function test_fuso_do_php_e_do_mysql_sao_o_de_brasilia(): void
    {
        $this->assertSame('America/Sao_Paulo', date_default_timezone_get());
        $this->assertSame('-03:00', DB::selectOne('SELECT @@session.time_zone AS tz')->tz);
    }
}

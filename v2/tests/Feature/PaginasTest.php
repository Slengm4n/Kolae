<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class PaginasTest extends TestCase
{
    public function test_pagina_inicial_abre_sem_ser_indexada(): void
    {
        $this->get('/')->assertOk()->assertSee('Kolae 2.0')->assertSee('noindex');
    }

    public function test_up_responde_com_o_banco_no_ar(): void
    {
        $this->get('/up')->assertOk();
    }

    public function test_up_falha_sem_o_banco(): void
    {
        config(['database.connections.mysql.port' => 1]);
        DB::purge('mysql');
        $this->get('/up')->assertStatus(500);
    }
}

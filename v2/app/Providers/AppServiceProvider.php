<?php

namespace App\Providers;

use Illuminate\Foundation\Events\DiagnosingHealth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        //
    }

    public function boot(): void
    {
        // O banco é o mesmo do site atual: migrate:fresh, db:wipe e afins só no PC e nos testes
        DB::prohibitDestructiveCommands(! $this->app->environment('local', 'testing'));

        // GET /up responde 500 se o banco não abrir (confere o deploy inteiro)
        Event::listen(DiagnosingHealth::class, fn () => DB::select('SELECT 1'));
    }
}

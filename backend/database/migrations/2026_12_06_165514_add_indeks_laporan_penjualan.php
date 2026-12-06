<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('transaksi', function (Blueprint $table) {
            $table->index('created_at', 'transaksi_created_at_index');
            $table->index('metode_bayar', 'transaksi_metode_bayar_index');
        });
    }

    public function down(): void
    {
        Schema::table('transaksi', function (Blueprint $table) {
            $table->dropIndex('transaksi_created_at_index');
            $table->dropIndex('transaksi_metode_bayar_index');
        });
    }
};
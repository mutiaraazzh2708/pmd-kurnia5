<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('produk_satuan', function (Blueprint $table) {
            $table->id();
            $table->foreignId('produk_id')->constrained('produk')->cascadeOnDelete();
            $table->string('nama_satuan', 50);
            $table->integer('isi')->default(1);
            $table->decimal('harga_jual', 12, 2);
            $table->decimal('harga_grosir', 12, 2)->nullable();
            $table->timestamps();
        });

        Schema::table('detail_transaksi', function (Blueprint $table) {
            if (!Schema::hasColumn('detail_transaksi', 'nama_satuan')) {
                $table->string('nama_satuan', 50)->nullable()->after('produk_id');
            }
            if (!Schema::hasColumn('detail_transaksi', 'isi_satuan')) {
                $table->integer('isi_satuan')->default(1)->after('nama_satuan');
            }
        });
    }

    public function down(): void
    {
        Schema::table('detail_transaksi', function (Blueprint $table) {
            if (Schema::hasColumn('detail_transaksi', 'isi_satuan')) {
                $table->dropColumn('isi_satuan');
            }
            if (Schema::hasColumn('detail_transaksi', 'nama_satuan')) {
                $table->dropColumn('nama_satuan');
            }
        });

        Schema::dropIfExists('produk_satuan');
    }
};

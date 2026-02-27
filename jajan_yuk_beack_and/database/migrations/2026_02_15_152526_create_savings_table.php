<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
public function up(): void
{
    Schema::create('savings', function (Blueprint $table) {
        $table->id();
        $table->string('name'); // Nama Tabungan (misal: Beli HP)
        $table->decimal('target_amount', 15, 2); // Target (misal: 5000000)
        $table->decimal('current_amount', 15, 2)->default(0); // Yang sudah terkumpul (Default 0)
        $table->timestamps();
    });
}

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('savings');
    }
};

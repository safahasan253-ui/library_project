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
    Schema::create('books', function (Blueprint $table) {
        $table->id();

        $table->string('name');

        $table->foreignId('category_id')
              ->constrained('categories')
              ->restrictOnDelete();

        $table->string('author');

        $table->unsignedInteger('quantity');

        $table->decimal('price', 10, 2);

        $table->text('description')->nullable();

        $table->timestamps();
    });
}
    public function down(): void
    {
        Schema::dropIfExists('books');
    }
};

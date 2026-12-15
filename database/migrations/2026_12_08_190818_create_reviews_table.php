
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('reviews', function (Blueprint $table) {
            $table->id();

            // المستخدم الذي أضاف التقييم
            $table->foreignId('user_id')
                ->constrained()
                ->cascadeOnDelete();

            // الكتاب الذي تم تقييمه
            $table->foreignId('book_id')
                ->constrained()
                ->cascadeOnDelete();

            // عدد النجوم من 1 إلى 5
            $table->unsignedTinyInteger('rating');

            // التعليق اختياري
            $table->text('comment')->nullable();

            // منع المستخدم من تقييم الكتاب نفسه أكثر من مرة
            $table->unique(['user_id', 'book_id']);

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('reviews');
    }
};

<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropUnique('users_email_unique');
            $table->dropColumn('email');
            $table->dropColumn('email_verified_at');

            $table->string('phone')->unique()->after('name');

            $table->enum('role', ['owner', 'borrower'])->after('password');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn('phone');
            $table->dropColumn('role');

            $table->string('email')->unique();
            $table->timestamp('email_verified_at')->nullable();
        });
    }
};
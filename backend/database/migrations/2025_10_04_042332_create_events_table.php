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
        Schema::create('events', function (Blueprint $table) {
            $table->id();
            $table->uuid('uuid')->unique();
            $table->foreignId('organizer_id')->constrained('users')->onDelete('cascade');
            $table->string('title');
            $table->text('description')->nullable();
            $table->string('activity_type', 100);
            $table->decimal('location_lat', 10, 8);
            $table->decimal('location_lng', 11, 8);
            $table->string('location_name');
            $table->enum('status', ['draft', 'voting', 'scheduled', 'completed', 'cancelled'])->default('draft');
            $table->date('final_date')->nullable();
            $table->time('final_start_time')->nullable();
            $table->time('final_end_time')->nullable();
            $table->timestamps();
            $table->softDeletes();

            $table->index('organizer_id');
            $table->index('status');
            $table->index(['location_lat', 'location_lng']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('events');
    }
};

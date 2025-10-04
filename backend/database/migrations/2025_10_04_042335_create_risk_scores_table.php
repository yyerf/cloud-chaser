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
        Schema::create('risk_scores', function (Blueprint $table) {
            $table->id();
            $table->foreignId('event_id')->constrained('events')->onDelete('cascade');
            $table->foreignId('date_proposal_id')->constrained('date_proposals')->onDelete('cascade');
            $table->decimal('overall_score', 5, 2)->comment('0-100');
            $table->decimal('weather_score', 5, 2);
            $table->decimal('comfort_score', 5, 2);
            $table->decimal('safety_score', 5, 2);
            $table->json('factors')->nullable()->comment('Breakdown of risk factors');
            $table->timestamps();

            $table->index('event_id');
            $table->index('overall_score');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('risk_scores');
    }
};

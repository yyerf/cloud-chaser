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
        Schema::create('comfort_profiles', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->onDelete('cascade');
            $table->decimal('temp_min_comfortable', 5, 2)->nullable()->comment('Celsius');
            $table->decimal('temp_max_comfortable', 5, 2)->nullable();
            $table->integer('humidity_max_comfortable')->nullable()->comment('Percentage');
            $table->decimal('wind_max_comfortable', 5, 2)->nullable()->comment('km/h');
            $table->enum('rain_tolerance', ['none', 'light', 'moderate', 'heavy'])->default('light');
            $table->enum('uv_sensitivity', ['low', 'medium', 'high', 'very_high'])->default('medium');
            $table->boolean('prefers_cloud_cover')->default(false);
            $table->timestamps();

            $table->unique('user_id');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('comfort_profiles');
    }
};

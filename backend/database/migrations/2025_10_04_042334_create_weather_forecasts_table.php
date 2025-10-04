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
        Schema::create('weather_forecasts', function (Blueprint $table) {
            $table->id();
            $table->decimal('location_lat', 10, 8);
            $table->decimal('location_lng', 11, 8);
            $table->date('forecast_date');
            $table->integer('forecast_hour')->comment('0-23');
            $table->enum('source', ['openweather', 'nasa_power']);
            $table->decimal('temperature', 5, 2)->nullable();
            $table->decimal('feels_like', 5, 2)->nullable();
            $table->integer('humidity')->nullable();
            $table->decimal('wind_speed', 5, 2)->nullable();
            $table->integer('precipitation_probability')->nullable();
            $table->decimal('uv_index', 4, 2)->nullable();
            $table->integer('cloud_cover')->nullable();
            $table->json('raw_data')->nullable();
            $table->timestamps();

            $table->index(['location_lat', 'location_lng', 'forecast_date']);
            $table->index('source');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('weather_forecasts');
    }
};

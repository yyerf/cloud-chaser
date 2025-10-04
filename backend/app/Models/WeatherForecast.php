<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class WeatherForecast extends Model
{
    use HasFactory;

    /**
     * The attributes that are mass assignable.
     *
     * @var array<string>
     */
    protected $fillable = [
        'location_lat',
        'location_lng',
        'forecast_date',
        'forecast_hour',
        'source',
        'temperature',
        'feels_like',
        'humidity',
        'wind_speed',
        'precipitation_probability',
        'uv_index',
        'cloud_cover',
        'raw_data',
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'location_lat' => 'decimal:8',
            'location_lng' => 'decimal:8',
            'forecast_date' => 'date',
            'temperature' => 'decimal:2',
            'feels_like' => 'decimal:2',
            'wind_speed' => 'decimal:2',
            'uv_index' => 'decimal:2',
            'raw_data' => 'array',
        ];
    }
}

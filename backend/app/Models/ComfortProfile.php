<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ComfortProfile extends Model
{
    use HasFactory;

    /**
     * The attributes that are mass assignable.
     *
     * @var array<string>
     */
    protected $fillable = [
        'user_id',
        'temp_min_comfortable',
        'temp_max_comfortable',
        'humidity_max_comfortable',
        'wind_max_comfortable',
        'rain_tolerance',
        'uv_sensitivity',
        'prefers_cloud_cover',
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'temp_min_comfortable' => 'decimal:2',
            'temp_max_comfortable' => 'decimal:2',
            'wind_max_comfortable' => 'decimal:2',
            'prefers_cloud_cover' => 'boolean',
        ];
    }

    /**
     * Get the user that owns this comfort profile.
     */
    public function user()
    {
        return $this->belongsTo(User::class);
    }
}

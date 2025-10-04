<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class ApiKey extends Model
{
    use HasFactory;

    /**
     * The attributes that are mass assignable.
     *
     * @var array<string>
     */
    protected $fillable = [
        'service_name',
        'key_name',
        'encrypted_key',
        'is_active',
        'rate_limit',
        'last_rotated_at',
        'created_by',
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var list<string>
     */
    protected $hidden = [
        'encrypted_key',
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'is_active' => 'boolean',
            'last_rotated_at' => 'datetime',
        ];
    }

    /**
     * Get the user who created this API key.
     */
    public function creator()
    {
        return $this->belongsTo(User::class, 'created_by');
    }
}

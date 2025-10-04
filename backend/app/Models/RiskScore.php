<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class RiskScore extends Model
{
    use HasFactory;

    /**
     * The attributes that are mass assignable.
     *
     * @var array<string>
     */
    protected $fillable = [
        'event_id',
        'date_proposal_id',
        'overall_score',
        'weather_score',
        'comfort_score',
        'safety_score',
        'factors',
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'overall_score' => 'decimal:2',
            'weather_score' => 'decimal:2',
            'comfort_score' => 'decimal:2',
            'safety_score' => 'decimal:2',
            'factors' => 'array',
        ];
    }

    /**
     * Get the event this risk score belongs to.
     */
    public function event()
    {
        return $this->belongsTo(Event::class);
    }

    /**
     * Get the date proposal this risk score is for.
     */
    public function dateProposal()
    {
        return $this->belongsTo(DateProposal::class);
    }
}

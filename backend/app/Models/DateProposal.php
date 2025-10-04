<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class DateProposal extends Model
{
    use HasFactory;

    /**
     * The attributes that are mass assignable.
     *
     * @var array<string>
     */
    protected $fillable = [
        'event_id',
        'proposed_date',
        'start_time',
        'end_time',
        'created_by',
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'proposed_date' => 'date',
        ];
    }

    /**
     * Get the event this proposal belongs to.
     */
    public function event()
    {
        return $this->belongsTo(Event::class);
    }

    /**
     * Get the user who created this proposal.
     */
    public function creator()
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    /**
     * Get the votes for this date proposal.
     */
    public function votes()
    {
        return $this->hasMany(DateVote::class);
    }

    /**
     * Get the risk scores for this date proposal.
     */
    public function riskScores()
    {
        return $this->hasMany(RiskScore::class);
    }
}

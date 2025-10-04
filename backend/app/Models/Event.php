<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Event extends Model
{
    use HasFactory, SoftDeletes;

    /**
     * The attributes that are mass assignable.
     *
     * @var array<string>
     */
    protected $fillable = [
        'uuid',
        'creator_id',
        'title',
        'description',
        'activity_type',
        'location_lat',
        'location_lng',
        'location_name',
        'status',
        'final_date',
        'final_start_time',
        'final_end_time',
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
            'final_date' => 'date',
        ];
    }

    /**
     * Get the creator (user) of this event.
     */
    public function creator()
    {
        return $this->belongsTo(User::class, 'creator_id');
    }

    /**
     * Get the event participants.
     */
    public function eventParticipants()
    {
        return $this->hasMany(EventParticipant::class);
    }

    /**
     * Get the participants (users) for this event.
     */
    public function participants()
    {
        return $this->belongsToMany(User::class, 'event_participants')
            ->withPivot('status', 'joined_at')
            ->withTimestamps();
    }

    /**
     * Get the date proposals for this event.
     */
    public function dateProposals()
    {
        return $this->hasMany(DateProposal::class);
    }

    /**
     * Get the risk scores for this event.
     */
    public function riskScores()
    {
        return $this->hasMany(RiskScore::class);
    }

    /**
     * Get the feedback for this event.
     */
    public function feedback()
    {
        return $this->hasMany(EventFeedback::class);
    }

    /**
     * Get the messages for this event.
     */
    public function messages()
    {
        return $this->hasMany(EventMessage::class);
    }
}

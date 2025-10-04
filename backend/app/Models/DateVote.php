<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class DateVote extends Model
{
    use HasFactory;

    /**
     * The attributes that are mass assignable.
     *
     * @var array<string>
     */
    protected $fillable = [
        'date_proposal_id',
        'user_id',
        'vote',
    ];

    /**
     * Get the date proposal this vote belongs to.
     */
    public function dateProposal()
    {
        return $this->belongsTo(DateProposal::class);
    }

    /**
     * Get the user who cast this vote.
     */
    public function user()
    {
        return $this->belongsTo(User::class);
    }
}

<?php

namespace App\Http\Controllers;

use App\Models\DateProposal;
use App\Models\DateVote;
use App\Models\Event;
use Illuminate\Http\Request;

class DateProposalController extends Controller
{
    /**
     * List date proposals for an event
     */
    public function index(Request $request, string $eventUuid)
    {
        $event = Event::where('uuid', $eventUuid)->firstOrFail();
        $user = $request->user();

        // Check if user has access (creator or participant)
        $isCreator = $event->creator_id === $user->id;
        $isParticipant = $event->participants->contains('user_id', $user->id);

        if (!$isCreator && !$isParticipant) {
            return response()->json([
                'message' => 'You do not have access to this event',
            ], 403);
        }

        $proposals = DateProposal::where('event_id', $event->id)
            ->with(['creator:id,uuid,name', 'votes'])
            ->orderBy('proposed_date')
            ->get();

        return response()->json([
            'data' => $proposals->map(function ($proposal) use ($user) {
                $userVote = $proposal->votes->firstWhere('user_id', $user->id);

                return [
                    'id' => $proposal->id,
                    'proposed_date' => $proposal->proposed_date,
                    'start_time' => $proposal->start_time,
                    'end_time' => $proposal->end_time,
                    'created_by' => [
                        'uuid' => $proposal->creator->uuid,
                        'name' => $proposal->creator->name,
                    ],
                    'votes_summary' => [
                        'available' => $proposal->votes->where('vote', 'available')->count(),
                        'unavailable' => $proposal->votes->where('vote', 'unavailable')->count(),
                        'preferred' => $proposal->votes->where('vote', 'preferred')->count(),
                        'total' => $proposal->votes->count(),
                    ],
                    'user_vote' => $userVote ? $userVote->vote : null,
                    'created_at' => $proposal->created_at,
                ];
            }),
        ]);
    }

    /**
     * Create a new date proposal (event creator only)
     */
    public function store(Request $request, string $eventUuid)
    {
        $event = Event::where('uuid', $eventUuid)->firstOrFail();

        // Check if user is the event creator
        if ($event->creator_id !== $request->user()->id) {
            return response()->json([
                'message' => 'Only the event creator can create date proposals',
            ], 403);
        }

        $validated = $request->validate([
            'proposed_date' => ['required', 'date', 'after_or_equal:today'],
            'start_time' => ['nullable', 'date_format:H:i'],
            'end_time' => ['nullable', 'date_format:H:i', 'after:start_time'],
        ]);

        // Check if proposal already exists for this date
        $existingProposal = DateProposal::where('event_id', $event->id)
            ->where('proposed_date', $validated['proposed_date'])
            ->first();

        if ($existingProposal) {
            return response()->json([
                'message' => 'A proposal for this date already exists',
            ], 409);
        }

        $proposal = DateProposal::create([
            'event_id' => $event->id,
            'proposed_date' => $validated['proposed_date'],
            'start_time' => $validated['start_time'] ?? null,
            'end_time' => $validated['end_time'] ?? null,
            'created_by' => $request->user()->id,
        ]);

        return response()->json([
            'data' => [
                'id' => $proposal->id,
                'proposed_date' => $proposal->proposed_date,
                'start_time' => $proposal->start_time,
                'end_time' => $proposal->end_time,
                'created_by' => [
                    'uuid' => $request->user()->uuid,
                    'name' => $request->user()->name,
                ],
                'created_at' => $proposal->created_at,
            ],
        ], 201);
    }

    /**
     * Vote on a date proposal (all authenticated users)
     */
    public function vote(Request $request, int $proposalId)
    {
        $proposal = DateProposal::with('event')->findOrFail($proposalId);
        $user = $request->user();

        // Check if user has access to the event
        $isCreator = $proposal->event->creator_id === $user->id;
        $isParticipant = $proposal->event->participants->contains('user_id', $user->id);

        if (!$isCreator && !$isParticipant) {
            return response()->json([
                'message' => 'You do not have access to vote on this proposal',
            ], 403);
        }

        $validated = $request->validate([
            'vote' => ['required', 'in:available,unavailable,preferred'],
        ]);

        // Update or create vote
        $vote = DateVote::updateOrCreate(
            [
                'date_proposal_id' => $proposalId,
                'user_id' => $user->id,
            ],
            [
                'vote' => $validated['vote'],
            ]
        );

        return response()->json([
            'data' => [
                'date_proposal_id' => $proposalId,
                'vote' => $vote->vote,
                'date' => $proposal->proposed_date,
                'updated_at' => $vote->updated_at,
            ],
        ]);
    }

    /**
     * Delete a date proposal (event creator only)
     */
    public function destroy(Request $request, string $eventUuid, int $proposalId)
    {
        $event = Event::where('uuid', $eventUuid)->firstOrFail();
        $proposal = DateProposal::where('id', $proposalId)
            ->where('event_id', $event->id)
            ->firstOrFail();

        // Check if user is the event creator
        if ($event->creator_id !== $request->user()->id) {
            return response()->json([
                'message' => 'Only the event creator can delete date proposals',
            ], 403);
        }

        $proposal->delete();

        return response()->json([
            'message' => 'Date proposal deleted successfully',
        ]);
    }
}

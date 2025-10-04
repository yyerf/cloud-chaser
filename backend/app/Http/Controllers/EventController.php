<?php

namespace App\Http\Controllers;

use App\Models\Event;
use App\Models\EventMessage;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class EventController extends Controller
{
    /**
     * Display a listing of events (user's own events)
     */
    public function index(Request $request)
    {
        $user = $request->user();

        // Get events where user is creator or participant
        $events = Event::where(function ($query) use ($user) {
            $query->where('creator_id', $user->id)
                ->orWhereHas('participants', function ($q) use ($user) {
                    $q->where('user_id', $user->id);
                });
        })
            ->with(['creator:id,uuid,name', 'participants'])
            ->latest()
            ->get();

        return response()->json([
            'data' => $events->map(function ($event) use ($user) {
                return [
                    'uuid' => $event->uuid,
                    'title' => $event->title,
                    'description' => $event->description,
                    'activity_type' => $event->activity_type,
                    'location' => [
                        'lat' => $event->location_lat,
                        'lng' => $event->location_lng,
                        'name' => $event->location_name,
                    ],
                    'status' => $event->status,
                    'final_date' => $event->final_date,
                    'final_start_time' => $event->final_start_time,
                    'final_end_time' => $event->final_end_time,
                    'creator' => [
                        'uuid' => $event->creator->uuid,
                        'name' => $event->creator->name,
                    ],
                    'is_creator' => $event->creator_id === $user->id,
                    'participants_count' => $event->participants->count(),
                    'created_at' => $event->created_at,
                    'updated_at' => $event->updated_at,
                ];
            }),
        ]);
    }

    /**
     * Store a newly created event (any authenticated user)
     */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'title' => ['required', 'string', 'max:255'],
            'description' => ['nullable', 'string'],
            'activity_type' => ['required', 'string', 'max:100'],
            'location.lat' => ['required', 'numeric', 'between:-90,90'],
            'location.lng' => ['required', 'numeric', 'between:-180,180'],
            'location.name' => ['required', 'string', 'max:255'],
            'final_date' => ['nullable', 'date'],
            'final_start_time' => ['nullable', 'date_format:H:i'],
            'final_end_time' => ['nullable', 'date_format:H:i'],
        ]);

        $event = Event::create([
            'uuid' => Str::uuid(),
            'creator_id' => $request->user()->id,
            'title' => $validated['title'],
            'description' => $validated['description'] ?? null,
            'activity_type' => $validated['activity_type'],
            'location_lat' => $validated['location']['lat'],
            'location_lng' => $validated['location']['lng'],
            'location_name' => $validated['location']['name'],
            'status' => 'draft',
            'final_date' => $validated['final_date'] ?? null,
            'final_start_time' => $validated['final_start_time'] ?? null,
            'final_end_time' => $validated['final_end_time'] ?? null,
        ]);

        return response()->json([
            'data' => [
                'uuid' => $event->uuid,
                'title' => $event->title,
                'description' => $event->description,
                'activity_type' => $event->activity_type,
                'location' => [
                    'lat' => $event->location_lat,
                    'lng' => $event->location_lng,
                    'name' => $event->location_name,
                ],
                'status' => $event->status,
                'creator' => [
                    'uuid' => $request->user()->uuid,
                    'name' => $request->user()->name,
                ],
                'created_at' => $event->created_at,
            ],
        ], 201);
    }

    /**
     * Display the specified event
     */
    public function show(Request $request, string $uuid)
    {
        $event = Event::where('uuid', $uuid)->with(['creator', 'participants'])->firstOrFail();
        $user = $request->user();

        // Check if user has access (creator or participant)
        $isCreator = $event->creator_id === $user->id;
        $isParticipant = $event->participants->contains('id', $user->id);

        // Allow access if user is creator OR participant
        if (!$isCreator && !$isParticipant) {
            return response()->json([
                'message' => 'You do not have access to this event',
            ], 403);
        }

        return response()->json([
            'data' => [
                'uuid' => $event->uuid,
                'title' => $event->title,
                'description' => $event->description,
                'activity_type' => $event->activity_type,
                'location' => [
                    'lat' => $event->location_lat,
                    'lng' => $event->location_lng,
                    'name' => $event->location_name,
                ],
                'status' => $event->status,
                'final_date' => $event->final_date,
                'final_start_time' => $event->final_start_time,
                'final_end_time' => $event->final_end_time,
                'creator' => [
                    'uuid' => $event->creator->uuid,
                    'name' => $event->creator->name,
                    'email' => $event->creator->email,
                ],
                'participants' => $event->participants->map(function ($participant) {
                    return [
                        'id' => $participant->id,
                        'uuid' => $participant->uuid,
                        'name' => $participant->name,
                        'email' => $participant->email,
                        'status' => $participant->pivot->status ?? 'accepted',
                        'joined_at' => $participant->pivot->joined_at ?? null,
                    ];
                }),
                'is_creator' => $isCreator,
                'created_at' => $event->created_at,
                'updated_at' => $event->updated_at,
            ],
        ]);
    }

    /**
     * Update the specified event (creator only)
     */
    public function update(Request $request, string $uuid)
    {
        $event = Event::where('uuid', $uuid)->firstOrFail();

        // Check if user is the creator
        if ($event->creator_id !== $request->user()->id) {
            return response()->json([
                'message' => 'Only the event creator can update this event',
            ], 403);
        }

        $validated = $request->validate([
            'title' => ['sometimes', 'string', 'max:255'],
            'description' => ['nullable', 'string'],
            'activity_type' => ['sometimes', 'string', 'max:100'],
            'location.lat' => ['sometimes', 'numeric', 'between:-90,90'],
            'location.lng' => ['sometimes', 'numeric', 'between:-180,180'],
            'location.name' => ['sometimes', 'string', 'max:255'],
            'status' => ['sometimes', 'in:draft,voting,scheduled,completed,cancelled'],
            'final_date' => ['nullable', 'date'],
            'final_start_time' => ['nullable', 'date_format:H:i'],
            'final_end_time' => ['nullable', 'date_format:H:i'],
        ]);

        // Update location fields if provided
        if (isset($validated['location'])) {
            if (isset($validated['location']['lat'])) {
                $event->location_lat = $validated['location']['lat'];
            }
            if (isset($validated['location']['lng'])) {
                $event->location_lng = $validated['location']['lng'];
            }
            if (isset($validated['location']['name'])) {
                $event->location_name = $validated['location']['name'];
            }
            unset($validated['location']);
        }

        $event->update($validated);

        return response()->json([
            'data' => [
                'uuid' => $event->uuid,
                'title' => $event->title,
                'description' => $event->description,
                'activity_type' => $event->activity_type,
                'location' => [
                    'lat' => $event->location_lat,
                    'lng' => $event->location_lng,
                    'name' => $event->location_name,
                ],
                'status' => $event->status,
                'final_date' => $event->final_date,
                'final_start_time' => $event->final_start_time,
                'final_end_time' => $event->final_end_time,
                'updated_at' => $event->updated_at,
            ],
        ]);
    }

    /**
     * Remove the specified event (creator only)
     */
    public function destroy(Request $request, string $uuid)
    {
        $event = Event::where('uuid', $uuid)->firstOrFail();

        // Check if user is the creator
        if ($event->creator_id !== $request->user()->id) {
            return response()->json([
                'message' => 'Only the event creator can delete this event',
            ], 403);
        }

        $event->delete();

        return response()->json([
            'message' => 'Event deleted successfully',
        ]);
    }

    /**
     * Join an event as a participant
     */
    public function join(Request $request, string $uuid)
    {
        $event = Event::where('uuid', $uuid)->firstOrFail();
        $user = $request->user();

        // Check if already a participant
        $existingParticipant = $event->participants()->where('user_id', $user->id)->first();

        if ($existingParticipant) {
            return response()->json([
                'message' => 'You are already a participant of this event',
            ], 400);
        }

        // Add user as participant
        $event->participants()->attach($user->id, [
            'status' => 'accepted',
            'joined_at' => now(),
        ]);

        return response()->json([
            'message' => 'Successfully joined the event',
            'data' => [
                'event_uuid' => $event->uuid,
                'event_title' => $event->title,
                'joined_at' => now(),
            ],
        ]);
    }

    /**
     * Get messages for an event
     */
    public function messages(Request $request, string $uuid)
    {
        $event = Event::where('uuid', $uuid)->firstOrFail();
        $user = $request->user();

        // Check if user has access
        $isCreator = $event->creator_id === $user->id;
        $isParticipant = $event->participants()->where('user_id', $user->id)->exists();

        if (!$isCreator && !$isParticipant) {
            return response()->json(['message' => 'Access denied'], 403);
        }

        $messages = $event->messages()->with('user:id,name')->latest()->get();

        return response()->json([
            'data' => $messages->map(function ($msg) {
                return [
                    'id' => $msg->id,
                    'message' => $msg->message,
                    'user' => [
                        'id' => $msg->user->id,
                        'name' => $msg->user->name,
                    ],
                    'created_at' => $msg->created_at,
                ];
            }),
        ]);
    }

    /**
     * Send a message to an event
     */
    public function sendMessage(Request $request, string $uuid)
    {
        $event = Event::where('uuid', $uuid)->firstOrFail();
        $user = $request->user();

        // Check if user has access
        $isCreator = $event->creator_id === $user->id;
        $isParticipant = $event->participants()->where('user_id', $user->id)->exists();

        if (!$isCreator && !$isParticipant) {
            return response()->json(['message' => 'Access denied'], 403);
        }

        $validated = $request->validate([
            'message' => ['required', 'string', 'max:1000'],
        ]);

        $message = EventMessage::create([
            'event_id' => $event->id,
            'user_id' => $user->id,
            'message' => $validated['message'],
        ]);

        $message->load('user:id,name');

        return response()->json([
            'data' => [
                'id' => $message->id,
                'message' => $message->message,
                'user' => [
                    'id' => $message->user->id,
                    'name' => $message->user->name,
                ],
                'created_at' => $message->created_at,
            ],
        ], 201);
    }

    /**
     * Get users to add as participants
     */
    public function availableUsers(Request $request, string $uuid)
    {
        $event = Event::where('uuid', $uuid)->firstOrFail();
        $user = $request->user();

        // Only creator can see available users
        if ($event->creator_id !== $user->id) {
            return response()->json(['message' => 'Only creator can add participants'], 403);
        }

        // Get users who are not already participants
        $participantIds = $event->participants()->pluck('user_id')->toArray();
        $participantIds[] = $event->creator_id; // Exclude creator

        $users = User::whereNotIn('id', $participantIds)->select('id', 'name', 'email')->get();

        return response()->json(['data' => $users]);
    }

    /**
     * Add participant to event
     */
    public function addParticipant(Request $request, string $uuid)
    {
        $event = Event::where('uuid', $uuid)->firstOrFail();
        $user = $request->user();

        // Only creator can add participants
        if ($event->creator_id !== $user->id) {
            return response()->json(['message' => 'Only creator can add participants'], 403);
        }

        $validated = $request->validate([
            'user_id' => ['required', 'exists:users,id'],
        ]);

        // Check if already participant
        if ($event->participants()->where('user_id', $validated['user_id'])->exists()) {
            return response()->json(['message' => 'User is already a participant'], 400);
        }

        $event->participants()->attach($validated['user_id'], [
            'status' => 'accepted',
            'joined_at' => now(),
        ]);

        return response()->json(['message' => 'Participant added successfully'], 201);
    }

    /**
     * Remove participant from event
     */
    public function removeParticipant(Request $request, string $uuid, int $userId)
    {
        $event = Event::where('uuid', $uuid)->firstOrFail();
        $user = $request->user();

        // Only creator can remove participants
        if ($event->creator_id !== $user->id) {
            return response()->json(['message' => 'Only creator can remove participants'], 403);
        }

        // Don't allow removing creator
        if ($userId === $event->creator_id) {
            return response()->json(['message' => 'Cannot remove event creator'], 400);
        }

        $event->participants()->detach($userId);

        return response()->json(['message' => 'Participant removed successfully']);
    }
}

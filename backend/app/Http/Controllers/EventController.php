<?php

namespace App\Http\Controllers;

use App\Models\Event;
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

        // Get events where user is organizer or participant
        $events = Event::where(function ($query) use ($user) {
            $query->where('organizer_id', $user->id)
                ->orWhereHas('participants', function ($q) use ($user) {
                    $q->where('user_id', $user->id);
                });
        })
            ->with(['organizer:id,uuid,name', 'participants'])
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
                    'organizer' => [
                        'uuid' => $event->organizer->uuid,
                        'name' => $event->organizer->name,
                    ],
                    'is_organizer' => $event->organizer_id === $user->id,
                    'participants_count' => $event->participants->count(),
                    'created_at' => $event->created_at,
                    'updated_at' => $event->updated_at,
                ];
            }),
        ]);
    }

    /**
     * Store a newly created event (organizer only)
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
        ]);

        $event = Event::create([
            'uuid' => Str::uuid(),
            'organizer_id' => $request->user()->id,
            'title' => $validated['title'],
            'description' => $validated['description'] ?? null,
            'activity_type' => $validated['activity_type'],
            'location_lat' => $validated['location']['lat'],
            'location_lng' => $validated['location']['lng'],
            'location_name' => $validated['location']['name'],
            'status' => 'draft',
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
                'organizer' => [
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
        $event = Event::where('uuid', $uuid)->with(['organizer', 'participants.user'])->firstOrFail();
        $user = $request->user();

        // Check if user has access (organizer or participant)
        $isOrganizer = $event->organizer_id === $user->id;
        $isParticipant = $event->participants->contains('user_id', $user->id);

        if (!$isOrganizer && !$isParticipant) {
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
                'organizer' => [
                    'uuid' => $event->organizer->uuid,
                    'name' => $event->organizer->name,
                    'email' => $event->organizer->email,
                ],
                'participants' => $event->participants->map(function ($participant) {
                    return [
                        'uuid' => $participant->user->uuid,
                        'name' => $participant->user->name,
                        'email' => $participant->user->email,
                        'status' => $participant->status,
                        'joined_at' => $participant->joined_at,
                    ];
                }),
                'is_organizer' => $isOrganizer,
                'created_at' => $event->created_at,
                'updated_at' => $event->updated_at,
            ],
        ]);
    }

    /**
     * Update the specified event (organizer only)
     */
    public function update(Request $request, string $uuid)
    {
        $event = Event::where('uuid', $uuid)->firstOrFail();

        // Check if user is the organizer
        if ($event->organizer_id !== $request->user()->id) {
            return response()->json([
                'message' => 'Only the organizer can update this event',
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
     * Remove the specified event (organizer only)
     */
    public function destroy(Request $request, string $uuid)
    {
        $event = Event::where('uuid', $uuid)->firstOrFail();

        // Check if user is the organizer
        if ($event->organizer_id !== $request->user()->id) {
            return response()->json([
                'message' => 'Only the organizer can delete this event',
            ], 403);
        }

        $event->delete();

        return response()->json([
            'message' => 'Event deleted successfully',
        ]);
    }
}

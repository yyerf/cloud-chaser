<?php

namespace App\Http\Controllers;

use App\Models\ComfortProfile;
use Illuminate\Http\Request;

class ComfortProfileController extends Controller
{
    /**
     * Get user's comfort profile
     */
    public function show(Request $request)
    {
        $profile = ComfortProfile::where('user_id', $request->user()->id)->first();

        if (!$profile) {
            return response()->json([
                'message' => 'No comfort profile found',
            ], 404);
        }

        return response()->json([
            'data' => [
                'temp_min_comfortable' => $profile->temp_min_comfortable,
                'temp_max_comfortable' => $profile->temp_max_comfortable,
                'humidity_max_comfortable' => $profile->humidity_max_comfortable,
                'wind_max_comfortable' => $profile->wind_max_comfortable,
                'rain_tolerance' => $profile->rain_tolerance,
                'uv_sensitivity' => $profile->uv_sensitivity,
                'prefers_cloud_cover' => $profile->prefers_cloud_cover,
                'created_at' => $profile->created_at,
                'updated_at' => $profile->updated_at,
            ],
        ]);
    }

    /**
     * Create comfort profile
     */
    public function store(Request $request)
    {
        // Check if profile already exists
        $existingProfile = ComfortProfile::where('user_id', $request->user()->id)->first();

        if ($existingProfile) {
            return response()->json([
                'message' => 'Comfort profile already exists. Use PUT to update.',
            ], 409);
        }

        $validated = $request->validate([
            'temp_min_comfortable' => ['nullable', 'numeric', 'between:-50,50'],
            'temp_max_comfortable' => ['nullable', 'numeric', 'between:-50,50', 'gt:temp_min_comfortable'],
            'humidity_max_comfortable' => ['nullable', 'integer', 'between:0,100'],
            'wind_max_comfortable' => ['nullable', 'numeric', 'between:0,200'],
            'rain_tolerance' => ['nullable', 'in:none,light,moderate,heavy'],
            'uv_sensitivity' => ['nullable', 'in:low,medium,high,very_high'],
            'prefers_cloud_cover' => ['nullable', 'boolean'],
        ]);

        $profile = ComfortProfile::create([
            'user_id' => $request->user()->id,
            'temp_min_comfortable' => $validated['temp_min_comfortable'] ?? null,
            'temp_max_comfortable' => $validated['temp_max_comfortable'] ?? null,
            'humidity_max_comfortable' => $validated['humidity_max_comfortable'] ?? null,
            'wind_max_comfortable' => $validated['wind_max_comfortable'] ?? null,
            'rain_tolerance' => $validated['rain_tolerance'] ?? 'light',
            'uv_sensitivity' => $validated['uv_sensitivity'] ?? 'medium',
            'prefers_cloud_cover' => $validated['prefers_cloud_cover'] ?? false,
        ]);

        return response()->json([
            'data' => [
                'temp_min_comfortable' => $profile->temp_min_comfortable,
                'temp_max_comfortable' => $profile->temp_max_comfortable,
                'humidity_max_comfortable' => $profile->humidity_max_comfortable,
                'wind_max_comfortable' => $profile->wind_max_comfortable,
                'rain_tolerance' => $profile->rain_tolerance,
                'uv_sensitivity' => $profile->uv_sensitivity,
                'prefers_cloud_cover' => $profile->prefers_cloud_cover,
                'created_at' => $profile->created_at,
            ],
        ], 201);
    }

    /**
     * Update comfort profile
     */
    public function update(Request $request)
    {
        $profile = ComfortProfile::where('user_id', $request->user()->id)->first();

        if (!$profile) {
            return response()->json([
                'message' => 'No comfort profile found. Use POST to create one.',
            ], 404);
        }

        $validated = $request->validate([
            'temp_min_comfortable' => ['nullable', 'numeric', 'between:-50,50'],
            'temp_max_comfortable' => ['nullable', 'numeric', 'between:-50,50'],
            'humidity_max_comfortable' => ['nullable', 'integer', 'between:0,100'],
            'wind_max_comfortable' => ['nullable', 'numeric', 'between:0,200'],
            'rain_tolerance' => ['nullable', 'in:none,light,moderate,heavy'],
            'uv_sensitivity' => ['nullable', 'in:low,medium,high,very_high'],
            'prefers_cloud_cover' => ['nullable', 'boolean'],
        ]);

        // Validate temp_max > temp_min if both are provided
        if (isset($validated['temp_min_comfortable']) && isset($validated['temp_max_comfortable'])) {
            if ($validated['temp_max_comfortable'] <= $validated['temp_min_comfortable']) {
                return response()->json([
                    'message' => 'temp_max_comfortable must be greater than temp_min_comfortable',
                    'errors' => [
                        'temp_max_comfortable' => ['The temp max comfortable must be greater than temp min comfortable.'],
                    ],
                ], 422);
            }
        }

        $profile->update($validated);

        return response()->json([
            'data' => [
                'temp_min_comfortable' => $profile->temp_min_comfortable,
                'temp_max_comfortable' => $profile->temp_max_comfortable,
                'humidity_max_comfortable' => $profile->humidity_max_comfortable,
                'wind_max_comfortable' => $profile->wind_max_comfortable,
                'rain_tolerance' => $profile->rain_tolerance,
                'uv_sensitivity' => $profile->uv_sensitivity,
                'prefers_cloud_cover' => $profile->prefers_cloud_cover,
                'updated_at' => $profile->updated_at,
            ],
        ]);
    }
}

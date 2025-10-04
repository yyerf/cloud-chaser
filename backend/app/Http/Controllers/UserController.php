<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;

class UserController extends Controller
{
    /**
     * Get all users
     */
    public function index(Request $request)
    {
        $currentUserId = $request->user()->id;

        $users = User::where('id', '!=', $currentUserId)
            ->select('id', 'name', 'email')
            ->get();

        return response()->json([
            'data' => $users,
        ]);
    }
}

<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;

class UserController extends Controller
{
    /**
     * List borrowers and search by name, phone or email.
     */
    public function index(Request $request)
    {
        $query = User::where('role', 'borrower');

        if ($request->filled('q')) {
            $search = trim($request->q);

            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                    ->orWhere('phone', 'like', "%{$search}%")
                    ->orWhere('email', 'like', "%{$search}%");
            });
        }

        $users = $query
            ->latest()
            ->get([
                'id',
                'name',
                'phone',
                'email',
                'created_at',
                'is_active',
            ])
            ->map(function ($user) {
                return [
                    'id' => $user->id,
                    'name' => $user->name,
                    'phone' => $user->phone,
                    'email' => $user->email,
                    'created_at' => $user->created_at,
                    'active' => (bool) $user->is_active,
                ];
            });

        return response()->json([
            'status' => true,
            'data' => $users,
        ]);
    }

    /**
     * Activate or deactivate a borrower.
     */
    public function toggle(Request $request, $id)
    {
        $validated = $request->validate([
            'active' => 'required|boolean',
        ]);

        $user = User::where('role', 'borrower')->find($id);

        if (!$user) {
            return response()->json([
                'status' => false,
                'message' => 'Borrower not found.',
            ], 404);
        }

        $user->is_active = $validated['active'];
        $user->save();

        // Revoke existing API tokens when account is deactivated.
        if (!$user->is_active) {
            $user->tokens()->delete();
        }

        return response()->json([
            'status' => true,
            'message' => $user->is_active
                ? 'Account activated successfully.'
                : 'Account deactivated successfully.',
            'data' => [
                'id' => $user->id,
                'active' => (bool) $user->is_active,
            ],
        ]);
    }
}

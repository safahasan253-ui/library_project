<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Favorite;
use App\Models\Book;

class FavoriteController extends Controller
{
    // Display user's favorites
    public function index(Request $request)
    {
        $favorites = $request->user()
            ->favorites()
            ->with('book')
            ->get();

        return response()->json([
            'status' => true,
            'data' => $favorites
        ]);
    }

    // Add book to favorites
    public function store(Request $request)
    {
        $validated = $request->validate([
            'book_id' => 'required|exists:books,id'
        ]);

        $favorite = $request->user()
            ->favorites()
            ->firstOrCreate([
                'book_id' => $validated['book_id']
            ]);

        if (!$favorite->wasRecentlyCreated) {
            return response()->json([
                'status' => false,
                'message' => 'Book already exists in favorites.'
            ], 409);
        }

        return response()->json([
            'status' => true,
            'message' => 'Book added to favorites successfully.',
            'data' => $favorite->load('book')
        ], 201);
    }

    // Remove book from favorites
    public function destroy(Request $request, $id)
    {
        $favorite = $request->user()
            ->favorites()
            ->find($id);

        if (!$favorite) {
            return response()->json([
                'status' => false,
                'message' => 'Favorite not found.'
            ], 404);
        }

        $favorite->delete();

        return response()->json([
            'status' => true,
            'message' => 'Book removed from favorites successfully.'
        ]);
    }
}

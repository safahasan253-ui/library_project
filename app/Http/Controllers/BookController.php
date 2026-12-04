<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Book;


class BookController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index(Request $request)
{
    $request->validate([
        'search' => 'nullable|string',
        'category_id' => 'nullable|integer|exists:categories,id',
        'available_only' => 'nullable|boolean'
    ]);

    $books = Book::with('category')
        ->when($request->search, function ($query, $search) {
            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', '%' . $search . '%')
                  ->orWhere('author', 'like', '%' . $search . '%');
            });
        })
        ->when($request->category_id, function ($query, $categoryId) {
            $query->where('category_id', $categoryId);
        })
        ->when($request->available_only, function ($query) {
            $query->where('quantity', '>', 0);
        })
        ->get();

    return response()->json([
        'status' => true,
        'data' => $books
    ]);
}

    /**
     * Show the form for creating a new resource.
     */

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
{
    $validated = $request->validate([
        'name' => 'required|string|max:255',
        'category_id' => 'required|exists:categories,id',
        'author' => 'required|string|max:255',
        'quantity' => 'required|integer|min:0',
        'price' => 'required|numeric|min:0',
        'description' => 'nullable|string',
    ]);

    $book = Book::create($validated);

    return response()->json([
        'status' => true,
        'message' => 'Book created successfully',
        'data' => $book
    ], 201);
}

    /**
     * Display the specified resource.
     */

public function show(string $id)
{
    $book = Book::with('category')->find($id);

    if (!$book) {
        return response()->json([
            'status' => false,
            'message' => 'Book not found'
        ], 404);
    }

    return response()->json([
        'status' => true,
        'data' => $book
    ]);
}


    /**
     * Show the form for editing the specified resource.
     */
    

    /**
     * Update the specified resource in storage.
     */
    
public function update(Request $request, string $id)
{
    $book = Book::find($id);

    if (!$book) {
        return response()->json([
            'status' => false,
            'message' => 'Book not found'
        ], 404);
    }

    $validated = $request->validate([
        'name' => 'sometimes|required|string|max:255',
        'category_id' => 'sometimes|required|exists:categories,id',
        'author' => 'sometimes|required|string|max:255',
        'quantity' => 'sometimes|required|integer|min:0',
        'price' => 'sometimes|required|numeric|min:0',
        'description' => 'sometimes|nullable|string',
    ]);

    $book->update($validated);

    return response()->json([
        'status' => true,
        'message' => 'Book updated successfully',
        'data' => $book
    ]);
}


    /**
     * Remove the specified resource from storage.
     */

public function destroy(string $id)
{
    $book = Book::find($id);

    if (!$book) {
        return response()->json([
            'status' => false,
            'message' => 'Book not found'
        ], 404);
    }

    $book->delete();

    return response()->json([
        'status' => true,
        'message' => 'Book deleted successfully'
    ]);
}

}

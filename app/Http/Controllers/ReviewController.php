<?php

namespace App\Http\Controllers;

use App\Models\Book;
use App\Models\Review;
use Illuminate\Http\Request;

class ReviewController extends Controller
{
    // عرض تقييمات كتاب معين
    public function index(Book $book)
    {
        $reviews = $book->reviews()
            ->with('user:id,name')
            ->latest()
            ->get();

        return response()->json([
            'book_id' => $book->id,
            'average_rating' => $book->reviews()->avg('rating'),
            'reviews_count' => $book->reviews()->count(),
            'reviews' => $reviews,
        ]);
    }

    // إضافة تقييم جديد
    public function store(Request $request, Book $book)
    {
        $validated = $request->validate([
            'rating' => 'required|integer|min:1|max:5',
            'comment' => 'nullable|string|max:1000',
        ]);

        $existingReview = $book->reviews()
            ->where('user_id', $request->user()->id)
            ->exists();

        if ($existingReview) {
            return response()->json([
                'message' => 'You have already reviewed this book.'
            ], 409);
        }

        $review = $book->reviews()->create([
            'user_id' => $request->user()->id,
            'rating' => $validated['rating'],
            'comment' => $validated['comment'] ?? null,
        ]);

        return response()->json([
            'message' => 'Review added successfully.',
            'review' => $review,
        ], 201);
    }

    // تعديل تقييم المستخدم
    public function update(Request $request, Book $book)
    {
        $validated = $request->validate([
            'rating' => 'required|integer|min:1|max:5',
            'comment' => 'nullable|string|max:1000',
        ]);

        $review = $book->reviews()
            ->where('user_id', $request->user()->id)
            ->first();

        if (!$review) {
            return response()->json([
                'message' => 'Review not found.'
            ], 404);
        }

        $review->update($validated);

        return response()->json([
            'message' => 'Review updated successfully.',
            'review' => $review,
        ]);
    }

    // حذف تقييم المستخدم
    public function destroy(Request $request, Book $book)
    {
        $review = $book->reviews()
            ->where('user_id', $request->user()->id)
            ->first();

        if (!$review) {
            return response()->json([
                'message' => 'Review not found.'
            ], 404);
        }

        $review->delete();

        return response()->json([
            'message' => 'Review deleted successfully.'
        ]);
    }
}
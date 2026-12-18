<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\CategoryController;
use App\Http\Controllers\BookController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\FavoriteController;
use App\Http\Controllers\ReviewController;
use App\Http\Controllers\OrderController;

// Register and Login
Route::post('/register', [AuthController::class, 'register']);
Route::post('/verify-email', [AuthController::class, 'verifyEmail']);
Route::post('/login', [AuthController::class, 'login']);

// Logout
Route::post('/logout', [AuthController::class, 'logout'])
    ->middleware('auth:sanctum');

// Public Books Routes
Route::apiResource('books', BookController::class)
    ->only(['index', 'show']);

// Public Categories Routes 
Route::apiResource('categories', CategoryController::class)
    ->only(['index', 'show']);

// Owner Only Routes
Route::middleware(['auth:sanctum', 'role:owner'])->group(function () {

    Route::apiResource('books', BookController::class)
        ->only(['store', 'update', 'destroy']);

    Route::apiResource('categories', CategoryController::class)
        ->only(['store', 'update', 'destroy']);

});

// Authenticated User
Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');

// Favorites Routes
Route::middleware('auth:sanctum')->group(function () {

    Route::get('/favorites', [FavoriteController::class, 'index']);

    Route::post('/favorites', [FavoriteController::class, 'store']);

    Route::delete('/favorites/{id}', [FavoriteController::class, 'destroy']);

});
// Book Reviews Routes

// Public: View book reviews
Route::get('/books/{book}/reviews', [ReviewController::class, 'index']);

// Borrower Only: Add, Update and Delete Reviews
Route::middleware(['auth:sanctum', 'role:borrower'])->group(function () {

    Route::post('/books/{book}/reviews', [ReviewController::class, 'store']);

    Route::put('/books/{book}/reviews', [ReviewController::class, 'update']);

    Route::delete('/books/{book}/reviews', [ReviewController::class, 'destroy']);

});

// Order Routes

// Borrower Only
Route::middleware(['auth:sanctum', 'role:borrower'])->group(function () {

    // Create a new order
    Route::post('/orders', [OrderController::class, 'store']);

    // View borrower's own orders
    Route::get('/my-orders', [OrderController::class, 'myOrders']);

});

// Owner Only
Route::middleware(['auth:sanctum', 'role:owner'])->group(function () {

    // View all orders
    Route::get('/orders', [OrderController::class, 'allOrders']);

    // Update order status
    Route::put('/orders/{id}/status', [OrderController::class, 'updateStatus']);

    // Update payment status
    Route::put('/orders/{id}/payment', [OrderController::class, 'updatePaymentStatus']);

    // View reports
    Route::get('/orders/reports', [OrderController::class, 'reports']);
    Route::get('/users', function (\Illuminate\Http\Request $request) {
    return response()->json([
        'status' => true,
        'data' => \App\Models\User::where('role', 'borrower')
            ->when($request->search, fn ($q, $s) => $q->where('name', 'like', "%$s%")->orWhere('phone', 'like', "%$s%"))
            ->get(['id', 'name', 'phone', 'created_at']),
    ]);
});

});
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/notifications', [OrderController::class, 'myNotifications']);
    Route::put('/notifications/{id}/read', [OrderController::class, 'markNotificationAsRead']);
});

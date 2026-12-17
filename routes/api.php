
<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\CategoryController;
use App\Http\Controllers\BookController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\FavoriteController;
use App\Http\Controllers\ReviewController;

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

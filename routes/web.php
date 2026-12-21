
<?php

use Illuminate\Support\Facades\Route;

Route::get('/', fn () => redirect()->route('login'));

Route::view('/login', 'Authentication')->name('login');

// Owner Dashboard
Route::prefix('owner')->name('owner.')->group(function () {
    Route::view('/', 'Owner.dashboard')->name('dashboard');
    Route::view('/users', 'Owner.users')->name('users');
    Route::view('/books', 'Owner.books')->name('books');
    Route::view('/books/create', 'Owner.book-form')->name('books.create');
    Route::get('/books/{id}/edit', fn ($id) => view('Owner.book-form', ['bookId' => $id]))->name('books.edit');
    Route::view('/orders', 'Owner.orders')->name('orders');
    Route::view('/reports', 'Owner.reports')->name('reports');
});

// Borrower Dashboard
Route::prefix('user')->name('user.')->group(function () {
    Route::view('/', 'User.dashboard')->name('dashboard');
    Route::get('/books/{id}', fn ($id) => view('User.book-details', ['bookId' => $id]))->name('books.show');
    Route::view('/orders/new', 'User.new-order')->name('orders.create');
    Route::view('/orders', 'User.orders')->name('orders');
    Route::view('/favorites', 'User.favorites')->name('favorites');
    Route::view('/reports', 'User.reports')->name('reports');
});

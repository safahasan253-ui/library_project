<?php

namespace Database\Seeders;

use App\Models\Book;
use App\Models\Category;
use App\Models\Favorite;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Review;
use App\Models\User;
use Database\Factories\BookFactory;
use Database\Factories\CategoryFactory;
use Database\Factories\FavoriteFactory;
use Database\Factories\OrderFactory;
use Database\Factories\OrderItemFactory;
use Database\Factories\ReviewFactory;
use Database\Factories\UserFactory;
use Illuminate\Database\Seeder;

/**
 * Mock data for testing the dashboard.
 *   php artisan db:seed --class=MockDataSeeder
 *
 * Logins (password for everyone: "password"):
 *   owner     phone 0900000000
 *   borrower  phone 0911111111   (plus 7 random borrowers)
 * Safe to run twice: the two fixed accounts are created only once; the rest is added again.
 */
class MockDataSeeder extends Seeder
{
    public function run(): void
    {
        // --- users ---------------------------------------------------------------
        User::firstWhere('phone', '0900000000')
            ?? UserFactory::new()->owner()->create(['name' => 'Library Owner', 'phone' => '0900000000', 'email' => 'owner@example.com']);

        User::firstWhere('phone', '0911111111')
            ?? UserFactory::new()->borrower()->create(['name' => 'Test Borrower', 'phone' => '0911111111', 'email' => 'borrower@example.com']);

        UserFactory::new()->borrower()->count(7)->create();
        $borrowers = User::where('role', 'borrower')->get();

        // --- categories + books ----------------------------------------------------
        $categories = collect(['Fiction', 'Science', 'History', 'Technology', 'Children', 'Poetry'])
            ->map(fn ($name) => Category::firstOrCreate(['name' => $name]));

        $books = collect();
        foreach ($categories as $category) {
            $books = $books->merge(BookFactory::new()->count(5)->create(['category_id' => $category->id]));
        }
        $books->random(3)->each->update(['quantity' => 0]);        // a few out-of-stock books

        // --- favorites (no duplicates: the backend returns 409 on duplicates) -------
        foreach ($borrowers as $user) {
            foreach ($books->random(rand(0, 4)) as $book) {
                Favorite::firstOrCreate(['user_id' => $user->id, 'book_id' => $book->id]);
            }
        }

        // --- orders + items ---------------------------------------------------------
        foreach ($borrowers as $user) {
            for ($i = 0; $i < rand(1, 3); $i++) {
                $state = fake()->randomElement(['preparing', 'shipped', 'received']);
                $order = OrderFactory::new()->state([
                    'user_id'        => $user->id,
                    'status'         => $state,
                    'payment_status' => $state === 'preparing' ? 'unpaid' : fake()->randomElement(['paid', 'unpaid']),
                ])->create();

                foreach ($books->random(rand(1, 3)) as $book) {
                    $item = OrderItemFactory::new();
                    if ($state === 'shipped' && fake()->boolean(35)) {
                        $item = $item->overdue();                       // some overdue loans
                    }
                    $item->create(['order_id' => $order->id, 'book_id' => $book->id]);
                }
            }
        }

        // --- reviews (one per user + book, same rule as the controller) --------------
        foreach ($borrowers as $user) {
            foreach ($books->random(rand(0, 3)) as $book) {
                if (! Review::where(['user_id' => $user->id, 'book_id' => $book->id])->exists()) {
                    ReviewFactory::new()->create(['user_id' => $user->id, 'book_id' => $book->id]);
                }
            }
        }
    }
}

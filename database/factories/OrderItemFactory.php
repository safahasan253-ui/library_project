<?php

namespace Database\Factories;

use App\Models\OrderItem;
use Illuminate\Database\Eloquent\Factories\Factory;

/** @extends Factory<OrderItem> */
class OrderItemFactory extends Factory
{
    protected $model = OrderItem::class;

    public function definition(): array
    {
        return [
            'order_id'    => OrderFactory::new(),
            'book_id'     => BookFactory::new(),
            'quantity'    => fake()->numberBetween(1, 2),
            // mostly in the future; the seeder also makes some overdue ones to test the "Overdue" badge
            'return_date' => fake()->dateTimeBetween('+2 days', '+30 days')->format('Y-m-d'),
        ];
    }

    public function overdue(): static
    {
        return $this->state(fn () => ['return_date' => now()->subDays(rand(1, 6))->format('Y-m-d')]);
    }
}

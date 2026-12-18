<?php

namespace Database\Factories;

use App\Models\Order;
use Illuminate\Database\Eloquent\Factories\Factory;

/** @extends Factory<Order> */
class OrderFactory extends Factory
{
    protected $model = Order::class;

    public function definition(): array
    {
        $method = fake()->randomElement(['cash', 'transfer', 'card']);

        return [
            'user_id'           => UserFactory::new()->borrower(),
            'location'          => fake()->address(),
            'payment_method'    => $method,
            'payment_reference' => $method === 'cash' ? null : fake()->bothify('REF-####??'),
            'status'            => 'preparing',     // preparing -> shipped -> received
            'payment_status'    => 'unpaid',        // unpaid -> paid
        ];
    }

    public function shipped(): static  { return $this->state(fn () => ['status' => 'shipped']); }
    public function received(): static { return $this->state(fn () => ['status' => 'received']); }
    public function paid(): static     { return $this->state(fn () => ['payment_status' => 'paid']); }
}

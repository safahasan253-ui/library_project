<?php

namespace Database\Factories;

use App\Models\Book;
use Illuminate\Database\Eloquent\Factories\Factory;

/** @extends Factory<Book> */
class BookFactory extends Factory
{
    protected $model = Book::class;

    public function definition(): array
    {
        return [
            'name'        => ucfirst(fake()->words(rand(2, 4), true)),
            'category_id' => CategoryFactory::new(),          // creates a category unless you pass category_id
            'author'      => fake()->name(),
            'quantity'    => fake()->numberBetween(0, 15),
            'price'       => fake()->randomFloat(2, 3, 60),
            'description' => fake()->paragraph(),
        ];
    }

    public function outOfStock(): static
    {
        return $this->state(fn () => ['quantity' => 0]);
    }
}

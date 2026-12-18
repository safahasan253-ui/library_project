<?php

namespace Database\Factories;

use App\Models\Review;
use Illuminate\Database\Eloquent\Factories\Factory;

/** @extends Factory<Review> */
class ReviewFactory extends Factory
{
    protected $model = Review::class;

    public function definition(): array
    {
        return [
            'user_id' => UserFactory::new()->borrower(),
            'book_id' => BookFactory::new(),
            'rating'  => fake()->numberBetween(1, 5),
            'comment' => fake()->boolean(70) ? fake()->sentence(12) : null,
        ];
    }
}

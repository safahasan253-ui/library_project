<?php

namespace Database\Factories;

use App\Models\Category;
use Illuminate\Database\Eloquent\Factories\Factory;

/** @extends Factory<Category> */
class CategoryFactory extends Factory
{
    protected $model = Category::class;

    public function definition(): array
    {
        // `name` is unique in the categories controller, so keep it unique here too.
        return ['name' => ucfirst(fake()->unique()->words(2, true))];
    }
}

<?php

namespace Database\Factories;

use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

/**
 * @extends Factory<User>
 *
 * Usage in tinker:
 *   \Database\Factories\UserFactory::new()->borrower()->count(5)->create();
 *   \Database\Factories\UserFactory::new()->owner()->create(['phone' => '0900000000']);
 * Every generated user has the password "password" and a verified email, so they can log in.
 */
class UserFactory extends Factory
{
    protected $model = User::class;

    protected static ?string $password;

    public function definition(): array
    {
        return [
            'name'              => fake()->name(),
            'phone'             => '09' . fake()->unique()->numerify('########'),
            'email'             => fake()->unique()->safeEmail(),
            'email_verified_at' => now(),
            'password'          => static::$password ??= Hash::make('password'),
            'role'              => 'borrower',
            'remember_token'    => Str::random(10),
        ];
    }

    public function owner(): static
    {
        return $this->state(fn () => ['role' => 'owner']);
    }

    public function borrower(): static
    {
        return $this->state(fn () => ['role' => 'borrower']);
    }

    public function unverified(): static
    {
        return $this->state(fn () => ['email_verified_at' => null]);
    }
}

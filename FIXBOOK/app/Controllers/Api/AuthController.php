<?php
declare(strict_types=1);

namespace App\Controllers\Api;

use App\Core\ApiResponse;
use App\Models\ApiToken;
use App\Models\ServiceCategory;
use App\Models\User;

final class AuthController extends ApiController
{
    public function register(): void
    {
        $input = $this->body();
        $name = trim((string) ($input['name'] ?? ''));
        $email = strtolower(trim((string) ($input['email'] ?? '')));
        $password = (string) ($input['password'] ?? '');
        $role = (string) ($input['role'] ?? 'customer');
        $service = trim((string) ($input['service'] ?? ''));
        $age = trim((string) ($input['age'] ?? ''));
        $address = trim((string) ($input['address'] ?? ''));
        $phone = trim((string) ($input['phone'] ?? ''));
        $occupation = trim((string) ($input['occupation'] ?? ''));
        $errors = [];

        if ($name === '' || text_length($name) > 150) {
            $errors['name'][] = 'Name must be between 1 and 150 characters.';
        }
        if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 190) {
            $errors['email'][] = 'Enter a valid email address.';
        }
        if (strlen($password) < 8 || strlen($password) > 1024) {
            $errors['password'][] = 'Password must be between 8 and 1,024 characters.';
        }
        if (!in_array($role, ['customer', 'provider'], true)) {
            $errors['role'][] = 'Choose customer or provider.';
        }
        $services = array_column((new ServiceCategory())->all(), 'name');
        if ($role === 'provider' && !in_array($service, $services, true)) {
            $errors['service'][] = 'Choose an existing service category.';
        }
        if ($address === '' || text_length($address) > 250) {
            $errors['address'][] = 'Address is required and must be at most 250 characters.';
        }
        if (!valid_contact_number($phone)) {
            $errors['phone'][] = 'Enter a valid phone number with at least 7 digits.';
        }
        if ($role === 'customer') {
            $validatedAge = filter_var($age, FILTER_VALIDATE_INT);
            if ($validatedAge === false || $validatedAge < 1 || $validatedAge > 120) {
                $errors['age'][] = 'Age must be between 1 and 120.';
            }
            if ($occupation === '' || text_length($occupation) > 150) {
                $errors['occupation'][] = 'Occupation is required and must be at most 150 characters.';
            }
        }

        $users = new User();
        if ($email !== '' && $users->findByEmail($email) !== null) {
            $errors['email'][] = 'An account with that email already exists.';
        }
        if ($errors !== []) {
            $this->failValidation($errors);
        }

        try {
            $userId = $users->create([
                'name' => $name,
                'email' => $email,
                'password' => $password,
                'role' => $role,
                'service' => $role === 'provider' ? $service : '',
                'age' => $role === 'customer' ? $age : '',
                'address' => $address,
                'phone' => $phone,
                'occupation' => $role === 'customer' ? $occupation : '',
            ]);
        } catch (\PDOException $exception) {
            if ($exception->getCode() === '23000') {
                ApiResponse::error('An account with that email already exists.', 409, [
                    'email' => ['This email address is already registered.'],
                ]);
            }
            throw $exception;
        }
        $user = $users->findByEmail($email);
        if ($user === null || (int) $user['id'] !== $userId) {
            throw new \RuntimeException('The new account could not be loaded.');
        }
        $issued = (new ApiToken())->issue($userId);
        ApiResponse::success([
            'user' => ApiData::user($user),
            'access_token' => $issued['access_token'],
            'token_type' => 'Bearer',
            'expires_at' => $issued['expires_at'],
        ], 'Account created.', 201);
    }

    public function login(): void
    {
        $input = $this->body();
        $email = strtolower(trim((string) ($input['email'] ?? '')));
        $password = (string) ($input['password'] ?? '');
        $user = (new User())->findByEmail($email);
        if ($user === null || !password_verify($password, $user['password'])) {
            ApiResponse::error('Email or password is incorrect.', 401);
        }
        $issued = (new ApiToken())->issue((int) $user['id']);
        ApiResponse::success([
            'user' => ApiData::user($user),
            'access_token' => $issued['access_token'],
            'token_type' => 'Bearer',
            'expires_at' => $issued['expires_at'],
        ], 'Signed in.');
    }

    public function logout(): void
    {
        (new ApiToken())->revoke($this->currentTokenHash());
        ApiResponse::success(['revoked' => true], 'Signed out.');
    }

    public function me(): void
    {
        ApiResponse::success(['user' => ApiData::user($this->authenticated())]);
    }
}

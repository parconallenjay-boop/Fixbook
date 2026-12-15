<?php
declare(strict_types=1);

namespace App\Models;

use App\Core\Database;

final class User
{
    public function findByEmail(string $email): ?array
    {
        $statement = Database::connection()->prepare(
            'SELECT id, name, email, password, role, service, age, address, phone, occupation,
                    credentials, profile_picture
             FROM users WHERE email = ? LIMIT 1'
        );
        $statement->execute([$email]);
        $user = $statement->fetch();
        return $user ?: null;
    }

    public function providers(): array
    {
        return Database::connection()->query(
            "SELECT id, name, email, role, service, address, phone, credentials, profile_picture
             FROM users WHERE role = 'provider' ORDER BY name"
        )->fetchAll();
    }

    public function findProvider(string $email): ?array
    {
        $statement = Database::connection()->prepare(
            "SELECT id, name, email, role, service, address, phone, credentials, profile_picture
             FROM users WHERE email = ? AND role = 'provider' LIMIT 1"
        );
        $statement->execute([$email]);
        $provider = $statement->fetch();
        return $provider ?: null;
    }

    public function create(array $user): int
    {
        $statement = Database::connection()->prepare(
            'INSERT INTO users (name, email, password, role, service, age, address, phone, occupation)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)'
        );
        $statement->execute([
            $user['name'],
            $user['email'],
            password_hash($user['password'], PASSWORD_DEFAULT),
            $user['role'],
            $user['service'] ?: null,
            $user['age'] === '' ? null : $user['age'],
            $user['address'],
            $user['phone'],
            $user['occupation'] ?: null,
        ]);
        return (int) Database::connection()->lastInsertId();
    }

    public function updateCustomer(int $id, array $details): void
    {
        $statement = Database::connection()->prepare(
            "UPDATE users SET name = ?, age = ?, address = ?, phone = ?, occupation = ?
             WHERE id = ? AND role = 'customer'"
        );
        $statement->execute([
            $details['name'],
            $details['age'],
            $details['address'],
            $details['phone'],
            $details['occupation'],
            $id,
        ]);
    }

    public function updateProvider(int $id, array $details): void
    {
        $statement = Database::connection()->prepare(
            "UPDATE users SET address = ?, phone = ?, credentials = ?
             WHERE id = ? AND role = 'provider'"
        );
        $statement->execute([$details['address'], $details['phone'], $details['credentials'], $id]);
    }

    public function updateProfilePicture(int $id, string $picture): void
    {
        $statement = Database::connection()->prepare('UPDATE users SET profile_picture = ? WHERE id = ?');
        $statement->execute([$picture, $id]);
    }
}

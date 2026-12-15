<?php
declare(strict_types=1);

namespace App\Controllers\Api;

final class ApiData
{
    public static function user(array $user): array
    {
        unset($user['password']);
        if (isset($user['id'])) {
            $user['id'] = (int) $user['id'];
        }
        if (!empty($user['profile_picture'])) {
            $user['profile_picture_url'] = self::absoluteUrl((string) $user['profile_picture']);
        } else {
            $user['profile_picture_url'] = null;
        }
        return $user;
    }

    public static function expense(array $expense): array
    {
        $expense['id'] = (int) $expense['id'];
        $expense['category_id'] = $expense['category_id'] === null ? null : (int) $expense['category_id'];
        $expense['currency'] = 'PHP';
        return $expense;
    }

    public static function providerCard(array $provider): array
    {
        return [
            'id' => (int) $provider['id'],
            'name' => $provider['name'],
            'email' => $provider['email'],
            'role' => 'provider',
            'service' => $provider['service'],
            'credentials' => $provider['credentials'],
            'profile_picture' => $provider['profile_picture'],
            'profile_picture_url' => !empty($provider['profile_picture'])
                ? self::absoluteUrl((string) $provider['profile_picture'])
                : null,
            'is_booked' => (bool) ($provider['is_booked'] ?? false),
            'average_rating' => $provider['average_rating'] ?? 'No ratings yet',
        ];
    }

    public static function absoluteUrl(string $path): string
    {
        $base = rtrim((string) getenv('APP_URL'), '/');
        if ($base === '') {
            $scheme = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
            $host = (string) ($_SERVER['HTTP_HOST'] ?? 'localhost');
            $directory = str_replace('\\', '/', dirname((string) ($_SERVER['SCRIPT_NAME'] ?? '/')));
            if ($directory === '.' || $directory === '/') {
                $directory = '';
            }
            $base = $scheme . '://' . $host . rtrim($directory, '/');
        }
        return $base . '/' . ltrim($path, '/');
    }
}

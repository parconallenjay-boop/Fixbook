<?php
declare(strict_types=1);

namespace App\Models;

use App\Core\Database;

final class ApiToken
{
    public function issue(int $userId): array
    {
        $days = (int) (getenv('API_TOKEN_TTL_DAYS') ?: 30);
        if ($days < 1 || $days > 365) {
            throw new \RuntimeException('API_TOKEN_TTL_DAYS must be between 1 and 365.');
        }
        $expiresAt = (new \DateTimeImmutable('now', new \DateTimeZone('UTC')))
            ->modify('+' . $days . ' days');
        $token = bin2hex(random_bytes(32));
        $database = Database::connection();
        $database->exec('DELETE FROM api_tokens WHERE expires_at <= UTC_TIMESTAMP()');
        $statement = $database->prepare(
            'INSERT INTO api_tokens (user_id, token_hash, expires_at) VALUES (?, ?, ?)'
        );
        $statement->execute([
            $userId,
            hash('sha256', $token),
            $expiresAt->format('Y-m-d H:i:s'),
        ]);
        return ['access_token' => $token, 'expires_at' => $expiresAt->format(DATE_ATOM)];
    }

    public function resolve(string $token): ?array
    {
        $hash = hash('sha256', $token);
        $statement = Database::connection()->prepare(
            'SELECT t.token_hash, u.id, u.name, u.email, u.role, u.service, u.age, u.address, u.phone,
                    u.occupation, u.credentials, u.profile_picture
             FROM api_tokens t
             JOIN users u ON u.id = t.user_id
             WHERE t.token_hash = ? AND t.expires_at > UTC_TIMESTAMP()
             LIMIT 1'
        );
        $statement->execute([$hash]);
        $record = $statement->fetch();
        if (!$record) {
            return null;
        }
        $touch = Database::connection()->prepare(
            'UPDATE api_tokens SET last_used_at = UTC_TIMESTAMP() WHERE token_hash = ?'
        );
        $touch->execute([$hash]);
        $tokenHash = $record['token_hash'];
        unset($record['token_hash']);
        return ['user' => $record, 'token_hash' => $tokenHash];
    }

    public function revoke(string $tokenHash): void
    {
        $statement = Database::connection()->prepare('DELETE FROM api_tokens WHERE token_hash = ?');
        $statement->execute([$tokenHash]);
    }

    public static function bearerFromRequest(): ?string
    {
        $authorization = (string) ($_SERVER['HTTP_AUTHORIZATION'] ?? $_SERVER['REDIRECT_HTTP_AUTHORIZATION'] ?? '');
        if ($authorization === '' && function_exists('getallheaders')) {
            foreach (getallheaders() as $name => $value) {
                if (strcasecmp((string) $name, 'Authorization') === 0) {
                    $authorization = (string) $value;
                    break;
                }
            }
        }
        if (!preg_match('/^Bearer\s+([a-f0-9]{64})$/i', trim($authorization), $matches)) {
            return null;
        }
        return strtolower($matches[1]);
    }
}

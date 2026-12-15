<?php
declare(strict_types=1);

namespace App\Core;

final class ApiResponse
{
    public static function success(mixed $data = null, string $message = 'OK', int $status = 200): never
    {
        self::send([
            'success' => true,
            'data' => $data,
            'message' => $message,
            'errors' => (object) [],
        ], $status);
    }

    public static function error(
        string $message,
        int $status = 400,
        array $errors = [],
        ?array $data = null
    ): never {
        self::send([
            'success' => false,
            'data' => $data,
            'message' => $message,
            'errors' => (object) $errors,
        ], $status);
    }

    private static function send(array $payload, int $status): never
    {
        http_response_code($status);
        header('Content-Type: application/json; charset=utf-8');
        header('Cache-Control: no-store');
        echo json_encode(
            $payload,
            JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_INVALID_UTF8_SUBSTITUTE
        );
        exit;
    }
}

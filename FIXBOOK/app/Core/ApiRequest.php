<?php
declare(strict_types=1);

namespace App\Core;

final class ApiRequest
{
    private static ?array $decodedBody = null;

    public static function body(): array
    {
        if (self::$decodedBody !== null) {
            return self::$decodedBody;
        }
        $contentType = strtolower((string) ($_SERVER['CONTENT_TYPE'] ?? ''));
        if (str_contains($contentType, 'application/json')) {
            $contents = file_get_contents('php://input');
            $decoded = json_decode($contents === false ? '' : $contents, true);
            if (!is_array($decoded) || (array_is_list($decoded) && $decoded !== [])) {
                ApiResponse::error('Request body must be a valid JSON object.', 400);
            }
            self::$decodedBody = $decoded;
            return self::$decodedBody;
        }
        if ($_POST !== []) {
            self::$decodedBody = $_POST;
            return self::$decodedBody;
        }
        if (in_array($_SERVER['REQUEST_METHOD'] ?? '', ['PUT', 'PATCH'], true)) {
            $contents = file_get_contents('php://input');
            $parsed = [];
            parse_str($contents === false ? '' : $contents, $parsed);
            self::$decodedBody = $parsed;
            return self::$decodedBody;
        }
        self::$decodedBody = [];
        return self::$decodedBody;
    }

    public static function query(string $key, string $default = ''): string
    {
        return trim((string) ($_GET[$key] ?? $default));
    }
}

<?php
declare(strict_types=1);

namespace App\Controllers\Api;

use App\Core\ApiRequest;
use App\Core\ApiResponse;
use App\Models\ApiToken;

abstract class ApiController
{
    private ?array $authentication = null;

    protected function body(): array
    {
        return ApiRequest::body();
    }

    protected function authenticated(?string $role = null): array
    {
        if ($this->authentication === null) {
            $token = ApiToken::bearerFromRequest();
            if ($token === null) {
                ApiResponse::error('A valid Bearer token is required.', 401);
            }
            $this->authentication = (new ApiToken())->resolve($token);
            if ($this->authentication === null) {
                ApiResponse::error('The access token is invalid or expired.', 401);
            }
        }
        $user = $this->authentication['user'];
        if ($role !== null && $user['role'] !== $role) {
            ApiResponse::error('Your account does not have permission for this operation.', 403);
        }
        return $user;
    }

    protected function currentTokenHash(): string
    {
        $this->authenticated();
        return $this->authentication['token_hash'];
    }

    protected function positiveId(string $value, string $label = 'id'): int
    {
        $id = filter_var($value, FILTER_VALIDATE_INT);
        if ($id === false || $id < 1) {
            ApiResponse::error('A valid ' . $label . ' is required.', 400);
        }
        return $id;
    }

    protected function failValidation(array $errors, string $message = 'Please correct the submitted fields.'): never
    {
        ApiResponse::error($message, 422, $errors);
    }
}

<?php
declare(strict_types=1);

namespace App\Controllers\Api;

use App\Core\ApiResponse;
use App\Models\Booking;
use App\Models\Review;
use App\Models\ServiceCategory;
use App\Models\User;

final class CatalogController extends ApiController
{
    public function services(): void
    {
        ApiResponse::success((new ServiceCategory())->all());
    }

    public function providers(): void
    {
        $service = \App\Core\ApiRequest::query('service');
        $bookingModel = new Booking();
        $reviewModel = new Review();
        $providers = (new User())->providers();
        $results = [];
        foreach ($providers as $provider) {
            if ($service !== '' && strcasecmp((string) $provider['service'], $service) !== 0) {
                continue;
            }
            $provider['is_booked'] = $bookingModel->providerIsBooked($provider['email']);
            $provider['average_rating'] = $reviewModel->rating($provider['email']);
            $results[] = ApiData::providerCard($provider);
        }
        ApiResponse::success($results);
    }

    public function provider(string $email): void
    {
        $this->authenticated('customer');
        $provider = (new User())->findProvider(strtolower(trim($email)));
        if ($provider === null) {
            ApiResponse::error('Provider not found.', 404);
        }
        $provider['is_booked'] = (new Booking())->providerIsBooked($provider['email']);
        $provider['average_rating'] = (new Review())->rating($provider['email']);
        ApiResponse::success(ApiData::user($provider));
    }

    public function reviews(string $email): void
    {
        $this->authenticated('customer');
        $provider = (new User())->findProvider(strtolower(trim($email)));
        if ($provider === null) {
            ApiResponse::error('Provider not found.', 404);
        }
        ApiResponse::success([
            'average_rating' => (new Review())->rating($provider['email']),
            'reviews' => (new Review())->forProvider($provider['email']),
        ]);
    }

    public function createService(): void
    {
        $this->authenticated('provider');
        $name = trim((string) ($this->body()['name'] ?? ''));
        if ($name === '' || text_length($name) > 100) {
            $this->failValidation(['name' => ['Category name must be between 1 and 100 characters.']]);
        }
        try {
            (new ServiceCategory())->save(null, $name);
        } catch (\PDOException $exception) {
            if ($exception->getCode() === '23000') {
                ApiResponse::error('A service category with that name already exists.', 409);
            }
            throw $exception;
        }
        $categories = (new ServiceCategory())->all();
        foreach ($categories as $category) {
            if ($category['name'] === $name) {
                ApiResponse::success($category, 'Service category created.', 201);
            }
        }
        throw new \RuntimeException('The new service category could not be loaded.');
    }

    public function updateService(string $id): void
    {
        $this->authenticated('provider');
        $categoryId = $this->positiveId($id, 'service id');
        $model = new ServiceCategory();
        if ($model->find($categoryId) === null) {
            ApiResponse::error('Service category not found.', 404);
        }
        $name = trim((string) ($this->body()['name'] ?? ''));
        if ($name === '' || text_length($name) > 100) {
            $this->failValidation(['name' => ['Category name must be between 1 and 100 characters.']]);
        }
        try {
            $model->save($categoryId, $name);
        } catch (\PDOException $exception) {
            if ($exception->getCode() === '23000') {
                ApiResponse::error('A service category with that name already exists.', 409);
            }
            throw $exception;
        }
        ApiResponse::success($model->find($categoryId), 'Service category updated.');
    }

    public function deleteService(string $id): void
    {
        $this->authenticated('provider');
        $categoryId = $this->positiveId($id, 'service id');
        $model = new ServiceCategory();
        if ($model->find($categoryId) === null) {
            ApiResponse::error('Service category not found.', 404);
        }
        if (!$model->delete($categoryId)) {
            ApiResponse::error(
                'Remove this service from provider profiles before deleting the category.',
                409
            );
        }
        ApiResponse::success(['id' => $categoryId], 'Service category deleted.');
    }
}

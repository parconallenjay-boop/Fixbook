<?php
declare(strict_types=1);

namespace App\Controllers\Api;

use App\Core\ApiResponse;
use App\Models\Booking;
use App\Models\Review;

final class DashboardController extends ApiController
{
    public function show(): void
    {
        $user = $this->authenticated();
        $bookings = (new Booking())->forUser($user);
        $reviewModel = new Review();
        $pending = count(array_filter($bookings, static fn(array $booking): bool => $booking['status'] === 'pending'));
        $completed = count(array_filter($bookings, static fn(array $booking): bool => $booking['status'] === 'completed'));

        ApiResponse::success([
            'user' => ApiData::user($user),
            'summary' => [
                'total_bookings' => count($bookings),
                'pending_bookings' => $pending,
                'completed_bookings' => $completed,
            ],
            'bookings' => array_map(
                fn(array $booking): array => $this->bookingData($booking, $user, $reviewModel),
                $bookings
            ),
            'provider_rating' => $user['role'] === 'provider' ? $reviewModel->rating($user['email']) : null,
            'recent_reviews' => $user['role'] === 'provider'
                ? array_slice($reviewModel->forProvider($user['email']), 0, 3)
                : [],
        ]);
    }

    private function bookingData(array $booking, array $user, Review $reviews): array
    {
        $booking['can_review'] = $user['role'] === 'customer'
            && $booking['status'] === 'completed'
            && !$reviews->hasForBooking($booking['id']);
        return $booking;
    }
}

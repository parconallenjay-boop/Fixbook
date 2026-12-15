<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\Booking;
use App\Models\Review;

final class DashboardController extends Controller
{
    public function index(): void
    {
        $user = $this->requireLogin();
        $bookings = (new Booking())->forUser($user);
        $pendingCount = count(array_filter($bookings, static fn(array $booking): bool => $booking['status'] === 'pending'));
        $completedCount = count(array_filter($bookings, static fn(array $booking): bool => $booking['status'] === 'completed'));
        $reviewModel = new Review();
        $reviews = $user['role'] === 'provider' ? $reviewModel->forProvider($user['email']) : [];
        $reviewedBookingIds = $user['role'] === 'customer'
            ? array_fill_keys($reviewModel->bookingIdsForCustomer($user['email']), true)
            : [];

        $this->render('dashboard/index', [
            'title' => 'Dashboard',
            'user' => $user,
            'bookings' => $bookings,
            'pendingCount' => $pendingCount,
            'completedCount' => $completedCount,
            'reviews' => $reviews,
            'reviewedBookingIds' => $reviewedBookingIds,
            'rating' => $user['role'] === 'provider' ? $reviewModel->rating($user['email']) : '',
        ]);
    }
}

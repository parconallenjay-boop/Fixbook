<?php
declare(strict_types=1);

namespace App\Controllers\Api;

use App\Core\ApiResponse;
use App\Models\Booking;
use App\Models\Review;

final class ReviewController extends ApiController
{
    public function create(string $bookingId): void
    {
        $user = $this->authenticated('customer');
        $booking = (new Booking())->findForCustomer($bookingId, $user['email']);
        if ($booking === null || $booking['status'] !== 'completed') {
            ApiResponse::error('Completed booking not found.', 404);
        }
        $reviewModel = new Review();
        if ($reviewModel->hasForBooking($bookingId)) {
            ApiResponse::error('Feedback has already been submitted for this booking.', 409);
        }
        $input = $this->body();
        $rating = filter_var($input['rating'] ?? null, FILTER_VALIDATE_INT);
        $feedback = trim((string) ($input['feedback'] ?? ''));
        $errors = [];
        if ($rating === false || $rating < 1 || $rating > 5) {
            $errors['rating'][] = 'Rating must be between 1 and 5.';
        }
        if ($feedback === '' || text_length($feedback) > 500) {
            $errors['feedback'][] = 'Feedback must be between 1 and 500 characters.';
        }
        if ($errors !== []) {
            $this->failValidation($errors);
        }
        try {
            $reviewModel->create(
                $bookingId,
                $user['email'],
                $booking['provider_email'],
                (int) $rating,
                $feedback
            );
        } catch (\PDOException $exception) {
            if ($exception->getCode() === '23000') {
                ApiResponse::error('Feedback has already been submitted for this booking.', 409);
            }
            throw $exception;
        }
        ApiResponse::success([
            'booking_id' => $bookingId,
            'provider_email' => $booking['provider_email'],
            'rating' => (int) $rating,
            'feedback' => $feedback,
        ], 'Feedback submitted.', 201);
    }
}

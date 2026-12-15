<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\Booking;
use App\Models\Review;

final class ReviewController extends Controller
{
    public function create(): void
    {
        $user = $this->requireCustomer();
        $bookingId = trim((string) ($_GET['booking'] ?? $_POST['booking_id'] ?? ''));
        $booking = (new Booking())->findForCustomer($bookingId, $user['email']);
        if ($booking === null || $booking['status'] !== 'completed') {
            http_response_code(404);
            $this->render('errors/not-found', ['title' => 'Completed booking not found']);
            return;
        }
        $reviewModel = new Review();
        if ($reviewModel->hasForBooking($bookingId)) {
            http_response_code(400);
            $this->render('errors/not-found', ['title' => 'Feedback already submitted']);
            return;
        }

        $rating = trim((string) ($_POST['rating'] ?? ''));
        $feedback = trim((string) ($_POST['feedback'] ?? ''));
        $errors = [];
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $this->verifyCsrf();
            $score = filter_var($rating, FILTER_VALIDATE_INT);
            if ($score === false || $score < 1 || $score > 5) {
                $errors[] = 'Choose a rating from 1 to 5.';
            }
            if ($feedback === '' || text_length($feedback) > 500) {
                $errors[] = 'Enter feedback of 1–500 characters.';
            }
            if ($errors === []) {
                $reviewModel->create($bookingId, $user['email'], $booking['provider_email'], (int) $score, $feedback);
                flash('success', 'Thank you for sharing your feedback.');
                $this->redirect('/dashboard');
            }
        }
        $this->render('review/create', [
            'title' => 'Leave feedback',
            'booking' => $booking,
            'rating' => $rating,
            'feedback' => $feedback,
            'errors' => $errors,
        ]);
    }
}

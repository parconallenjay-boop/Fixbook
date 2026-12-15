<?php
declare(strict_types=1);

namespace App\Controllers\Api;

use App\Core\ApiResponse;
use App\Models\Booking;
use App\Models\Review;
use App\Models\User;

final class BookingController extends ApiController
{
    public function index(): void
    {
        $user = $this->authenticated();
        $bookings = (new Booking())->forUser($user);
        $reviews = new Review();
        foreach ($bookings as &$booking) {
            $booking['can_review'] = $user['role'] === 'customer'
                && $booking['status'] === 'completed'
                && !$reviews->hasForBooking($booking['id']);
        }
        unset($booking);
        ApiResponse::success($bookings);
    }

    public function show(string $id): void
    {
        $user = $this->authenticated();
        $booking = (new Booking())->findForUser($id, $user);
        if ($booking === null) {
            ApiResponse::error('Booking not found.', 404);
        }
        if ($user['role'] === 'customer') {
            $booking['can_review'] = $booking['status'] === 'completed'
                && !(new Review())->hasForBooking($id);
        }
        ApiResponse::success($booking);
    }

    public function create(): void
    {
        $user = $this->authenticated('customer');
        $input = $this->body();
        $providerEmail = strtolower(trim((string) ($input['provider_email'] ?? '')));
        $date = trim((string) ($input['appointment_date'] ?? ''));
        $time = trim((string) ($input['appointment_time'] ?? ''));
        $location = trim((string) ($input['service_location'] ?? ''));
        $description = trim((string) ($input['description'] ?? ''));
        $paymentMethod = (string) ($input['payment_method'] ?? '');
        $errors = [];
        $provider = (new User())->findProvider($providerEmail);
        if ($provider === null) {
            $errors['provider_email'][] = 'Choose an existing service provider.';
        }
        $appointmentDate = \DateTimeImmutable::createFromFormat('!Y-m-d', $date);
        if ($appointmentDate === false || $appointmentDate->format('Y-m-d') !== $date || $date < date('Y-m-d')) {
            $errors['appointment_date'][] = 'Choose today or a future date.';
        }
        if (!preg_match('/^(?:[01]\d|2[0-3]):[0-5]\d$/', $time)) {
            $errors['appointment_time'][] = 'Choose a valid appointment time.';
        } elseif ($date === date('Y-m-d') && $time <= date('H:i')) {
            $errors['appointment_time'][] = 'Choose a time later today.';
        }
        if ($location === '' || text_length($location) > 250) {
            $errors['service_location'][] = 'Service address is required and must be at most 250 characters.';
        }
        if ($description === '' || text_length($description) > 5000) {
            $errors['description'][] = 'Describe the repair in 1 to 5,000 characters.';
        }
        if (!in_array($paymentMethod, ['GCash', 'Cash'], true)) {
            $errors['payment_method'][] = 'Choose GCash or Cash.';
        }

        $bookingModel = new Booking();
        if ($provider !== null && $date !== '' && $time !== ''
            && $bookingModel->providerHasBookingAt($provider['email'], $date, $time)) {
            $errors['appointment_time'][] = 'The provider already has a pending or accepted booking at that time.';
        }
        if ($errors !== []) {
            $this->failValidation($errors);
        }

        $bookingId = bin2hex(random_bytes(8));
        $bookingModel->create([
            'id' => $bookingId,
            'customer_email' => $user['email'],
            'customer_name' => $user['name'],
            'customer_age' => $user['age'] ?? null,
            'customer_address' => $user['address'] ?? '',
            'customer_phone' => $user['phone'] ?? '',
            'customer_occupation' => $user['occupation'] ?? '',
            'provider_email' => $provider['email'],
            'service' => $provider['service'],
            'appointment_date' => $date,
            'appointment_time' => $time,
            'service_location' => $location,
            'description' => $description,
            'payment_method' => $paymentMethod,
        ]);
        ApiResponse::success(
            $bookingModel->findForUser($bookingId, $user),
            'Appointment request created.',
            201
        );
    }

    public function updateStatus(string $id): void
    {
        $user = $this->authenticated('provider');
        $status = (string) ($this->body()['status'] ?? '');
        $allowedStatuses = ['pending', 'accepted', 'rejected', 'completed', 'cancelled'];
        if (!in_array($status, $allowedStatuses, true)) {
            $this->failValidation(['status' => ['Choose a valid booking status.']]);
        }
        $bookingModel = new Booking();
        if (!$bookingModel->updateStatus($id, $user['email'], $status)) {
            ApiResponse::error('Booking not found.', 404);
        }
        ApiResponse::success(
            $bookingModel->findForUser($id, $user),
            'Booking status updated.'
        );
    }
}

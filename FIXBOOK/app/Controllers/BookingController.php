<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\Booking;
use App\Models\Review;
use App\Models\User;

final class BookingController extends Controller
{
    public function create(): void
    {
        $user = $this->requireCustomer();
        $providerEmail = strtolower(trim((string) ($_GET['provider'] ?? $_POST['provider_email'] ?? '')));
        $provider = (new User())->findProvider($providerEmail);
        $errors = [];
        $date = trim((string) ($_POST['appointment_date'] ?? ''));
        $time = trim((string) ($_POST['appointment_time'] ?? ''));
        $location = trim((string) ($_POST['service_location'] ?? $user['address'] ?? ''));
        $description = trim((string) ($_POST['description'] ?? ''));
        $paymentMethod = (string) ($_POST['payment_method'] ?? '');

        if ($provider === null) {
            http_response_code(404);
            $errors[] = 'That provider could not be found.';
        } elseif ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $this->verifyCsrf();
            $appointmentDate = \DateTimeImmutable::createFromFormat('!Y-m-d', $date);
            if ($appointmentDate === false || $appointmentDate->format('Y-m-d') !== $date || $date < date('Y-m-d')) {
                $errors[] = 'Please choose today or a future date.';
            }
            if (!preg_match('/^(?:[01]\d|2[0-3]):[0-5]\d$/', $time)) {
                $errors[] = 'Please choose an appointment time.';
            } elseif ($date === date('Y-m-d') && $time <= date('H:i')) {
                $errors[] = 'Please choose a time later today.';
            }
            if ($description === '' || text_length($description) > 5000) {
                $errors[] = 'Describe the repair in 1 to 5,000 characters.';
            }
            if ($location === '' || text_length($location) > 250) {
                $errors[] = 'Enter a service address of up to 250 characters.';
            }
            if (!in_array($paymentMethod, ['GCash', 'Cash'], true)) {
                $errors[] = 'Please select GCash or cash payment.';
            }

            $bookingModel = new Booking();
            if ($provider !== null && $date !== '' && $time !== ''
                && $bookingModel->providerHasBookingAt($provider['email'], $date, $time)) {
                $errors[] = 'This provider already has a booking at that date and time. Choose another time.';
            }

            if ($errors === [] && $provider !== null) {
                $bookingModel->create([
                    'id' => bin2hex(random_bytes(8)),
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
                flash('success', 'Your appointment request has been sent.');
                $this->redirect('/dashboard');
            }
        }

        $this->render('booking/index', [
            'title' => 'Book a service',
            'provider' => $provider,
            'errors' => $errors,
            'values' => [
                'appointment_date' => $date,
                'appointment_time' => $time,
                'service_location' => $location,
                'description' => $description,
                'payment_method' => $paymentMethod,
            ],
            'isBooked' => $provider !== null && (new Booking())->providerIsBooked($provider['email']),
            'rating' => $provider !== null ? (new Review())->rating($provider['email']) : '',
        ]);
    }

    public function updateStatus(): void
    {
        $user = $this->requireProvider();
        $this->verifyCsrf();
        $id = (string) ($_POST['booking_id'] ?? '');
        $status = (string) ($_POST['status'] ?? '');
        $allowed = ['pending', 'accepted', 'rejected', 'completed', 'cancelled'];
        if (!in_array($status, $allowed, true)
            || !(new Booking())->updateStatus($id, $user['email'], $status)) {
            http_response_code(400);
            $this->render('errors/not-found', ['title' => 'Booking could not be updated']);
            return;
        }
        flash('success', 'Booking status updated.');
        $this->redirect('/dashboard');
    }
}

<?php
declare(strict_types=1);

namespace App\Models;

use App\Core\Database;

final class Booking
{
    public function forUser(array $user): array
    {
        $column = $user['role'] === 'provider' ? 'provider_email' : 'customer_email';
        $statement = Database::connection()->prepare(
            "SELECT * FROM bookings WHERE {$column} = ? ORDER BY appointment_date DESC, appointment_time DESC"
        );
        $statement->execute([$user['email']]);
        return $statement->fetchAll();
    }

    public function findForCustomer(string $id, string $email): ?array
    {
        $statement = Database::connection()->prepare(
            'SELECT * FROM bookings WHERE id = ? AND customer_email = ? LIMIT 1'
        );
        $statement->execute([$id, $email]);
        $booking = $statement->fetch();
        return $booking ?: null;
    }

    public function findForUser(string $id, array $user): ?array
    {
        $column = $user['role'] === 'provider' ? 'provider_email' : 'customer_email';
        $statement = Database::connection()->prepare(
            "SELECT * FROM bookings WHERE id = ? AND {$column} = ? LIMIT 1"
        );
        $statement->execute([$id, $user['email']]);
        $booking = $statement->fetch();
        return $booking ?: null;
    }

    public function providerHasBookingAt(string $email, string $date, string $time): bool
    {
        $statement = Database::connection()->prepare(
            "SELECT 1 FROM bookings
             WHERE provider_email = ? AND appointment_date = ? AND appointment_time = ?
               AND status IN ('pending', 'accepted') LIMIT 1"
        );
        $statement->execute([$email, $date, $time]);
        return $statement->fetchColumn() !== false;
    }

    public function providerIsBooked(string $email): bool
    {
        $statement = Database::connection()->prepare(
            "SELECT 1 FROM bookings
             WHERE provider_email = ? AND appointment_date >= CURRENT_DATE AND status = 'accepted'
             LIMIT 1"
        );
        $statement->execute([$email]);
        return $statement->fetchColumn() !== false;
    }

    public function create(array $booking): void
    {
        $statement = Database::connection()->prepare(
            'INSERT INTO bookings
                (id, customer_email, customer_name, customer_age, customer_address, customer_phone,
                 customer_occupation, provider_email, service, appointment_date, appointment_time,
                 service_location, description, payment_method, payment_currency, status)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)'
        );
        $statement->execute([
            $booking['id'],
            $booking['customer_email'],
            $booking['customer_name'],
            $booking['customer_age'] ?: null,
            $booking['customer_address'],
            $booking['customer_phone'],
            $booking['customer_occupation'],
            $booking['provider_email'],
            $booking['service'],
            $booking['appointment_date'],
            $booking['appointment_time'],
            $booking['service_location'],
            $booking['description'],
            $booking['payment_method'],
            'PHP',
            'pending',
        ]);
    }

    public function updateStatus(string $id, string $providerEmail, string $status): bool
    {
        $statement = Database::connection()->prepare(
            'UPDATE bookings SET status = ? WHERE id = ? AND provider_email = ?'
        );
        $statement->execute([$status, $id, $providerEmail]);
        if ($statement->rowCount() > 0) {
            return true;
        }
        $check = Database::connection()->prepare(
            'SELECT 1 FROM bookings WHERE id = ? AND provider_email = ? LIMIT 1'
        );
        $check->execute([$id, $providerEmail]);
        return $check->fetchColumn() !== false;
    }
}

<?php
declare(strict_types=1);

namespace App\Models;

use App\Core\Database;

final class Review
{
    public function forProvider(string $email): array
    {
        $statement = Database::connection()->prepare(
            'SELECT id, booking_id, customer_email, provider_email, rating, feedback, created_at
             FROM reviews WHERE provider_email = ? ORDER BY created_at DESC'
        );
        $statement->execute([$email]);
        return $statement->fetchAll();
    }

    public function rating(string $email): string
    {
        $statement = Database::connection()->prepare(
            'SELECT AVG(rating) AS average_rating FROM reviews WHERE provider_email = ?'
        );
        $statement->execute([$email]);
        $average = $statement->fetchColumn();
        return $average === null ? 'No ratings yet' : number_format((float) $average, 1);
    }

    public function hasForBooking(string $bookingId): bool
    {
        $statement = Database::connection()->prepare('SELECT 1 FROM reviews WHERE booking_id = ? LIMIT 1');
        $statement->execute([$bookingId]);
        return $statement->fetchColumn() !== false;
    }

    public function bookingIdsForCustomer(string $email): array
    {
        $statement = Database::connection()->prepare('SELECT booking_id FROM reviews WHERE customer_email = ?');
        $statement->execute([$email]);
        return array_column($statement->fetchAll(), 'booking_id');
    }

    public function create(string $bookingId, string $customerEmail, string $providerEmail, int $rating, string $feedback): void
    {
        $statement = Database::connection()->prepare(
            'INSERT INTO reviews (booking_id, customer_email, provider_email, rating, feedback)
             VALUES (?, ?, ?, ?, ?)'
        );
        $statement->execute([$bookingId, $customerEmail, $providerEmail, $rating, $feedback]);
    }
}

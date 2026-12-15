<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\Review;
use App\Models\User;

final class ProviderController extends Controller
{
    public function show(): void
    {
        $this->requireCustomer();
        $email = strtolower(trim((string) ($_GET['provider'] ?? '')));
        $provider = (new User())->findProvider($email);
        if ($provider === null) {
            http_response_code(404);
            $this->render('errors/not-found', ['title' => 'Provider not found']);
            return;
        }
        $reviews = (new Review())->forProvider($email);
        $this->render('provider/show', [
            'title' => 'Provider profile',
            'provider' => $provider,
            'reviews' => array_slice($reviews, 0, 10),
            'rating' => (new Review())->rating($email),
        ]);
    }

    public function edit(): void
    {
        $user = $this->requireProvider();
        $details = [
            'credentials' => (string) ($user['credentials'] ?? ''),
            'address' => (string) ($user['address'] ?? ''),
            'phone' => (string) ($user['phone'] ?? ''),
        ];
        $errors = [];
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $this->verifyCsrf();
            foreach ($details as $field => $value) {
                $details[$field] = trim((string) ($_POST[$field] ?? ''));
            }
            if (text_length($details['credentials']) > 1000) {
                $errors[] = 'Keep working experience under 1,000 characters.';
            }
            if ($details['address'] === '' || text_length($details['address']) > 250) {
                $errors[] = 'Enter a current address up to 250 characters.';
            }
            if (!valid_contact_number($details['phone'])) {
                $errors[] = 'Enter a valid contact number with at least 7 digits.';
            }
            if ($errors === []) {
                (new User())->updateProvider((int) $user['id'], $details);
                $_SESSION['user'] = array_merge($user, $details);
                flash('success', 'Your provider information has been saved.');
                $this->redirect('/dashboard');
            }
        }
        $reviews = (new Review())->forProvider($user['email']);
        $this->render('provider/edit', [
            'title' => 'Provider information',
            'details' => $details,
            'errors' => $errors,
            'reviews' => array_slice($reviews, 0, 5),
            'rating' => (new Review())->rating($user['email']),
        ]);
    }
}

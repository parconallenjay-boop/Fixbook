<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\User;

final class CustomerController extends Controller
{
    public function edit(): void
    {
        $user = $this->requireCustomer();
        $details = [
            'name' => (string) $user['name'],
            'age' => (string) ($user['age'] ?? ''),
            'address' => (string) ($user['address'] ?? ''),
            'phone' => (string) ($user['phone'] ?? ''),
            'occupation' => (string) ($user['occupation'] ?? ''),
        ];
        $errors = [];

        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $this->verifyCsrf();
            foreach ($details as $field => $value) {
                $details[$field] = trim((string) ($_POST[$field] ?? ''));
            }
            if ($details['name'] === '' || text_length($details['name']) > 150) {
                $errors[] = 'Enter a name of 1–150 characters.';
            }
            $age = filter_var($details['age'], FILTER_VALIDATE_INT);
            if ($age === false || $age < 1 || $age > 120) {
                $errors[] = 'Enter an age between 1 and 120.';
            }
            if ($details['address'] === '' || text_length($details['address']) > 250) {
                $errors[] = 'Enter a current address up to 250 characters.';
            }
            if (!valid_contact_number($details['phone'])) {
                $errors[] = 'Enter a valid contact number with at least 7 digits.';
            }
            if ($details['occupation'] === '' || text_length($details['occupation']) > 150) {
                $errors[] = 'Enter an occupation of up to 150 characters.';
            }
            if ($errors === []) {
                $details['age'] = (string) $age;
                (new User())->updateCustomer((int) $user['id'], $details);
                $_SESSION['user'] = array_merge($user, $details);
                flash('success', 'Your customer details have been saved.');
                $this->redirect('/dashboard');
            }
        }

        $this->render('customer/edit', ['title' => 'Customer details', 'details' => $details, 'errors' => $errors]);
    }
}

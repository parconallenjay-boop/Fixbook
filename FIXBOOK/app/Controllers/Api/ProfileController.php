<?php
declare(strict_types=1);

namespace App\Controllers\Api;

use App\Core\ApiResponse;
use App\Models\Review;
use App\Models\User;

final class ProfileController extends ApiController
{
    public function show(): void
    {
        ApiResponse::success(['user' => ApiData::user($this->authenticated())]);
    }

    public function updateCustomer(): void
    {
        $user = $this->authenticated('customer');
        $input = $this->body();
        $details = [
            'name' => trim((string) ($input['name'] ?? '')),
            'age' => trim((string) ($input['age'] ?? '')),
            'address' => trim((string) ($input['address'] ?? '')),
            'phone' => trim((string) ($input['phone'] ?? '')),
            'occupation' => trim((string) ($input['occupation'] ?? '')),
        ];
        $errors = [];
        if ($details['name'] === '' || text_length($details['name']) > 150) {
            $errors['name'][] = 'Name must be between 1 and 150 characters.';
        }
        $age = filter_var($details['age'], FILTER_VALIDATE_INT);
        if ($age === false || $age < 1 || $age > 120) {
            $errors['age'][] = 'Age must be between 1 and 120.';
        }
        if ($details['address'] === '' || text_length($details['address']) > 250) {
            $errors['address'][] = 'Address is required and must be at most 250 characters.';
        }
        if (!valid_contact_number($details['phone'])) {
            $errors['phone'][] = 'Enter a valid phone number with at least 7 digits.';
        }
        if ($details['occupation'] === '' || text_length($details['occupation']) > 150) {
            $errors['occupation'][] = 'Occupation is required and must be at most 150 characters.';
        }
        if ($errors !== []) {
            $this->failValidation($errors);
        }
        $details['age'] = $age;
        (new User())->updateCustomer((int) $user['id'], $details);
        ApiResponse::success([
            'user' => ApiData::user(array_merge($user, $details)),
        ], 'Customer profile updated.');
    }

    public function updateProvider(): void
    {
        $user = $this->authenticated('provider');
        $input = $this->body();
        $details = [
            'credentials' => trim((string) ($input['credentials'] ?? '')),
            'address' => trim((string) ($input['address'] ?? '')),
            'phone' => trim((string) ($input['phone'] ?? '')),
        ];
        $errors = [];
        if (text_length($details['credentials']) > 1000) {
            $errors['credentials'][] = 'Working experience must be at most 1,000 characters.';
        }
        if ($details['address'] === '' || text_length($details['address']) > 250) {
            $errors['address'][] = 'Address is required and must be at most 250 characters.';
        }
        if (!valid_contact_number($details['phone'])) {
            $errors['phone'][] = 'Enter a valid phone number with at least 7 digits.';
        }
        if ($errors !== []) {
            $this->failValidation($errors);
        }
        (new User())->updateProvider((int) $user['id'], $details);
        ApiResponse::success([
            'user' => ApiData::user(array_merge($user, $details)),
        ], 'Provider profile updated.');
    }

    public function uploadPhoto(): void
    {
        $user = $this->authenticated();
        $photo = $_FILES['photo'] ?? null;
        $allowedTypes = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp'];
        $errors = [];
        $imageInfo = false;

        if (!is_array($photo) || ($photo['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_NO_FILE) {
            $errors['photo'][] = 'Choose a photo to upload.';
        } elseif (($photo['error'] ?? UPLOAD_ERR_NO_FILE) !== UPLOAD_ERR_OK
            || ($photo['size'] ?? PHP_INT_MAX) > 3 * 1024 * 1024
            || !is_uploaded_file((string) ($photo['tmp_name'] ?? ''))) {
            $errors['photo'][] = 'The photo must be smaller than 3 MB and upload successfully.';
        } else {
            $imageInfo = getimagesize($photo['tmp_name']);
            if ($imageInfo === false || !isset($allowedTypes[$imageInfo['mime']])) {
                $errors['photo'][] = 'Use a valid JPG, PNG, or WebP image.';
            } elseif ($imageInfo[0] > 6000 || $imageInfo[1] > 6000) {
                $errors['photo'][] = 'Photo dimensions must be 6,000 pixels or less.';
            }
        }
        if ($errors !== []) {
            $this->failValidation($errors);
        }

        $directory = dirname(__DIR__, 3) . DIRECTORY_SEPARATOR . 'uploads'
            . DIRECTORY_SEPARATOR . 'profile-pictures';
        if (!is_dir($directory) && !mkdir($directory, 0755, true) && !is_dir($directory)) {
            throw new \RuntimeException('Could not create the profile picture folder.');
        }
        $filename = bin2hex(random_bytes(16)) . '.' . $allowedTypes[$imageInfo['mime']];
        if (!move_uploaded_file($photo['tmp_name'], $directory . DIRECTORY_SEPARATOR . $filename)) {
            throw new \RuntimeException('Could not save your profile picture.');
        }
        $oldPicture = profile_picture_url($user);
        $picture = 'uploads/profile-pictures/' . $filename;
        (new User())->updateProfilePicture((int) $user['id'], $picture);
        if ($oldPicture !== '') {
            $oldPath = dirname(__DIR__, 3) . DIRECTORY_SEPARATOR . str_replace('/', DIRECTORY_SEPARATOR, $oldPicture);
            if (is_file($oldPath) && !unlink($oldPath)) {
                error_log('Could not remove previous profile picture: ' . $oldPath);
            }
        }
        $user['profile_picture'] = $picture;
        ApiResponse::success([
            'user' => ApiData::user($user),
        ], 'Profile photo updated.');
    }
}

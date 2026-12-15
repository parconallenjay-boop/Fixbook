<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\User;

final class PictureController extends Controller
{
    public function edit(): void
    {
        $user = $this->requireLogin();
        $errors = [];
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $this->verifyCsrf();
            $photo = $_FILES['photo'] ?? null;
            $allowedTypes = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'image/webp' => 'webp'];
            $imageInfo = false;

            if (!is_array($photo) || ($photo['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_NO_FILE) {
                $errors[] = 'Choose a photo to upload.';
            } elseif ($photo['error'] !== UPLOAD_ERR_OK || $photo['size'] > 3 * 1024 * 1024
                || !is_uploaded_file($photo['tmp_name'])) {
                $errors[] = 'The photo must be smaller than 3 MB and upload successfully.';
            } else {
                $imageInfo = getimagesize($photo['tmp_name']);
                if ($imageInfo === false || !isset($allowedTypes[$imageInfo['mime']])) {
                    $errors[] = 'Use a valid JPG, PNG, or WebP image.';
                } elseif ($imageInfo[0] > 6000 || $imageInfo[1] > 6000) {
                    $errors[] = 'Photo dimensions must be 6,000 pixels or less.';
                }
            }

            if ($errors === [] && is_array($photo) && is_array($imageInfo)) {
                $directory = dirname(__DIR__, 2) . DIRECTORY_SEPARATOR . 'uploads'
                    . DIRECTORY_SEPARATOR . 'profile-pictures';
                if (!is_dir($directory) && !mkdir($directory, 0755, true) && !is_dir($directory)) {
                    throw new \RuntimeException('Could not create the profile picture folder.');
                }
                $extension = $allowedTypes[$imageInfo['mime']];
                $filename = bin2hex(random_bytes(16)) . '.' . $extension;
                if (!move_uploaded_file($photo['tmp_name'], $directory . DIRECTORY_SEPARATOR . $filename)) {
                    throw new \RuntimeException('Could not save your profile picture.');
                }
                $oldPicture = profile_picture_url($user);
                $picture = 'uploads/profile-pictures/' . $filename;
                (new User())->updateProfilePicture((int) $user['id'], $picture);
                $_SESSION['user']['profile_picture'] = $picture;
                if ($oldPicture !== '') {
                    $oldPath = dirname(__DIR__, 2) . DIRECTORY_SEPARATOR . str_replace('/', DIRECTORY_SEPARATOR, $oldPicture);
                    if (is_file($oldPath) && !unlink($oldPath)) {
                        error_log('Could not remove previous profile picture: ' . $oldPath);
                    }
                }
                flash('success', 'Your profile picture has been updated.');
                $this->redirect('/dashboard');
            }
        }

        $this->render('picture/edit', ['title' => 'Profile picture', 'user' => $user, 'errors' => $errors]);
    }
}

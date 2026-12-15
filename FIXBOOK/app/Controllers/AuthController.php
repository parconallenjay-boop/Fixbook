<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\ServiceCategory;
use App\Models\User;

final class AuthController extends Controller
{
    public function showLogin(): void
    {
        if (current_user() !== null) {
            $this->redirect('/dashboard');
        }
        $this->render('auth/login', ['title' => 'Sign in', 'errors' => []]);
    }

    public function login(): void
    {
        $this->verifyCsrf();
        $email = strtolower(trim((string) ($_POST['email'] ?? '')));
        $password = (string) ($_POST['password'] ?? '');
        $user = (new User())->findByEmail($email);
        if ($user === null || !password_verify($password, $user['password'])) {
            $this->render('auth/login', [
                'title' => 'Sign in',
                'errors' => ['Email or password is incorrect.'],
                'old' => ['email' => $email],
            ]);
            return;
        }
        session_regenerate_id(true);
        unset($user['password']);
        $_SESSION['user'] = $user;
        flash('success', 'Welcome back, ' . $user['name'] . '.');
        $this->redirect('/dashboard');
    }

    public function showRegister(): void
    {
        if (current_user() !== null) {
            $this->redirect('/dashboard');
        }
        $this->render('auth/register', [
            'title' => 'Create account',
            'errors' => [],
            'categories' => (new ServiceCategory())->all(),
        ]);
    }

    public function register(): void
    {
        $this->verifyCsrf();
        $name = trim((string) ($_POST['name'] ?? ''));
        $email = strtolower(trim((string) ($_POST['email'] ?? '')));
        $password = (string) ($_POST['password'] ?? '');
        $role = (string) ($_POST['role'] ?? 'customer');
        $service = trim((string) ($_POST['service'] ?? ''));
        $age = trim((string) ($_POST['age'] ?? ''));
        $address = trim((string) ($_POST['address'] ?? ''));
        $phone = trim((string) ($_POST['phone'] ?? ''));
        $occupation = trim((string) ($_POST['occupation'] ?? ''));
        $errors = [];

        if ($name === '' || text_length($name) > 150) {
            $errors[] = 'Enter a name of 1–150 characters.';
        }
        if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 190) {
            $errors[] = 'Enter a valid email address.';
        }
        if (strlen($password) < 8) {
            $errors[] = 'Password must be at least 8 characters.';
        }
        if (!in_array($role, ['customer', 'provider'], true)) {
            $errors[] = 'Choose a valid account type.';
        }
        $categoryNames = array_column((new ServiceCategory())->all(), 'name');
        if ($role === 'provider' && !in_array($service, $categoryNames, true)) {
            $errors[] = 'Choose a service you provide.';
        }
        if ($address === '' || text_length($address) > 250) {
            $errors[] = 'Enter a current address up to 250 characters.';
        }
        if (!valid_contact_number($phone)) {
            $errors[] = 'Enter a valid contact number with at least 7 digits.';
        }
        if ($role === 'customer') {
            $validatedAge = filter_var($age, FILTER_VALIDATE_INT);
            if ($validatedAge === false || $validatedAge < 1 || $validatedAge > 120) {
                $errors[] = 'Enter an age between 1 and 120.';
            }
            if ($occupation === '' || text_length($occupation) > 150) {
                $errors[] = 'Enter an occupation of up to 150 characters.';
            }
        }
        $model = new User();
        if ($email !== '' && $model->findByEmail($email) !== null) {
            $errors[] = 'An account with that email already exists.';
        }
        if ($errors !== []) {
            $this->render('auth/register', [
                'title' => 'Create account',
                'errors' => $errors,
                'categories' => (new ServiceCategory())->all(),
                'old' => compact('name', 'email', 'role', 'service', 'age', 'address', 'phone', 'occupation'),
            ]);
            return;
        }

        try {
            $id = $model->create([
                'name' => $name,
                'email' => $email,
                'password' => $password,
                'role' => $role,
                'service' => $role === 'provider' ? $service : '',
                'age' => $role === 'customer' ? $age : '',
                'address' => $address,
                'phone' => $phone,
                'occupation' => $role === 'customer' ? $occupation : '',
            ]);
        } catch (\PDOException $exception) {
            if ($exception->getCode() === '23000') {
                $this->render('auth/register', [
                    'title' => 'Create account',
                    'errors' => ['An account with that email already exists.'],
                    'categories' => (new ServiceCategory())->all(),
                    'old' => compact('name', 'email', 'role', 'service', 'age', 'address', 'phone', 'occupation'),
                ]);
                return;
            }
            throw $exception;
        }
        $user = $model->findByEmail($email);
        if ($user === null || (int) $user['id'] !== $id) {
            throw new \RuntimeException('The account was created but could not be loaded.');
        }
        unset($user['password']);
        session_regenerate_id(true);
        $_SESSION['user'] = $user;
        flash('success', 'Your account is ready.');
        $this->redirect('/dashboard');
    }

    public function logout(): void
    {
        $this->verifyCsrf();
        $_SESSION = [];
        session_regenerate_id(true);
        flash('success', 'You have been signed out.');
        $this->redirect('/login');
    }

}

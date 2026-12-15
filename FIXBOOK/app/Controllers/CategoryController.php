<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\ServiceCategory;

final class CategoryController extends Controller
{
    public function index(): void
    {
        $this->requireProvider();
        $this->render('categories/index', [
            'title' => 'Service categories',
            'categories' => (new ServiceCategory())->all(),
            'errors' => [],
        ]);
    }

    public function save(): void
    {
        $this->requireProvider();
        $this->verifyCsrf();
        $idValue = trim((string) ($_POST['id'] ?? ''));
        $id = $idValue === '' ? null : filter_var($idValue, FILTER_VALIDATE_INT);
        $name = trim((string) ($_POST['name'] ?? ''));
        $errors = [];
        if ($idValue !== '' && ($id === false || $id < 1)) {
            $errors[] = 'Invalid category.';
        }
        if ($name === '' || text_length($name) > 100) {
            $errors[] = 'Category name must be between 1 and 100 characters.';
        }
        $model = new ServiceCategory();
        if ($id !== null && $id !== false && $model->find((int) $id) === null) {
            $errors[] = 'That category no longer exists.';
        }
        if ($errors !== []) {
            $this->render('categories/index', [
                'title' => 'Service categories',
                'categories' => $model->all(),
                'errors' => $errors,
            ]);
            return;
        }
        try {
            $model->save($id === null ? null : (int) $id, $name);
        } catch (\PDOException $exception) {
            if ($exception->getCode() === '23000') {
                flash('error', 'A category with that name already exists.');
                $this->redirect('/categories');
            }
            throw $exception;
        }
        flash('success', $id === null ? 'Category added.' : 'Category updated.');
        $this->redirect('/categories');
    }

    public function delete(): void
    {
        $this->requireProvider();
        $this->verifyCsrf();
        $id = filter_var($_POST['id'] ?? null, FILTER_VALIDATE_INT);
        if ($id === false || $id === null || $id < 1) {
            flash('error', 'Invalid category.');
        } else {
            $model = new ServiceCategory();
            if ($model->find((int) $id) === null) {
                flash('error', 'That category no longer exists.');
            } elseif (!$model->delete((int) $id)) {
                flash('error', 'Remove this service from provider profiles before deleting the category.');
            } else {
                flash('success', 'Category deleted. Existing expenses remain uncategorized.');
            }
        }
        $this->redirect('/categories');
    }
}

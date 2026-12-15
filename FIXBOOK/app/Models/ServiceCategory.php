<?php
declare(strict_types=1);

namespace App\Models;

use App\Core\Database;

final class ServiceCategory
{
    public function all(): array
    {
        return Database::connection()->query('SELECT id, name FROM services ORDER BY name')->fetchAll();
    }

    public function find(int $id): ?array
    {
        $statement = Database::connection()->prepare('SELECT id, name FROM services WHERE id = ?');
        $statement->execute([$id]);
        $category = $statement->fetch();
        return $category ?: null;
    }

    public function save(?int $id, string $name): void
    {
        if ($id === null) {
            $statement = Database::connection()->prepare('INSERT INTO services (name) VALUES (?)');
            $statement->execute([$name]);
            return;
        }

        $database = Database::connection();
        $database->beginTransaction();
        try {
            $lookup = $database->prepare('SELECT name FROM services WHERE id = ?');
            $lookup->execute([$id]);
            $previousName = $lookup->fetchColumn();
            if ($previousName === false) {
                throw new \RuntimeException('The category no longer exists.');
            }
            $statement = $database->prepare('UPDATE services SET name = ? WHERE id = ?');
            $statement->execute([$name, $id]);
            $providers = $database->prepare(
                "UPDATE users SET service = ? WHERE role = 'provider' AND service = ?"
            );
            $providers->execute([$name, $previousName]);
            $database->commit();
        } catch (\Throwable $exception) {
            if ($database->inTransaction()) {
                $database->rollBack();
            }
            throw $exception;
        }
    }

    public function delete(int $id): bool
    {
        $category = $this->find($id);
        if ($category === null) {
            return false;
        }
        $providers = Database::connection()->prepare(
            "SELECT 1 FROM users WHERE role = 'provider' AND service = ? LIMIT 1"
        );
        $providers->execute([$category['name']]);
        if ($providers->fetchColumn() !== false) {
            return false;
        }
        $statement = Database::connection()->prepare('DELETE FROM services WHERE id = ?');
        $statement->execute([$id]);
        return $statement->rowCount() > 0;
    }
}

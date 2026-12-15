<?php
declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\Booking;
use App\Models\Review;
use App\Models\ServiceCategory;
use App\Models\User;

final class CatalogController extends Controller
{
    public function index(): void
    {
        $providers = (new User())->providers();
        $bookingModel = new Booking();
        $reviewModel = new Review();
        $providersByService = [];
        foreach ($providers as $provider) {
            $provider['is_booked'] = $bookingModel->providerIsBooked($provider['email']);
            $provider['rating'] = $reviewModel->rating($provider['email']);
            $providersByService[$provider['service']][] = $provider;
        }

        $this->render('catalog/index', [
            'title' => 'Home services',
            'categories' => (new ServiceCategory())->all(),
            'providersByService' => $providersByService,
        ]);
    }
}

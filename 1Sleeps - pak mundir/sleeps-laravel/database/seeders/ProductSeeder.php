<?php

namespace Database\Seeders;

use App\Models\Product;
use Illuminate\Database\Seeder;

class ProductSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $products = [
            ['Bantal Premium', 'Bantal premium berkualitas tinggi, lembut dan nyaman.', 75000],
            ['Selimut Nyaman', 'Selimut hangat untuk tidur lebih berkualitas.', 35000],
            ['Guling Putih', 'Guling premium dengan bahan halus dan empuk.', 14000],
            ['Sprei Polos', 'Sprei minimalis dengan bahan adem.', 58000],
        ];

        foreach ($products as [$name, $details, $price]) {
            Product::updateOrCreate(
                ['name' => $name],
                [
                    'details' => $details,
                    'price' => $price,
                ]
            );
        }
    }
}

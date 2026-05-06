<?php
 
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\CategoryController;
use App\Http\Controllers\TicketController;
use App\Http\Controllers\TicketReplyController;
use App\Http\Controllers\UserController;
 
// ─── Public Routes (tanpa autentikasi) ─────────────────────────────────
 
// Registrasi user baru
Route::post('/users', [UserController::class, 'store']);
 
// Melihat daftar kategori (publik agar klien bisa tampilkan pilihan kategori)
Route::get('/categories', [CategoryController::class, 'index']);
Route::get('/categories/{category}', [CategoryController::class, 'show']);
 
 
// ─── Protected Routes (membutuhkan autentikasi) ─────────────────────────
// Uncomment middleware berikut setelah menginstall Laravel Sanctum:
// Route::middleware('auth:sanctum')->group(function () {
 
    // Tickets — CRUD lengkap
    Route::apiResource('tickets', TicketController::class);
 
    // Replies — nested resource di dalam tickets
    Route::get( 'tickets/{ticket}/replies', [TicketReplyController::class, 'index']);
    Route::post('tickets/{ticket}/replies', [TicketReplyController::class, 'store']);
 
    // Categories — hanya admin yang bisa create/update/delete
        Route::post(  '/categories',           [CategoryController::class, 'store']);
    Route::put(   '/categories/{category}',[CategoryController::class, 'update']);
    Route::delete('/categories/{category}',[CategoryController::class, 'destroy']);
 
    // User profile
    Route::get('/users/{user}', [UserController::class, 'show']);
 
// }); // tutup middleware group
 
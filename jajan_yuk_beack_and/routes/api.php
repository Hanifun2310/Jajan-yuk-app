<?php

use Illuminate\Http\Request;
use App\Http\Controllers\Api\TransactionController;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\SavingController;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');

// Endpoint API Pengeluaran
Route::get('/transactions', [TransactionController::class, 'index']); // Ambil Data
Route::post('/transactions', [TransactionController::class, 'store']); // Simpan Data
Route::delete('/transactions/{id}', [TransactionController::class, 'destroy']); // Hapus Data

// Route Profile
Route::get('/profile', [ProfileController::class, 'index']);
Route::post('/profile', [ProfileController::class, 'update']);

// API Tabungan
Route::get('/savings', [SavingController::class, 'index']);      // Lihat Daftar
Route::post('/savings', [SavingController::class, 'store']);     // Bikin Baru
Route::put('/savings/{id}', [SavingController::class, 'update']); // Update Saldo (Nabung)
Route::delete('/savings/{id}', [SavingController::class, 'destroy']);
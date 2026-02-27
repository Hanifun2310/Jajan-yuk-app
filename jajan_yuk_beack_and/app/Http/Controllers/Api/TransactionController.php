<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Transaction;
use Illuminate\Http\Request;


class TransactionController extends Controller
{
    public function index() 
    {
        // 1. GET: Mengambil semua data pengeluaran (diurutkan dari yang terbaru)
        $transactions = Transaction::orderBy('transaction_date', 'desc')->get();
        
        return response()->json([
            'status' => true,
            'message' => 'Daftar Transaksi',
            'data' => $transactions
        ], 200);
    }

    // post: menambag data pengeluaran
    public function store(Request $request)
    {
        // validasi input agar tidak kosong
        $validator = $request->validate([
            'title' => 'required|string',
            'amount' => 'required|numeric',
            'transaction_date' => 'required|date',
        ]);

        // Simpan ke datebase 
        $transaction = Transaction::create($request->all());

        return response()->json([
            'status' => true,
            'message' => 'Berhasil disimpan',
            'data' => $transaction
        ], 201);
    }

    // Delete menghapus data berdasarkan Id
    public function destroy($id)
    {
        $transaction = Transaction::find($id);

        if (!$transaction) { 
            return response()->json(['status' =>false, 'message'=> 'data mu mana jancok'], 404);
        }

        $transaction->delete();

        return response()->json([
            'status' => true,
            'message' => "Muncull ciik"
        ], 200);
    }
}

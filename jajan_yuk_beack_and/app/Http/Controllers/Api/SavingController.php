<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Saving;
use Illuminate\Http\Request;

class SavingController extends Controller
{
    // 1. Ambil Semua Daftar Tabungan
    public function index()
    {
        return response()->json([
            'status' => true,
            'data' => Saving::all()
        ], 200);
    }

    // 2. Buat Tabungan Baru
    public function store(Request $request)
    {
        $request->validate([
            'name' => 'required|string',
            'target_amount' => 'required|numeric',
            'current_amount' => 'nullable|numeric', // Boleh kosong, default 0
        ]);

        $saving = Saving::create([
            'name' => $request->name,
            'target_amount' => $request->target_amount,
            'current_amount' => $request->current_amount ?? 0,
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Tabungan berhasil dibuat',
            'data' => $saving
        ], 201);
    }

    // 3. Update Nominal (Nabung)
    public function update(Request $request, $id)
    {
        $saving = Saving::find($id);
        
        if (!$saving) {
            return response()->json(['status' => false, 'message' => 'Data tidak ada'], 404);
        }

        $request->validate([
            'current_amount' => 'required|numeric', // Kirim total uang terbaru
        ]);

        $saving->update([
            'current_amount' => $request->current_amount
        ]);

        return response()->json([
            'status' => true,
            'message' => 'Saldo tabungan berhasil diupdate',
            'data' => $saving
        ], 200);
    }
    
    // 4. Hapus Tabungan
    public function destroy($id)
    {
        $saving = Saving::find($id);
        if ($saving) {
            $saving->delete();
            return response()->json(['status' => true, 'message' => 'Berhasil dihapus'], 200);
        }
        return response()->json(['status' => false, 'message' => 'Gagal hapus'], 404);
    }
}
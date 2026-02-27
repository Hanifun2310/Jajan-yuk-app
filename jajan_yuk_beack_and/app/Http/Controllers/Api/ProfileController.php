<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Profile;
use Illuminate\Http\Request;

class ProfileController extends Controller
{
    // 1. Ambil Data Profil (Kita ambil ID 1 saja)
    public function index()
    {
        $profile = Profile::first(); 
        return response()->json([
            'status' => true,
            'data' => $profile
        ], 200);
    }

    // 2. Update Profil
    public function update(Request $request)
    {
        $profile = Profile::first();
        
        $request->validate([
            'name' => 'required|string',
            'email' => 'required|email',
        ]);

        $profile->update($request->all());

        return response()->json([
            'status' => true,
            'message' => 'Profil berhasil diupdate',
            'data' => $profile
        ], 200);
    }
}
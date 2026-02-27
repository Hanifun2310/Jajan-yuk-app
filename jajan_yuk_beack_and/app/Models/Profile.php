<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Profile extends Model
{
    use HasFactory;

    // INI KUNCI GEMBOKNYA
    // Kita izinkan kolom-kolom ini untuk diisi secara massal
    protected $fillable = [
        'name',
        'email',
        'bio',
    ];
}
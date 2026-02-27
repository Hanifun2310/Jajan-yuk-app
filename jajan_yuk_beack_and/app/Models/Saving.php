<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Saving extends Model
{
    protected $fillable = [
    'name', 
    'target_amount', 
    'current_amount'
];
}

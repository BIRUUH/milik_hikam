<?php
 
namespace App\Models;
 
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
 
class Agent extends Model
{
    protected $fillable = [
        'user_id',
        'department',
        'is_available',
        'notes',
    ];
 
    protected $casts = [
        'is_available' => 'boolean',
    ];
     
    // Relasi: agent dimiliki oleh satu user
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
 
    // Relasi: satu agent menangani banyak ticket
    public function tickets(): HasMany
    {
        return $this->hasMany(Ticket::class);
    }
}
 
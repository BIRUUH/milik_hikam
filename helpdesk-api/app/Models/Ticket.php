<?php
 
namespace App\Models;
 
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
 
class Ticket extends Model
{
    protected $fillable = [
        'user_id', 'agent_id', 'category_id',
        'title', 'description', 'status', 'priority',
        'resolved_at',
    ];
 
    protected $casts = [
        'resolved_at' => 'datetime',
    ];
 
    // Ticket dimiliki oleh satu User (pelanggan)
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
 
    // Ticket ditangani oleh satu Agent
    public function agent(): BelongsTo
        {
        return $this->belongsTo(Agent::class);
    }
 
    // Ticket termasuk dalam satu Category
    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }
 
    // Satu Ticket punya banyak TicketReply
    public function replies(): HasMany
    {
        return $this->hasMany(TicketReply::class);
    }
}
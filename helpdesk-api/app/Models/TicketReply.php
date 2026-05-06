<?php
 
namespace App\Models;
 
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
 
class TicketReply extends Model
{
    protected $fillable = [
        'ticket_id',
        'user_id',
        'message',
        'is_internal',
    ];
 
    protected $casts = [
        'is_internal' => 'boolean',
    ];
 
    // Reply ini milik satu Ticket
    public function ticket(): BelongsTo
    {
        return $this->belongsTo(Ticket::class);
    }
 
    // Reply ini dikirim oleh satu User    public function user(): BelongsTo
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
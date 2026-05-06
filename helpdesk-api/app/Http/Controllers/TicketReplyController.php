<?php
 
namespace App\Http\Controllers;
 
use App\Models\Ticket;
use App\Models\TicketReply;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
 
class TicketReplyController extends Controller
{
    // GET /api/tickets/{ticket}/replies — ambil semua reply
    public function index(Ticket $ticket): JsonResponse
    {
        $replies = $ticket->replies()->with('user')->get();
        return response()->json(['data' => $replies], 200);
    }
 
    // POST /api/tickets/{ticket}/replies — kirim balasan baru
    public function store(Request $request, Ticket $ticket): JsonResponse
    {
        $validated = $request->validate([
            'message'     => 'required|string',
            'is_internal' => 'sometimes|boolean',
        ]);
 
        $validated['ticket_id'] = $ticket->id;
        $validated['user_id']   = $request->user()->id;
 
        $reply = TicketReply::create($validated);
        $reply->load('user');
 
        // Otomatis ubah status tiket menjadi in_progress
        if ($ticket->status === 'open') {
            $ticket->update(['status' => 'in_progress']);
        }
 
        return response()->json(['data' => $reply], 201);
    }
}
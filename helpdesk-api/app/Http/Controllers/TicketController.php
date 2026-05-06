<?php
 
namespace App\Http\Controllers;
 
use App\Models\Ticket;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
 
class TicketController extends Controller
{
    // GET /api/tickets — daftar semua tiket dengan relasi
    public function index(): JsonResponse
    {
        $tickets = Ticket::with(['user', 'agent.user', 'category'])
                         ->latest()
                         ->paginate(15);
                                 return response()->json($tickets, 200);
    }
 
    // POST /api/tickets — buat tiket baru
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'title'       => 'required|string|max:255',
            'description' => 'required|string',
            'category_id' => 'required|exists:categories,id',
            'priority'    => 'required|in:low,medium,high,urgent',
        ]);
 
        // user_id diambil dari user yang sedang login
        $validated['user_id'] = $request->user()->id;
 
        $ticket = Ticket::create($validated);
        $ticket->load(['user', 'category']);
 
        return response()->json(['data' => $ticket], 201);
    }
 
    // GET /api/tickets/{id} — detail tiket + semua reply
    public function show(Ticket $ticket): JsonResponse
    {
        $ticket->load(['user', 'agent.user', 'category', 'replies.user']);
        return response()->json(['data' => $ticket], 200);
    }
 
    // PUT /api/tickets/{id} — update status, priority, atau agent
    public function update(Request $request, Ticket $ticket): JsonResponse
    {
        $validated = $request->validate([
            'status'   => 'sometimes|in:open,in_progress,resolved,closed',
            'priority' => 'sometimes|in:low,medium,high,urgent',
            'agent_id' => 'sometimes|nullable|exists:agents,id',
        ]);
 
        // Catat waktu resolve jika status berubah jadi resolved
        if (isset($validated['status']) && $validated['status'] === 'resolved') {
            $validated['resolved_at'] = now();
        }
 
        $ticket->update($validated);
        return response()->json(['data' => $ticket->fresh()], 200);
    }
 
    // DELETE /api/tickets/{id} — hapus tiket
    public function destroy(Ticket $ticket): JsonResponse
    {
        $ticket->delete();
        return response()->json(null, 204);
    }
}
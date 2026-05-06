@extends('layouts.app')

@section('content')
<div class="row g-3">
    <div class="col-lg-4">
        <div class="card p-3 h-100">
            <p class="text-muted-soft mb-1">Profil</p>
            <h1 class="h4 mb-1">{{ $user->name }}</h1>
            <p class="mb-2">{{ $user->email }}</p>
            <span class="badge-soft">Terdaftar {{ $user->created_at->format('d M Y') }}</span>
        </div>
    </div>

    <div class="col-lg-8">
        <div class="card p-3 h-100">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h2 class="h5 mb-0">Ringkasan Pesanan</h2>
                <span class="badge-soft">{{ $orders->count() }} pesanan</span>
            </div>
            @forelse($orders->take(5) as $order)
                <div class="d-flex justify-content-between align-items-center py-2 border-bottom border-secondary-subtle">
                    <div>
                        <div>Order #{{ $order->id }}</div>
                        <small class="text-muted-soft">{{ $order->placed_on }}</small>
                    </div>
                    <div class="text-end">
                        <div class="text-warm">Rp {{ number_format($order->total_price, 0, ',', '.') }}</div>
                        <small class="text-muted-soft">{{ strtoupper($order->payment_status) }}</small>
                    </div>
                </div>
            @empty
                <div class="alert alert-info mb-0">Belum ada pesanan.</div>
            @endforelse
        </div>
    </div>
</div>
@endsection

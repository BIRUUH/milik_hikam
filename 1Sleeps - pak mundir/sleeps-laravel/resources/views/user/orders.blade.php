@extends('layouts.app')

@section('content')
<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
    <div>
        <h1 class="h4 mb-1">Riwayat Pesanan</h1>
        <p class="text-muted-soft mb-0">Pantau status pembayaran dari setiap order.</p>
    </div>
    <span class="badge-soft">{{ $orders->count() }} pesanan</span>
</div>

@forelse($orders as $order)
    <div class="card p-3 mb-3">
        <div class="d-flex flex-wrap justify-content-between gap-3 align-items-center">
            <div>
                <h2 class="h6 mb-1">Order #{{ $order->id }}</h2>
                <p class="mb-1 text-muted-soft">{{ $order->name }} • {{ $order->placed_on }}</p>
                <p class="mb-0 text-warm">Rp {{ number_format($order->total_price, 0, ',', '.') }}</p>
            </div>
            <div class="d-flex gap-2 align-items-center">
                <span class="badge {{ $order->payment_status === 'paid' ? 'text-bg-success' : 'text-bg-warning' }}">{{ strtoupper($order->payment_status) }}</span>
                <a href="{{ route('user.orders.show', $order) }}" class="btn btn-sm btn-outline-primary">Detail</a>
            </div>
        </div>
    </div>
@empty
    <div class="alert alert-info">Belum ada pesanan.</div>
@endforelse
@endsection

@extends('layouts.app')

@section('content')
<div class="row justify-content-center">
    <div class="col-lg-8 col-xl-7">
        <div class="card p-4">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h1 class="h4 mb-0">Receipt #{{ $order->id }}</h1>
                <span class="badge {{ $order->payment_status === 'paid' ? 'text-bg-success' : 'text-bg-warning' }}">{{ strtoupper($order->payment_status) }}</span>
            </div>

            <div class="row g-2 mb-3">
                <div class="col-md-6">
                    <div class="p-3 rounded-3" style="background:#142028; border:1px solid #2f414d;">
                        <small class="text-muted-soft d-block">Nama</small>
                        <strong>{{ $order->name }}</strong>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="p-3 rounded-3" style="background:#142028; border:1px solid #2f414d;">
                        <small class="text-muted-soft d-block">Tanggal</small>
                        <strong>{{ $order->placed_on }}</strong>
                    </div>
                </div>
                <div class="col-12">
                    <div class="p-3 rounded-3" style="background:#142028; border:1px solid #2f414d;">
                        <small class="text-muted-soft d-block">Produk</small>
                        <span>{{ $order->total_products }}</span>
                    </div>
                </div>
            </div>

            <div class="d-flex justify-content-between align-items-center">
                <span>Total</span>
                <strong class="text-warm fs-5">Rp {{ number_format($order->total_price, 0, ',', '.') }}</strong>
            </div>
        </div>
    </div>
</div>
@endsection

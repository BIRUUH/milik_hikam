@extends('layouts.app')

@section('content')
<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
    <div>
        <h1 class="h4 mb-1">Checkout</h1>
        <p class="text-muted-soft mb-0">Pastikan data pengiriman dan metode pembayaran sudah benar.</p>
    </div>
    <span class="badge-soft">{{ $cartItems->count() }} item</span>
</div>

<div class="row g-3">
    <div class="col-lg-5">
        <div class="card p-3 h-100">
            <h2 class="h6 mb-3">Ringkasan Pesanan</h2>
            <div class="d-grid gap-2 mb-3">
                @foreach($cartItems as $item)
                    <div class="d-flex justify-content-between gap-2">
                        <span class="text-muted-soft">{{ $item->name_snapshot }} ({{ $item->quantity }})</span>
                        <span>Rp {{ number_format($item->subtotal, 0, ',', '.') }}</span>
                    </div>
                @endforeach
            </div>
            <hr class="border-secondary-subtle">
            <div class="d-flex justify-content-between align-items-center">
                <strong>Total</strong>
                <strong class="text-warm">Rp {{ number_format($totalPrice, 0, ',', '.') }}</strong>
            </div>
        </div>
    </div>

    <div class="col-lg-7">
        <div class="card p-3">
            <h2 class="h6 mb-3">Data Penerima</h2>
            <form method="POST" action="{{ route('user.checkout.place') }}" class="row g-2">
                @csrf
                <div class="col-md-6">
                    <input class="form-control" name="name" value="{{ auth()->user()->name }}" placeholder="Nama" required>
                </div>
                <div class="col-md-6">
                    <input class="form-control" name="number" placeholder="Nomor HP" required>
                </div>
                <div class="col-12">
                    <input class="form-control" name="email" value="{{ auth()->user()->email }}" type="email" required>
                </div>
                <div class="col-12">
                    <select class="form-select" name="method" required>
                        <option value="transfer_bank">Transfer Bank</option>
                        <option value="cod">COD</option>
                    </select>
                </div>
                <div class="col-12">
                    <textarea class="form-control" name="address" placeholder="Alamat lengkap" rows="4" required></textarea>
                </div>
                <div class="col-12 d-grid mt-2">
                    <button class="btn btn-primary">Buat Pesanan</button>
                </div>
            </form>
        </div>
    </div>
</div>
@endsection

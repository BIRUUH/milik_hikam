@extends('layouts.app')

@section('content')
<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
    <div>
        <h1 class="h4 mb-1">Keranjang Belanja</h1>
        <p class="text-muted-soft mb-0">Atur jumlah produk sebelum checkout.</p>
    </div>
    <span class="badge-soft">{{ $items->count() }} item</span>
</div>

@if($items->isEmpty())
    <div class="alert alert-info">Keranjang kamu masih kosong. Coba tambahkan produk dari halaman home.</div>
@else
    <div class="row g-3">
        <div class="col-lg-8">
            @foreach($items as $item)
                <div class="card p-3 mb-3">
                    <div class="d-flex justify-content-between gap-3 flex-wrap align-items-start">
                        <div>
                            <h2 class="h6 mb-1">{{ $item->name_snapshot }}</h2>
                            <p class="text-accent mb-0">Rp {{ number_format($item->price_snapshot, 0, ',', '.') }} x {{ $item->quantity }}</p>
                        </div>
                        <div class="d-flex flex-wrap gap-2 align-items-start">
                            <form method="POST" action="{{ route('user.cart.quantity', $item) }}" class="m-0">
                                @csrf
                                @method('PATCH')
                                <input type="hidden" name="operation" value="decrease">
                                <button class="btn btn-sm btn-outline-primary">-</button>
                            </form>
                            <form method="POST" action="{{ route('user.cart.quantity', $item) }}" class="m-0 d-flex gap-2 align-items-start">
                                @csrf
                                @method('PATCH')
                                <input type="number" name="quantity" min="1" value="{{ $item->quantity }}" style="width: 74px" class="form-control form-control-sm">
                                <input type="hidden" name="operation" value="set">
                                <button class="btn btn-sm btn-primary">Set</button>
                            </form>
                            <form method="POST" action="{{ route('user.cart.quantity', $item) }}" class="m-0">
                                @csrf
                                @method('PATCH')
                                <input type="hidden" name="operation" value="increase">
                                <button class="btn btn-sm btn-outline-primary">+</button>
                            </form>
                            <form method="POST" action="{{ route('user.cart.destroy', $item) }}" class="m-0">
                                @csrf
                                @method('DELETE')
                                <button class="btn btn-sm btn-danger">Hapus</button>
                            </form>
                        </div>
                    </div>
                </div>
            @endforeach
        </div>

        <div class="col-lg-4">
            <div class="card p-3 sticky-top" style="top: 92px;">
                <p class="text-muted-soft mb-1">Total pembayaran</p>
                <h2 class="h4 text-warm mb-3">Rp {{ number_format($totalPrice, 0, ',', '.') }}</h2>
                <a href="{{ route('user.checkout.show') }}" class="btn btn-primary w-100">Lanjut ke Checkout</a>
            </div>
        </div>
    </div>
@endif
@endsection

@extends('layouts.app')

@section('content')
<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
    <div>
        <h1 class="h4 mb-1">Wishlist</h1>
        <p class="text-muted-soft mb-0">Simpan produk favoritmu di sini.</p>
    </div>
    <span class="badge-soft">{{ $items->count() }} item</span>
</div>

@forelse($items as $item)
    <div class="card p-3 mb-3">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3">
            <div>
                <h2 class="h6 mb-1">{{ $item->name_snapshot }}</h2>
                <p class="text-warm mb-0">Rp {{ number_format($item->price_snapshot, 0, ',', '.') }}</p>
            </div>
            <div class="d-flex gap-2 flex-wrap">
                <form method="POST" action="{{ route('user.cart.add') }}" class="m-0">
                    @csrf
                    <input type="hidden" name="product_id" value="{{ $item->product_id }}">
                    <button class="btn btn-sm btn-primary">+ Keranjang</button>
                </form>
                <form method="POST" action="{{ route('user.wishlist.destroy', $item) }}" class="m-0">
                    @csrf
                    @method('DELETE')
                    <button class="btn btn-sm btn-danger">Hapus</button>
                </form>
            </div>
        </div>
    </div>
@empty
    <div class="alert alert-info">Wishlist kosong.</div>
@endforelse
@endsection

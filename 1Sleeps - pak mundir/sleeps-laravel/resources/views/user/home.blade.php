@extends('layouts.app')

@push('page_styles')
<style>
    .landing-shell {
        display: grid;
        gap: 1.25rem;
    }

    .hero-panel {
        position: relative;
        overflow: hidden;
        border: 1px solid #355366;
        border-radius: 1rem;
        padding: 1.75rem;
        background: radial-gradient(circle at 8% 15%, rgba(245, 185, 113, 0.2), transparent 28%),
                    radial-gradient(circle at 85% 5%, rgba(88, 178, 181, 0.22), transparent 34%),
                    linear-gradient(135deg, #0f171c 0%, #1d2c34 45%, #1a2329 100%);
    }

    .hero-panel::after {
        content: '';
        position: absolute;
        inset: auto -10% -55% auto;
        width: 280px;
        height: 280px;
        border-radius: 50%;
        background: radial-gradient(circle, rgba(88, 178, 181, 0.32), transparent 70%);
        pointer-events: none;
    }

    .hero-title {
        font-size: clamp(1.45rem, 4vw, 2.45rem);
        line-height: 1.2;
        font-weight: 700;
        margin-bottom: 0.75rem;
        max-width: 680px;
    }

    .hero-copy {
        color: #d2dde3;
        max-width: 660px;
        margin-bottom: 1.25rem;
    }

    .hero-badges {
        display: flex;
        flex-wrap: wrap;
        gap: 0.6rem;
    }

    .hero-badge {
        border: 1px solid #385062;
        background: rgba(15, 20, 24, 0.65);
        color: #dbe6ec;
        padding: 0.4rem 0.75rem;
        border-radius: 999px;
        font-size: 0.85rem;
    }

    .quick-stats {
        border: 1px solid #314754;
        border-radius: 0.85rem;
        background: rgba(20, 29, 34, 0.92);
        padding: 0.9rem;
    }

    .quick-stats strong {
        display: block;
        color: #f7be78;
        font-size: 1.15rem;
    }

    .search-panel,
    .product-card {
        border: 1px solid #2f414d;
        background: #1a252c;
    }

    .search-panel {
        border-radius: 0.85rem;
        padding: 1rem;
    }

    .product-card {
        border-radius: 1rem;
        overflow: hidden;
        transition: transform 180ms ease, border-color 180ms ease;
    }

    .product-card:hover {
        transform: translateY(-3px);
        border-color: #4d6775;
    }

    .product-media {
        aspect-ratio: 4/3;
        background: linear-gradient(130deg, #25313a 0%, #142028 100%);
        display: grid;
        place-items: center;
    }

    .product-media img {
        width: 100%;
        height: 100%;
        object-fit: cover;
    }

    .media-fallback {
        color: #a4b8c4;
        font-weight: 600;
        letter-spacing: 0.03em;
    }

    .price-tag {
        color: #f7be78;
        font-weight: 700;
        font-size: 1.05rem;
    }
</style>
@endpush

@section('content')
@php
    $totalProducts = method_exists($products, 'total') ? $products->total() : $products->count();
@endphp

<div class="landing-shell">
    <section class="hero-panel">
        <div class="row g-3 align-items-end">
            <div class="col-lg-8">
                <p class="text-uppercase small fw-semibold text-accent mb-2">Kurasi Produk Tidur Sehat</p>
                <h1 class="hero-title">Bukan sekadar cari barang, ini tempat upgrade kualitas tidur kamu.</h1>
                <p class="hero-copy">Temukan kasur, bantal, dan perlengkapan kamar yang dipilih khusus untuk kenyamanan maksimal. Semua dalam satu halaman yang lebih enak dipakai.</p>
                <div class="d-flex flex-wrap gap-2">
                    <a href="#produk" class="btn btn-primary px-4">Lihat Produk</a>
                    @guest
                        <a href="{{ route('user.register') }}" class="btn btn-outline-light px-4">Buat Akun</a>
                    @else
                        <a href="{{ route('user.wishlist.index') }}" class="btn btn-outline-light px-4">Wishlist Saya</a>
                    @endguest
                </div>
            </div>
            <div class="col-lg-4">
                <div class="quick-stats">
                    <span class="small text-secondary">Produk tersedia</span>
                    <strong>{{ number_format($totalProducts) }} item</strong>
                    <span class="small text-secondary">Update terbaru tiap minggu</span>
                </div>
            </div>
        </div>
        <div class="hero-badges mt-3">
            <span class="hero-badge">Checkout cepat</span>
            <span class="hero-badge">Wishlist personal</span>
            <span class="hero-badge">Harga transparan</span>
        </div>
    </section>

    <section class="search-panel">
        <form class="row g-2 align-items-center" method="GET" action="{{ route('user.home') }}">
            <div class="col-lg-10">
                <input class="form-control form-control-lg" name="search" value="{{ $search }}" placeholder="Cari produk tidur: kasur, bantal, bed set...">
            </div>
            <div class="col-lg-2 d-grid">
                <button class="btn btn-primary btn-lg">Cari</button>
            </div>
        </form>
        @if($search !== '')
            <p class="mb-0 mt-3 small text-secondary">Menampilkan hasil untuk: <span class="text-accent">"{{ $search }}"</span></p>
        @endif
    </section>

    <section id="produk">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h2 class="h5 mb-0">Pilihan Produk</h2>
            <span class="small text-secondary">Halaman {{ $products->currentPage() }} dari {{ $products->lastPage() }}</span>
        </div>

        <div class="row row-cols-1 row-cols-sm-2 row-cols-lg-4 g-3">
            @forelse($products as $product)
                <div class="col">
                    <article class="product-card h-100 d-flex flex-column">
                        <div class="product-media">
                            @if($product->image_01)
                                <img src="{{ asset('storage/' . $product->image_01) }}" alt="{{ $product->name }}">
                            @else
                                <span class="media-fallback">SLEEPS</span>
                            @endif
                        </div>
                        <div class="p-3 d-flex flex-column h-100">
                            <h3 class="h6 mb-2">{{ $product->name }}</h3>
                            <p class="small text-secondary mb-3">{{ \Illuminate\Support\Str::limit($product->details, 90) ?: 'Produk premium untuk kenyamanan tidur harian.' }}</p>
                            <div class="mt-auto">
                                <div class="price-tag mb-3">Rp {{ number_format($product->price, 0, ',', '.') }}</div>
                                @auth
                                    <form method="POST" action="{{ route('user.cart.add') }}" class="mb-2">
                                        @csrf
                                        <input type="hidden" name="product_id" value="{{ $product->id }}">
                                        <button class="btn btn-primary btn-sm w-100">+ Tambah ke Keranjang</button>
                                    </form>
                                    <form method="POST" action="{{ route('user.wishlist.toggle') }}">
                                        @csrf
                                        <input type="hidden" name="product_id" value="{{ $product->id }}">
                                        <button class="btn btn-outline-primary btn-sm w-100">Simpan ke Wishlist</button>
                                    </form>
                                @else
                                    <a href="{{ route('user.login') }}" class="btn btn-outline-primary btn-sm w-100">Login untuk beli</a>
                                @endauth
                            </div>
                        </div>
                    </article>
                </div>
            @empty
                <div class="col-12">
                    <div class="alert alert-secondary mb-0">Produk tidak ditemukan. Coba kata kunci lain.</div>
                </div>
            @endforelse
        </div>

        <div class="mt-4">
            {{ $products->links() }}
        </div>
    </section>
</div>
@endsection

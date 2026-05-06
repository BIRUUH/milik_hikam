@extends('layouts.app')

@section('content')
<div class="row justify-content-center">
    <div class="col-md-6 col-lg-5">
        <div class="card p-4">
            <span class="badge-soft mb-2">Masuk Akun</span>
            <h1 class="h4 mb-1">Welcome Back</h1>
            <p class="text-muted-soft mb-3">Lanjutkan belanja produk tidur favoritmu.</p>
            <form method="POST" action="{{ route('user.login.submit') }}">
                @csrf
                <input class="form-control mb-2" name="email" type="email" placeholder="Email" required>
                <input class="form-control mb-3" name="password" type="password" placeholder="Password" required>
                <button class="btn btn-primary w-100">Login</button>
            </form>
            <p class="text-muted-soft small mb-0 mt-3">Belum punya akun? <a href="{{ route('user.register') }}" class="text-accent">Daftar sekarang</a>.</p>
        </div>
    </div>
</div>
@endsection

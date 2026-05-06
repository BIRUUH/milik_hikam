@extends('layouts.app')

@section('content')
<div class="row justify-content-center">
    <div class="col-md-6 col-lg-5">
        <div class="card p-4">
            <span class="badge-soft mb-2">Daftar Baru</span>
            <h1 class="h4 mb-1">Buat Akun Sleeps</h1>
            <p class="text-muted-soft mb-3">Simpan wishlist dan checkout lebih cepat.</p>
            <form method="POST" action="{{ route('user.register.submit') }}">
                @csrf
                <input class="form-control mb-2" name="name" placeholder="Nama" required>
                <input class="form-control mb-2" name="email" type="email" placeholder="Email" required>
                <input class="form-control mb-2" name="password" type="password" placeholder="Password" required>
                <input class="form-control mb-3" name="password_confirmation" type="password" placeholder="Konfirmasi Password" required>
                <button class="btn btn-primary w-100">Daftar</button>
            </form>
            <p class="text-muted-soft small mb-0 mt-3">Sudah punya akun? <a href="{{ route('user.login') }}" class="text-accent">Login di sini</a>.</p>
        </div>
    </div>
</div>
@endsection

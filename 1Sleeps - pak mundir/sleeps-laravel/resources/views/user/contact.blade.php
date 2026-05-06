@extends('layouts.app')

@section('content')
<div class="row justify-content-center">
    <div class="col-lg-8">
        <div class="card p-4">
            <h1 class="h4 mb-1">Kontak Kami</h1>
            <p class="text-muted-soft mb-3">Tim Sleeps siap bantu pertanyaan produk dan pesananmu.</p>
            <form method="POST" action="{{ route('user.contact.store') }}" class="row g-2">
                @csrf
                <div class="col-md-6">
                    <input class="form-control" name="name" value="{{ auth()->user()->name }}" placeholder="Nama" required>
                </div>
                <div class="col-md-6">
                    <input class="form-control" name="email" value="{{ auth()->user()->email }}" type="email" placeholder="Email" required>
                </div>
                <div class="col-12">
                    <input class="form-control" name="number" placeholder="Nomor HP">
                </div>
                <div class="col-12">
                    <textarea class="form-control" name="message" placeholder="Tulis pesan kamu" rows="5" required></textarea>
                </div>
                <div class="col-12 d-grid">
                    <button class="btn btn-primary">Kirim Pesan</button>
                </div>
            </form>
        </div>
    </div>
</div>
@endsection

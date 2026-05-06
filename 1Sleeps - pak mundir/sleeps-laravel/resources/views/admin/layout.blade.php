<!doctype html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $title ?? 'Admin Sleeps' }}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background:#161c20; color:#f5f8fa; }
        .navbar, .card { background:#1d252b !important; border-color:#2f3a42 !important; }
        .table { color:#f5f8fa; }
        .form-control, .form-select { background:#263039; border-color:#2f3a42; color:#f5f8fa; }
    </style>
</head>
<body>
<nav class="navbar border-bottom mb-4">
    <div class="container d-flex justify-content-between">
        <a class="navbar-brand text-info" href="{{ route('admin.dashboard') }}">Admin Sleeps</a>
        <div class="d-flex gap-2">
            <a class="btn btn-sm btn-outline-info" href="{{ route('admin.products.index') }}">Produk</a>
            <a class="btn btn-sm btn-outline-info" href="{{ route('admin.orders.index') }}">Pesanan</a>
            <a class="btn btn-sm btn-outline-info" href="{{ route('admin.messages.index') }}">Pesan</a>
            <form method="POST" action="{{ route('admin.logout') }}">@csrf<button class="btn btn-sm btn-danger">Logout</button></form>
        </div>
    </div>
</nav>
<div class="container pb-5">
    @if(session('success'))<div class="alert alert-success">{{ session('success') }}</div>@endif
    @if($errors->any())<div class="alert alert-danger">{{ $errors->first() }}</div>@endif
    @yield('content')
</div>
</body>
</html>

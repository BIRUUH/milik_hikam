<!doctype html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ $title ?? 'Sleeps' }}</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        :root {
            --bg: #0d1317;
            --bg-soft: #141d22;
            --surface: #1a252c;
            --surface-2: #22313a;
            --surface-border: #2f414d;
            --text: #eef4f7;
            --muted: #aebdc8;
            --primary: #58b2b5;
            --primary-2: #7fd4d6;
            --accent: #f7be78;
            --danger: #dc5f6f;
        }

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            min-height: 100vh;
            background: radial-gradient(circle at 10% 0%, #1f2f39 0%, transparent 35%),
                        radial-gradient(circle at 100% 20%, #1d3840 0%, transparent 35%),
                        var(--bg);
            color: var(--text);
            font-family: 'Plus Jakarta Sans', sans-serif;
        }

        .main-nav {
            backdrop-filter: blur(10px);
            background: rgba(13, 19, 23, 0.9) !important;
            border-bottom: 1px solid var(--surface-border);
        }

        .navbar-toggler:focus {
            box-shadow: none;
        }

        .navbar-toggler-icon {
            filter: invert(1) brightness(1.4);
        }

        .brand-mark {
            width: 0.7rem;
            height: 0.7rem;
            border-radius: 999px;
            background: linear-gradient(135deg, var(--accent), var(--primary));
            box-shadow: 0 0 14px rgba(127, 212, 214, 0.5);
        }

        .navbar-brand {
            color: var(--text) !important;
            font-weight: 700;
            letter-spacing: 0.02em;
        }

        .nav-link {
            color: var(--muted) !important;
            font-weight: 500;
        }

        .nav-link:hover,
        .nav-link:focus,
        .nav-link.active {
            color: var(--primary-2) !important;
        }

        .content-shell {
            max-width: 1180px;
        }

        .card,
        .panel {
            background: var(--surface) !important;
            border: 1px solid var(--surface-border) !important;
            border-radius: 1rem;
            color: var(--text);
        }

        .btn {
            border-radius: 0.75rem;
            font-weight: 600;
        }

        .btn-primary,
        .btn-info {
            background: linear-gradient(135deg, #52a5a8 0%, #5db7ba 100%);
            border-color: #5db7ba;
            color: #082427;
        }

        .btn-primary:hover,
        .btn-info:hover {
            background: #68c2c5;
            border-color: #68c2c5;
            color: #082427;
        }

        .btn-outline-primary {
            color: var(--primary-2);
            border-color: #4f8d98;
        }

        .btn-outline-primary:hover {
            color: #07252a;
            background: var(--primary-2);
            border-color: var(--primary-2);
        }

        .btn-danger {
            background: var(--danger);
            border-color: var(--danger);
        }

        .text-accent {
            color: var(--primary-2) !important;
        }

        .text-warm {
            color: var(--accent);
        }

        .text-muted-soft {
            color: var(--muted) !important;
        }

        .form-control,
        .form-select,
        .form-control:focus,
        .form-select:focus {
            background: var(--bg-soft);
            border-color: var(--surface-border);
            color: var(--text);
            box-shadow: none;
        }

        .form-control::placeholder,
        textarea::placeholder {
            color: #8fa2ae;
        }

        .table {
            --bs-table-bg: transparent;
            --bs-table-border-color: var(--surface-border);
            --bs-table-color: var(--text);
        }

        .table > :not(caption) > * > * {
            padding-top: 0.9rem;
            padding-bottom: 0.9rem;
        }

        .badge-soft {
            display: inline-flex;
            align-items: center;
            border: 1px solid #3f555f;
            background: rgba(18, 29, 34, 0.7);
            color: #c7d5de;
            border-radius: 999px;
            padding: 0.22rem 0.7rem;
            font-size: 0.75rem;
            font-weight: 600;
        }

        .alert {
            border-radius: 0.9rem;
            border: 1px solid transparent;
        }

        .alert-success {
            background: rgba(29, 87, 80, 0.35);
            color: #b7efe5;
            border-color: rgba(74, 190, 165, 0.45);
        }

        .alert-danger {
            background: rgba(111, 34, 46, 0.35);
            color: #ffd2da;
            border-color: rgba(218, 102, 128, 0.5);
        }

        .alert-info,
        .alert-secondary {
            background: rgba(34, 49, 58, 0.75);
            color: #d1dee7;
            border-color: #39505e;
        }

        .pagination {
            --bs-pagination-bg: var(--surface);
            --bs-pagination-color: #c8d7df;
            --bs-pagination-border-color: var(--surface-border);
            --bs-pagination-hover-bg: #253843;
            --bs-pagination-hover-color: var(--text);
            --bs-pagination-hover-border-color: #41606f;
            --bs-pagination-active-bg: var(--primary);
            --bs-pagination-active-border-color: var(--primary);
            --bs-pagination-active-color: #092326;
            --bs-pagination-disabled-bg: #1a252c;
            --bs-pagination-disabled-color: #617683;
        }

        @media (max-width: 991.98px) {
            .navbar-collapse {
                margin-top: 0.75rem;
                border: 1px solid var(--surface-border);
                border-radius: 0.75rem;
                padding: 0.75rem;
                background: rgba(21, 31, 37, 0.96);
            }
        }
    </style>
    @stack('page_styles')
</head>
<body>
<nav class="navbar navbar-expand-lg sticky-top main-nav py-3 mb-4">
    <div class="container content-shell">
        <a class="navbar-brand d-inline-flex align-items-center gap-2" href="{{ route('user.home') }}">
            <span class="brand-mark"></span>
            <span>Sleeps</span>
        </a>

        <button class="navbar-toggler border-0 text-white" type="button" data-bs-toggle="collapse" data-bs-target="#userNavbar" aria-controls="userNavbar" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="userNavbar">
            @auth
                <ul class="navbar-nav me-auto mb-2 mb-lg-0 gap-lg-2">
                    <li class="nav-item"><a class="nav-link" href="{{ route('user.home') }}">Home</a></li>
                    <li class="nav-item"><a class="nav-link" href="{{ route('user.orders.index') }}">Pesanan</a></li>
                    <li class="nav-item"><a class="nav-link" href="{{ route('user.contact') }}">Kontak</a></li>
                </ul>
            @endauth

            <div class="ms-lg-auto d-flex flex-wrap gap-2 align-items-center">
                @auth
                    <a class="btn btn-sm btn-outline-primary" href="{{ route('user.wishlist.index') }}">Wishlist ({{ auth()->user()->wishlists()->count() }})</a>
                    <a class="btn btn-sm btn-outline-primary" href="{{ route('user.cart.index') }}">Keranjang ({{ auth()->user()->carts()->sum('quantity') }})</a>
                    <a class="btn btn-sm btn-outline-primary" href="{{ route('user.profile') }}">{{ session('user_name', auth()->user()->name) }}</a>
                    <form method="POST" action="{{ route('user.logout') }}" class="m-0">@csrf<button class="btn btn-sm btn-danger">Logout</button></form>
                @else
                    <a class="btn btn-sm btn-outline-primary" href="{{ route('user.login') }}">Login</a>
                    <a class="btn btn-sm btn-primary" href="{{ route('user.register') }}">Register</a>
                @endauth
            </div>
        </div>
    </div>
</nav>

<main class="container content-shell pb-5">
    @if(session('success'))
        <div class="alert alert-success">{{ session('success') }}</div>
    @endif

    @if($errors->any())
        <div class="alert alert-danger">{{ $errors->first() }}</div>
    @endif

    @yield('content')
</main>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>

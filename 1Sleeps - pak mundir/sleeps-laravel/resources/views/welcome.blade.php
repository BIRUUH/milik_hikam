<!doctype html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ config('app.name', 'Sleeps') }}</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --bg: #0d1317;
            --surface: #1a252c;
            --border: #2f414d;
            --text: #eef4f7;
            --muted: #9bb0bd;
            --primary: #7fd4d6;
            --accent: #f7be78;
        }

        * { box-sizing: border-box; }

        body {
            margin: 0;
            min-height: 100vh;
            font-family: 'Plus Jakarta Sans', sans-serif;
            color: var(--text);
            background: radial-gradient(circle at 0% 0%, #21343e 0%, transparent 35%),
                        radial-gradient(circle at 100% 20%, #183139 0%, transparent 35%),
                        var(--bg);
            display: grid;
            place-items: center;
            padding: 1.25rem;
        }

        .card {
            width: min(920px, 100%);
            border: 1px solid var(--border);
            background: linear-gradient(140deg, #162129 0%, #1e2c34 100%);
            border-radius: 1.25rem;
            padding: clamp(1.25rem, 3vw, 2rem);
        }

        h1 {
            margin: 0 0 0.75rem;
            font-size: clamp(1.8rem, 4.5vw, 3rem);
            line-height: 1.12;
        }

        p {
            margin: 0;
            color: var(--muted);
            max-width: 56ch;
            line-height: 1.6;
        }

        .actions {
            margin-top: 1.4rem;
            display: flex;
            flex-wrap: wrap;
            gap: 0.65rem;
        }

        .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            height: 2.7rem;
            padding: 0 1.1rem;
            border-radius: 0.75rem;
            text-decoration: none;
            font-weight: 700;
            border: 1px solid transparent;
        }

        .btn-primary {
            background: linear-gradient(130deg, #7fd4d6 0%, #58b2b5 100%);
            color: #052429;
        }

        .btn-outline {
            color: var(--primary);
            border-color: #4e8790;
            background: rgba(13, 19, 23, 0.55);
        }

        .badge {
            display: inline-block;
            margin-bottom: 0.9rem;
            font-weight: 700;
            letter-spacing: 0.05em;
            text-transform: uppercase;
            color: var(--accent);
            font-size: 0.76rem;
        }
    </style>
</head>
<body>
    <section class="card">
        <span class="badge">Sleeps Store</span>
        <h1>Belanja perlengkapan tidur dengan tampilan yang lebih nyaman.</h1>
        <p>Landing ini sudah dipoles agar lebih jelas dan informatif. Kalau route utama diarahkan ke halaman produk, kamu tetap bisa akses area auth dan katalog tanpa UI default Laravel.</p>
        <div class="actions">
            <a class="btn btn-primary" href="{{ route('user.home') }}">Masuk Katalog</a>
            @if (Route::has('user.login'))
                <a class="btn btn-outline" href="{{ route('user.login') }}">Login</a>
            @endif
            @if (Route::has('user.register'))
                <a class="btn btn-outline" href="{{ route('user.register') }}">Register</a>
            @endif
        </div>
    </section>
</body>
</html>

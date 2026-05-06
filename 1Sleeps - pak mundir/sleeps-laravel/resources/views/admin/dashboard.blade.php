@extends('admin.layout')
@section('content')
<div class="row g-3 mb-3">
<div class="col-md-2"><div class="card p-3">Produk<br><strong>{{ $stats['total_products'] }}</strong></div></div>
<div class="col-md-2"><div class="card p-3">User<br><strong>{{ $stats['total_users'] }}</strong></div></div>
<div class="col-md-2"><div class="card p-3">Pesanan<br><strong>{{ $stats['total_orders'] }}</strong></div></div>
<div class="col-md-2"><div class="card p-3">Pending<br><strong>{{ $stats['pending_payments'] }}</strong></div></div>
<div class="col-md-2"><div class="card p-3">Revenue<br><strong>Rp {{ number_format($stats['total_revenue'],0,',','.') }}</strong></div></div>
<div class="col-md-2"><div class="card p-3">Pesan<br><strong>{{ $stats['total_messages'] }}</strong></div></div>
</div>
<div class="card p-3"><h5>Pesanan Terbaru</h5><table class="table"><thead><tr><th>ID</th><th>Nama</th><th>Total</th><th>Status</th></tr></thead><tbody>@foreach($recentOrders as $order)<tr><td>#{{ $order->id }}</td><td>{{ $order->name }}</td><td>Rp {{ number_format($order->total_price,0,',','.') }}</td><td>{{ $order->payment_status }}</td></tr>@endforeach</tbody></table></div>
@endsection

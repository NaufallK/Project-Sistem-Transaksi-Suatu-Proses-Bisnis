@extends('layouts.app')

@section('title', 'Tambah Role')

@section('content')
    <h1>Tambah Role</h1>

    <form action="{{ route('role.store') }}" method="POST" class="card">
        @csrf
        <div class="row">
            <div>
                <label for="nama_role">Nama Role</label>
                <input type="text" name="nama_role" id="nama_role" value="{{ old('nama_role') }}" placeholder="Contoh: Supervisor" required>
            </div>
            <div><button type="submit">Simpan</button></div>
        </div>
    </form>

    <a href="{{ route('role.index') }}">&larr; Kembali ke daftar role</a>
@endsection

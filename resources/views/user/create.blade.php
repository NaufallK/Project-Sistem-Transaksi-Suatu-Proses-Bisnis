@extends('layouts.app')

@section('title', 'Tambah User')

@section('content')
    <h1>Tambah User</h1>

    <form action="{{ route('user.store') }}" method="POST" class="card">
        @csrf
        <div class="row">
            <div>
                <label for="username">Username</label>
                <input type="text" name="username" id="username" value="{{ old('username') }}" required>
            </div>
            <div>
                <label for="password">Password</label>
                <input type="password" name="password" id="password" minlength="4" required>
            </div>
            <div>
                <label for="idrole">Role</label>
                <select name="idrole" id="idrole" required>
                    <option value="">Pilih role</option>
                    @foreach ($roles as $role)
                        <option value="{{ $role->idrole }}" @selected(old('idrole') == $role->idrole)>{{ $role->nama_role }}</option>
                    @endforeach
                </select>
            </div>
            <div><button type="submit">Simpan</button></div>
        </div>
    </form>

    <a href="{{ route('user.index') }}">&larr; Kembali ke daftar user</a>
@endsection

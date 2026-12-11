@extends('layouts.app')

@section('title', 'Edit User')

@section('content')
    <h1>Edit User</h1>

    <form action="{{ route('user.update', $user->iduser) }}" method="POST" class="card">
        @csrf
        @method('PUT')
        <div class="row">
            <div>
                <label for="username">Username</label>
                <input type="text" name="username" id="username" value="{{ old('username', $user->username) }}" required>
            </div>
            <div>
                <label for="password">Password baru</label>
                <input type="password" name="password" id="password" minlength="4">
                <span class="muted">Kosongkan bila tidak ingin mengganti password.</span>
            </div>
            <div>
                <label for="idrole">Role</label>
                <select name="idrole" id="idrole" required>
                    @foreach ($roles as $role)
                        <option value="{{ $role->idrole }}" @selected(old('idrole', $user->idrole) == $role->idrole)>{{ $role->nama_role }}</option>
                    @endforeach
                </select>
            </div>
            <div><button type="submit">Perbarui</button></div>
        </div>
    </form>

    <a href="{{ route('user.index') }}">&larr; Kembali ke daftar user</a>
@endsection

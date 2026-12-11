@extends('layouts.app')

@section('title', 'Edit Role')

@section('content')
    <h1>Edit Role</h1>

    <form action="{{ route('role.update', $role->idrole) }}" method="POST" class="card">
        @csrf
        @method('PUT')
        <div class="row">
            <div>
                <label for="nama_role">Nama Role</label>
                <input type="text" name="nama_role" id="nama_role" value="{{ old('nama_role', $role->nama_role) }}" required>
            </div>
            <div><button type="submit">Perbarui</button></div>
        </div>
    </form>

    <a href="{{ route('role.index') }}">&larr; Kembali ke daftar role</a>
@endsection

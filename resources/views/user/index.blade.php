@extends('layouts.app')

@section('title', 'Data User')

@section('content')
    <h1>Data User</h1>

    <div class="actions">
        <a href="{{ route('user.create') }}"><button type="button">Tambah User</button></a>
    </div>

    <table>
        <thead>
            <tr>
                <th>ID</th>
                <th>Username</th>
                <th>Role</th>
                <th>Aksi</th>
            </tr>
        </thead>
        <tbody>
            @forelse ($users as $user)
                <tr>
                    <td>{{ $user->iduser }}</td>
                    <td>{{ $user->username }}</td>
                    <td>{{ $user->nama_role }}</td>
                    <td style="display: flex; gap: 6px;">
                        <a href="{{ route('user.edit', $user->iduser) }}"><button type="button" style="background: #506173;">Edit</button></a>
                        <form action="{{ route('user.destroy', $user->iduser) }}" method="POST" onsubmit="return confirm('Hapus user ini?')">
                            @csrf
                            @method('DELETE')
                            <button type="submit" style="background: #a83232;">Hapus</button>
                        </form>
                    </td>
                </tr>
            @empty
                <tr>
                    <td colspan="4">Belum ada data user.</td>
                </tr>
            @endforelse
        </tbody>
    </table>
@endsection

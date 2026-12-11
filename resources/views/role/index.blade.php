@extends('layouts.app')

@section('title', 'Data Role')

@section('content')
    <h1>Data Role</h1>

    <div class="actions">
        <a href="{{ route('role.create') }}"><button type="button">Tambah Role</button></a>
    </div>

    <table>
        <thead>
            <tr>
                <th>ID</th>
                <th>Nama Role</th>
                <th>Total User</th>
                <th>Aksi</th>
            </tr>
        </thead>
        <tbody>
            @forelse ($roles as $role)
                <tr>
                    <td>{{ $role->idrole }}</td>
                    <td>{{ $role->nama_role }}</td>
                    <td>{{ $role->total_user }} orang</td>
                    <td style="display: flex; gap: 6px;">
                        <a href="{{ route('role.edit', $role->idrole) }}"><button type="button" style="background: #506173;">Edit</button></a>
                        <form action="{{ route('role.destroy', $role->idrole) }}" method="POST" onsubmit="return confirm('Hapus role ini?')">
                            @csrf
                            @method('DELETE')
                            <button type="submit" style="background: #a83232;">Hapus</button>
                        </form>
                    </td>
                </tr>
            @empty
                <tr>
                    <td colspan="4">Belum ada data role.</td>
                </tr>
            @endforelse
        </tbody>
    </table>
@endsection

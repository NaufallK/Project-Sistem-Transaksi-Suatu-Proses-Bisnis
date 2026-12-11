<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class RoleController extends Controller
{
    public function index()
    {
        $roles = DB::select('SELECT idrole, nama_role, total_user FROM view_role ORDER BY idrole ASC');
        return view('role.index', compact('roles'));
    }

    public function create()
    {
        return view('role.create');
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'nama_role' => ['required', 'string', 'max:50'],
        ]);

        DB::statement('INSERT INTO role (nama_role) VALUES (?)', [
            $validated['nama_role'],
        ]);

        return redirect()->route('role.index')->with('success', 'Role berhasil ditambahkan.');
    }

    public function edit($id)
    {
        $role = DB::selectOne('SELECT idrole, nama_role FROM role WHERE idrole = ?', [$id]);

        if (! $role) {
            return redirect()->route('role.index')->withErrors(['role' => 'Role tidak ditemukan.']);
        }

        return view('role.edit', compact('role'));
    }

    public function update(Request $request, $id)
    {
        $validated = $request->validate([
            'nama_role' => ['required', 'string', 'max:50'],
        ]);

        DB::statement('UPDATE role SET nama_role = ? WHERE idrole = ?', [
            $validated['nama_role'],
            $id,
        ]);

        return redirect()->route('role.index')->with('success', 'Role berhasil diperbarui.');
    }

    public function destroy($id)
    {
        $used = DB::selectOne('SELECT COUNT(*) AS total FROM user WHERE idrole = ?', [$id]);
        if (($used->total ?? 0) > 0) {
            return redirect()->route('role.index')->withErrors(['role' => 'Role sedang digunakan oleh user, tidak dapat dihapus.']);
        }

        DB::statement('DELETE FROM role WHERE idrole = ?', [$id]);

        return redirect()->route('role.index')->with('success', 'Role berhasil dihapus.');
    }
}

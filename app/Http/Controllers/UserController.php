<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class UserController extends Controller
{
    public function index()
    {
        // Menggunakan VIEW view_user_role agar nama role tampil tanpa JOIN manual.
        $users = DB::select('SELECT * FROM view_user_role ORDER BY iduser ASC');
        return view('user.index', compact('users'));
    }

    public function create()
    {
        $roles = DB::select('SELECT idrole, nama_role FROM role ORDER BY idrole ASC');
        return view('user.create', compact('roles'));
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'username' => ['required', 'string', 'max:100'],
            'password' => ['required', 'string', 'min:4'],
            'idrole'   => ['required', 'integer'],
        ]);

        // Password di-hash menggunakan SHA2 seperti data seeder di uts_pbd.sql.
        DB::statement(
            'INSERT INTO user (username, password, idrole) VALUES (?, SHA2(?,256), ?)',
            [$validated['username'], $validated['password'], (int) $validated['idrole']]
        );

        return redirect()->route('user.index')->with('success', 'User berhasil ditambahkan.');
    }

    public function edit($id)
    {
        $user  = DB::selectOne('SELECT iduser, username, idrole FROM user WHERE iduser = ?', [$id]);
        $roles = DB::select('SELECT idrole, nama_role FROM role ORDER BY idrole ASC');

        if (! $user) {
            return redirect()->route('user.index')->withErrors(['user' => 'User tidak ditemukan.']);
        }

        return view('user.edit', compact('user', 'roles'));
    }

    public function update(Request $request, $id)
    {
        $validated = $request->validate([
            'username' => ['required', 'string', 'max:100'],
            'idrole'   => ['required', 'integer'],
        ]);

        DB::statement(
            'UPDATE user SET username = ?, idrole = ? WHERE iduser = ?',
            [$validated['username'], (int) $validated['idrole'], $id]
        );

        // Ganti password hanya jika diisi.
        if ($request->filled('password')) {
            $request->validate(['password' => ['string', 'min:4']]);
            DB::statement(
                'UPDATE user SET password = SHA2(?,256) WHERE iduser = ?',
                [$request->input('password'), $id]
            );
        }

        return redirect()->route('user.index')->with('success', 'User berhasil diperbarui.');
    }

    public function destroy($id)
    {
        $used = DB::selectOne(
            'SELECT
                (SELECT COUNT(*) FROM pengadaan  WHERE iduser = ?) +
                (SELECT COUNT(*) FROM penerimaan WHERE iduser = ?) +
                (SELECT COUNT(*) FROM penjualan  WHERE iduser = ?) AS total',
            [$id, $id, $id]
        );

        if (($used->total ?? 0) > 0) {
            return redirect()->route('user.index')->withErrors(['user' => 'User memiliki riwayat transaksi, tidak dapat dihapus.']);
        }

        DB::statement('DELETE FROM user WHERE iduser = ?', [$id]);

        return redirect()->route('user.index')->with('success', 'User berhasil dihapus.');
    }
}

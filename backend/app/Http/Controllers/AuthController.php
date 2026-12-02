<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function login(Request $request)
    {
        $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
        ]);

        $email = strtolower(trim($request->email));

        $user = DB::table('temubalik_users')
            ->where('email', $email)
            ->first();

        // Login gagal
        if (!$user || !Hash::check($request->password, $user->password)) {

            DB::table('audit_logs')->insert([
                'actor_id' => null,
                'actor_type' => 'unknown_or_unverified',
                'event_type' => 'LOGIN_FAILED',
                'action' => 'LOGIN',
                'object_type' => 'user',
                'object_id' => null,
                'route' => '/api/login',
                'method' => 'POST',
                'result' => 'FAILURE',
                'status_code' => 401,
                'ip_address' => $request->ip(),
                'details' => json_encode([
                    'description' => 'Login gagal'
                ]),
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Email atau password salah.'
            ], 401);
        }

        // Login berhasil
        DB::table('audit_logs')->insert([
            'actor_id' => (string) $user->id,
            'actor_type' => 'user',
            'event_type' => 'LOGIN_SUCCESS',
            'action' => 'LOGIN',
            'object_type' => 'user',
            'object_id' => (string) $user->id,
            'route' => '/api/login',
            'method' => 'POST',
            'result' => 'SUCCESS',
            'status_code' => 200,
            'ip_address' => $request->ip(),
            'details' => json_encode([
                'description' => 'Login berhasil'
            ]),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Login berhasil.',
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'role' => $user->role,
            ],
        ]);
    }


    public function adminOnly(Request $request)
    {
        $request->validate([
            'email' => ['required', 'email'],
        ]);

        $email = strtolower(trim($request->email));

        $user = DB::table('temubalik_users')
            ->where('email', $email)
            ->first();

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Pengguna tidak ditemukan.'
            ], 404);
        }

        // Menolak pengguna yang bukan admin
        if ($user->role !== 'admin') {

            DB::table('audit_logs')->insert([
                'actor_id' => (string) $user->id,
                'actor_type' => $user->role,
                'event_type' => 'DENIED',
                'action' => 'ACCESS_ADMIN_ONLY',
                'object_type' => 'admin_function',
                'object_id' => 'admin-only',
                'route' => '/api/admin-only',
                'method' => 'POST',
                'result' => 'FAILURE',
                'status_code' => 403,
                'ip_address' => $request->ip(),
                'details' => json_encode([
                    'description' => 'Pengguna ditolak saat mengakses fungsi khusus admin'
                ]),
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Akses ditolak. Hanya admin yang dapat mengakses fungsi ini.'
            ], 403);
        }

        return response()->json([
            'success' => true,
            'message' => 'Akses admin berhasil.'
        ]);
    }
}

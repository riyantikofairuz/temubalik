<?php

namespace App\Http\Controllers;

use App\Models\TemubalikUser;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    /**
     * POST /api/login
     * Autentikasi pengguna menggunakan tabel temubalik_users dan menerbitkan Bearer token Sanctum.
     */
    public function login(Request $request)
    {
        $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
        ]);

        $email = strtolower(trim($request->email));

        $user = TemubalikUser::where('email', $email)->first();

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
                    'description' => 'Login gagal',
                ]),
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Email atau password salah.',
            ], 401);
        }

        // Terbitkan Bearer token Sanctum (hanya hash SHA-256 yang disimpan di personal_access_tokens)
        $token = $user->createToken('temubalik-mobile')->plainTextToken;

        // Login berhasil (tidak mencatat plaintext token maupun password ke audit_logs)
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
                'description' => 'Login berhasil',
            ]),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Login berhasil.',
            'token' => $token,
            'token_type' => 'Bearer',
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'role' => $user->role,
            ],
        ]);
    }

    /**
     * GET /api/me
     * Mengembalikan profil pengguna yang sedang terautentikasi melalui Bearer token Sanctum.
     */
    public function me(Request $request)
    {
        $user = $request->user();

        return response()->json([
            'success' => true,
            'message' => 'Data profil pengguna berhasil diambil.',
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'role' => $user->role,
            ],
        ]);
    }

    /**
     * POST /api/logout
     * Mencabut (menghapus) Bearer token Sanctum yang sedang digunakan pada request saat ini.
     */
    public function logout(Request $request)
    {
        $user = $request->user();
        $currentToken = $user?->currentAccessToken();

        if ($currentToken && method_exists($currentToken, 'delete')) {
            $currentToken->delete();
        }

        DB::table('audit_logs')->insert([
            'actor_id' => (string) $user->id,
            'actor_type' => $user->role ?? 'user',
            'event_type' => 'LOGOUT_SUCCESS',
            'action' => 'LOGOUT',
            'object_type' => 'user',
            'object_id' => (string) $user->id,
            'route' => '/api/logout',
            'method' => 'POST',
            'result' => 'SUCCESS',
            'status_code' => 200,
            'ip_address' => $request->ip(),
            'details' => json_encode([
                'description' => 'Logout berhasil dan token dicabut',
            ]),
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Logout berhasil.',
        ]);
    }

    /**
     * POST /api/admin-only
     * Memeriksa otorisasi admin berdasarkan identitas pengguna dari Bearer token ($request->user()),
     * bukan dari parameter email pada request body.
     */
    public function adminOnly(Request $request)
    {
        $user = $request->user();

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
                    'description' => 'Pengguna ditolak saat mengakses fungsi khusus admin',
                ]),
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Akses ditolak. Hanya admin yang dapat mengakses fungsi ini.',
            ], 403);
        }

        return response()->json([
            'success' => true,
            'message' => 'Akses admin berhasil.',
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'role' => $user->role,
            ],
        ]);
    }
}

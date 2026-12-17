<?php

namespace App\Models;

use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class TemubalikUser extends Authenticatable
{
    use HasApiTokens, Notifiable;

    /**
     * Nama tabel pengguna aplikasi TemuBalik.
     *
     * @var string
     */
    protected $table = 'temubalik_users';

    /**
     * Kolom yang dapat diisi secara mass-assignment.
     *
     * @var list<string>
     */
    protected $fillable = [
        'name',
        'email',
        'password',
        'role',
    ];

    /**
     * Kolom sensitif yang disembunyikan saat serialisasi JSON/array.
     *
     * @var list<string>
     */
    protected $hidden = [
        'password',
    ];

    /**
     * Konversi tipe atribut model.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'password' => 'hashed',
        ];
    }
}

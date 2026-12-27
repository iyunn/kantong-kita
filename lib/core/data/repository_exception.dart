import 'dart:async';

import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

/// Jenis kegagalan data yang perlu dibedakan UI (pesan & aksi berbeda).
enum RepositoryFailure {
  /// Tanpa koneksi / server tidak menjawab → "Coba lagi".
  network,

  /// Data tidak memenuhi aturan database (kosong, terlalu panjang, jenis
  /// kategori tidak cocok, rujukan tidak ada, …).
  invalid,

  /// Sudah ada (unik), mis. kunci kategori bawaan dobel.
  duplicate,

  /// Baris tidak ditemukan (atau bukan milik user — RLS menyembunyikannya).
  notFound,

  /// Ditolak RLS / sesi habis → masuk ulang.
  forbidden,

  unknown,
}

class RepositoryException implements Exception {
  const RepositoryException(this.failure, [this.detail]);

  final RepositoryFailure failure;

  /// Pesan asli untuk log/debug — **bukan** untuk ditampilkan ke user.
  final String? detail;

  @override
  String toString() => 'RepositoryException(${failure.name}: $detail)';
}

/// Kode error PostgreSQL/PostgREST → [RepositoryFailure].
RepositoryFailure mapPostgresCode(String? code) => switch (code) {
  '23505' => RepositoryFailure.duplicate,
  // check (termasuk trigger validasi kita), FK, not null, format, terlalu panjang
  '23514' ||
  '23503' ||
  '23502' ||
  '22P02' ||
  '22001' => RepositoryFailure.invalid,
  '42501' => RepositoryFailure.forbidden,
  'PGRST301' || 'PGRST302' || '401' => RepositoryFailure.forbidden,
  'PGRST116' || 'P0002' => RepositoryFailure.notFound,
  _ => RepositoryFailure.unknown,
};

/// Semua error dari Supabase/jaringan → [RepositoryException].
RepositoryException toRepositoryException(Object error) => switch (error) {
  RepositoryException() => error,
  PostgrestException(:final code, :final message) => RepositoryException(
    mapPostgresCode(code),
    '$code $message',
  ),
  ClientException(:final message) => RepositoryException(
    RepositoryFailure.network,
    message,
  ),
  TimeoutException(:final message) => RepositoryException(
    RepositoryFailure.network,
    message,
  ),
  _ => RepositoryException(RepositoryFailure.unknown, '$error'),
};

/// Menjalankan [action] dan menerjemahkan error-nya. Dipakai di setiap
/// method repository Supabase agar UI hanya mengenal [RepositoryException].
Future<T> guardRepository<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on Object catch (error, stackTrace) {
    Error.throwWithStackTrace(toRepositoryException(error), stackTrace);
  }
}

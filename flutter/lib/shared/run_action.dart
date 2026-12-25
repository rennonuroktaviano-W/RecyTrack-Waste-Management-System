import 'package:flutter/material.dart';

import '../core/app_failure.dart';

/// Menjalankan aksi dan menampilkan pesan jika gagal. True jika berhasil.
Future<bool> runAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    return true;
  } on Exception catch (error) {
    debugPrint('$error');
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failureMessage(error))));
    return false;
  }
}

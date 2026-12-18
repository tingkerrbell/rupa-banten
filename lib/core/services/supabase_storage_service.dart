import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dart:io';

class SupabaseStorageService extends GetxService {
  final SupabaseClient _client;

  SupabaseStorageService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Future<String> uploadFile({
    required String bucket,
    required String filePath,
    required String storagePath,
  }) async {
    await _client.storage
        .from(bucket)
        .upload(
          storagePath,
          File(filePath),
          fileOptions: const FileOptions(upsert: true),
        );

    return _client.storage.from(bucket).getPublicUrl(storagePath);
  }

  Future<void> deleteFile({
    required String bucket,
    required String storagePath,
  }) async {
    await _client.storage.from(bucket).remove([storagePath]);
  }

  String getPublicUrl({required String bucket, required String storagePath}) {
    return _client.storage.from(bucket).getPublicUrl(storagePath);
  }
}

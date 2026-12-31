import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_provider.dart';

final productPhotoUrlProvider = FutureProvider.autoDispose
    .family<String?, String>((ref, fotoRuta) async {
      final path = fotoRuta.trim();
      if (path.isEmpty) {
        return null;
      }
      try {
        final client = ref.watch(supabaseClientProvider);
        return await client.storage
            .from('productos')
            .createSignedUrl(path, 3600);
      } catch (_) {
        return null;
      }
    });

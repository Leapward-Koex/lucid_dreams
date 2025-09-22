import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';
import 'package:lucid_dreams/providers/api_provider.dart';
import 'package:lucid_dreams/providers/image_state_providers/image_list_provider.dart';

class AuthorWidget extends HookWidget {
  final ImageData? imageData;

  const AuthorWidget({
    super.key,
    required this.imageData,
  });

  String getAuthorString() {
    if ((imageData?.author ?? "").isNotEmpty) {
      if (imageData!.apiProviderType == ApiProviderType.unsplash) {
        return 'Photo by ${imageData!.author} on Unsplash';
      }
      return 'By ${imageData!.author}';
    }
    return "";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: imageData == null
          ? Container()
          : Text(
              getAuthorString(),
              style: TextStyle(
                fontSize: 20,
                color: Colors.white.withOpacity(0.7),
                fontWeight: FontWeight.normal,
                decoration: TextDecoration.combine([]),
                shadows: [
                  Shadow(
                    blurRadius: 30.0,
                    color: Colors.black.withOpacity(0.7),
                    offset: const Offset(2.0, 2.0),
                  ),
                ],
              ),
            ),
    );
  }
}

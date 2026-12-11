import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class StoreNetworkImage extends StatelessWidget {
  const StoreNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
    this.placeholder,
    this.errorPlaceholder,
  });

  final String url;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorPlaceholder;

  @override
  Widget build(BuildContext context) => CachedNetworkImage(
    imageUrl: url,
    fit: fit,
    placeholder: (context, url) =>
        placeholder ??
        const Center(child: CircularProgressIndicator(strokeWidth: 2)),
    errorWidget: (context, url, error) =>
        errorPlaceholder ??
        Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
  );
}

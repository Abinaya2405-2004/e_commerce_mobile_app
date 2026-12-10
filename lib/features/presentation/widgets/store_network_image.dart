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
  Widget build(BuildContext context) => Image.network(
    url,
    fit: fit,
    loadingBuilder: (context, child, progress) {
      if (progress == null) return child;
      return placeholder ??
          Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              value: progress.expectedTotalBytes == null
                  ? null
                  : progress.cumulativeBytesLoaded /
                        progress.expectedTotalBytes!,
            ),
          );
    },
    errorBuilder: (context, error, stackTrace) =>
        errorPlaceholder ??
        Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
  );
}

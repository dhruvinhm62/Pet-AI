import 'package:cached_network_image/cached_network_image.dart';
import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class CustomNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final double? radius;
  final bool removeBottomBorderRadius;
  final BoxFit? fit;
  final bool cache;
  final bool isPetImage;
  final String? errorImage;
  final String? fallbackAsset;

  const CustomNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.radius,
    this.errorImage,
    this.fit,
    this.cache = true,
    this.isPetImage = false,
    this.removeBottomBorderRadius = false,
    this.fallbackAsset, 
  });

  @override
  Widget build(BuildContext context) {
    final devicePixelRatio = MediaQuery.of(context).devicePixelRatio;

    return ClipRRect(
      borderRadius: removeBottomBorderRadius
          ? const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            )
          : BorderRadius.circular(radius ?? 12),
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        memCacheHeight: (height != null && height!.isFinite)
            ? (height! * devicePixelRatio).round()
            : null,
        width: width,
        height: height,
        fit: fit ?? BoxFit.cover,
        placeholder: (context, url) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: AppColors.borderGrey2,
            borderRadius: removeBottomBorderRadius
                ? const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  )
                : BorderRadius.circular(radius ?? 12),
          ),
          child: const Center(
            child: CupertinoActivityIndicator(),
          ),
        ),
        errorWidget: (context, url, error) {
          if (fallbackAsset != null && isPetImage) {
            return Image.asset(
              fallbackAsset!,
              width: width,
              height: height,
              fit: BoxFit.contain,
            );
          }
          if (isPetImage) {
            return Align(
              alignment: Alignment.topRight,
              child: errorImage == null
                  ? SvgPicture.asset(
                      AppAssets.dogProfileSvg,
                      width: width,
                      height: height,
                      fit: BoxFit.contain,
                    )
                  : Image.asset(
                      errorImage!,
                      width: width,
                      height: height,
                      fit: BoxFit.contain,
                    ),
            );
          }
          return Container(
            width: width,
            height: height,
            color: AppColors.borderGrey2,
            child: const Icon(Icons.error, color: Colors.grey),
          );
        },
      ),
    );
  }
}
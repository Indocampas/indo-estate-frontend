// import 'package:flutter/material.dart';
// import '../../app/theme/app_colors.dart';
// import '../config/api_config.dart';
//
// class PropertyImage extends StatelessWidget {
//   const PropertyImage(
//       {super.key,
//       this.source,
//       this.fallbackAsset,
//       this.width,
//       this.height,
//       this.fit = BoxFit.cover,
//       this.icon = Icons.home_work_rounded});
//
//   final String? source;
//   final String? fallbackAsset;
//   final double? width;
//   final double? height;
//   final BoxFit fit;
//   final IconData icon;
//
//   @override
//   Widget build(BuildContext context) {
//     final value = source?.trim() ?? '';
//     Widget fallback() {
//       if (fallbackAsset != null &&
//           fallbackAsset!.isNotEmpty &&
//           !fallbackAsset!.startsWith('http')) {
//         return Image.asset(fallbackAsset!,
//             width: width,
//             height: height,
//             fit: fit,
//             errorBuilder: (_, __, ___) => _placeholder());
//       }
//       return _placeholder();
//     }
//
//     if (value.startsWith('https://') ||
//         value.startsWith('http://') ||
//         value.startsWith('/uploads/')) {
//       final imageUrl =
//           value.startsWith('/uploads/') ? '${ApiConfig.baseUrl}$value' : value;
//       return Image.network(imageUrl,
//           width: width,
//           height: height,
//           fit: fit,
//           errorBuilder: (_, __, ___) => fallback());
//     }
//     if (value.isNotEmpty) {
//       return Image.asset(value,
//           width: width,
//           height: height,
//           fit: fit,
//           errorBuilder: (_, __, ___) => fallback());
//     }
//     return fallback();
//   }
//
//   Widget _placeholder() => Container(
//       width: width,
//       height: height,
//       color: AppColors.skyBlue,
//       alignment: Alignment.center,
//       child: Icon(icon, size: 34, color: AppColors.royalBlue));
// }
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../config/api_config.dart';

class PropertyImage extends StatelessWidget {
  const PropertyImage(
      {super.key,
        this.source,
        this.fallbackAsset,
        this.width,
        this.height,
        this.fit = BoxFit.cover,
        this.icon = Icons.home_work_rounded});

  final String? source;
  final String? fallbackAsset;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final value = source?.trim() ?? '';
    Widget fallback() {
      if (fallbackAsset != null &&
          fallbackAsset!.isNotEmpty &&
          !fallbackAsset!.startsWith('http')) {
        return Image.asset(fallbackAsset!,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, __, ___) => _placeholder());
      }
      return _placeholder();
    }

    if (value.startsWith('https://') ||
        value.startsWith('http://') ||
        value.startsWith('/uploads/')) {
      final imageUrl =
      value.startsWith('/uploads/') ? '${ApiConfig.baseUrl}$value' : value;
      return Image.network(imageUrl,
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => fallback());
    }
    if (value.isNotEmpty) {
      return Image.asset(value,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => fallback());
    }
    return fallback();
  }

  Widget _placeholder() => Container(
      width: width,
      height: height,
      color: AppColors.skyBlue,
      alignment: Alignment.center,
      child: Icon(icon, size: 34, color: AppColors.royalBlue));
}
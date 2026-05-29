import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../utils/app_icons.dart';

class PetListItem extends StatelessWidget {
  final String petName;
  final String detail;
  final String? subDetail;

  const PetListItem({
    super.key,
    required this.petName,
    required this.detail,
    this.subDetail,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: SvgPicture.asset(
        AppIcons.pet,
        width: 24,
        height: 24,
      ),
      title: Text(
        petName,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(detail),
          if (subDetail != null)
            Text(
              subDetail!,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
        ],
      ),
      trailing: SvgPicture.asset(
        AppIcons.checkCircle,
        width: 20,
        height: 20,
      ),
    );
  }
}

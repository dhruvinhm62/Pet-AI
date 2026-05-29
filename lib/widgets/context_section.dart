import 'package:dog_ai_app/utils/app_assets.dart';
import 'package:dog_ai_app/utils/app_colors.dart';
import 'package:dog_ai_app/widgets/loading_dialog.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class ContextSection extends StatefulWidget {
  final bool isLoading;
  final List<dynamic> contexts;
  final bool showAll;
  final bool hasLoadedOnce;
  final String petName;
  final Future<void> Function(String id) onDelete;
  final Future<void> Function() onDeleteAll;
  final VoidCallback onToggleShowAll;
  final void Function(String text)? onContextTap;

  const ContextSection({
    super.key,
    required this.isLoading,
    required this.contexts,
    required this.showAll,
    required this.hasLoadedOnce,
    required this.petName,
    required this.onDelete,
    required this.onDeleteAll,
    required this.onToggleShowAll,
    this.onContextTap,
  });

  @override
  State<ContextSection> createState() => _ContextSectionState();
}

class _ContextSectionState extends State<ContextSection> {
  String? _deletingId;

  Future<void> _handleDelete(String id) async {
    setState(() {
      _deletingId = id;
    });
    try {
      await widget.onDelete(id);
    } finally {
      if (mounted) {
        setState(() {
          _deletingId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return const Center(child: SizedBox(width: 20, height: 20, child: LoadingDialog()));
    }

    final displayed = widget.showAll ? widget.contexts : widget.contexts.take(3).toList();
    final hasAny = widget.contexts.isNotEmpty;

    return Column(
      children: [
        if (displayed.isEmpty && widget.hasLoadedOnce)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Align(
              alignment: Alignment.center,
              child: Text(
                'Kein gespeicherter Kontext verfügbar',
                style: TextStyle(fontSize: 14, color: AppColors.grey4),
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          ...displayed.map((c) => _contextTile(c, widget.onContextTap, _deletingId == c.id)),
        const SizedBox(height: 20),
        // if (hasAny && !widget.showAll)
        //   Center(
        //     child: GestureDetector(onTap: widget.onToggleShowAll, child: SvgPicture.asset(AppAssets.kontextIcon)),
        //   ),
        // if (hasAny && widget.showAll)
          _toggleButton(widget.onToggleShowAll),
        const SizedBox(height: 20),
        Text(
          'Was ist dein Kontext? Hier können besonders wichtige Inhalte über deinen Hund gespeichert werden. Dazu könnten zum Beispiel Gewohnheiten, Vorlieben, gesundheitliche Hinweise oder spezielle Bedürfnisse gehören. Das hat zum Vorteil, dass die KI diese Informationen dauerhaft berücksichtigen und darauf Bezug nehmen kann. Du kannst den Kontext jederzeit anpassen oder löschen, wenn sich etwas ändert oder bestimmte Informationen nicht mehr relevant sind.',
          style: GoogleFonts.inter(fontSize: 10, color: AppColors.grey6, fontWeight: FontWeight.w500),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        if (hasAny)
        Center(
          child: GestureDetector(
            onTap: widget.onDeleteAll,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: AppColors.grey5, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(AppAssets.delete, height: 18,),
                  const SizedBox(width: 8),
                  Text(
                    'Kontext zurücksetzen',
                    style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.grey7,
                        height: 0
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _contextTile(dynamic ctx, void Function(String)? onTap, bool isDeleting) {
    return GestureDetector(
      onTap: onTap != null && !isDeleting ? () => onTap(ctx.text) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: AppColors.grey5, width: 1),
        ),
        child: Row(
          children: [
            Align(alignment: Alignment.centerLeft, child: Image.asset(AppAssets.dogProfilePng, height: 40)),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                ctx.text,
                style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.darkGrey),
                textAlign: TextAlign.left,
              ),
            ),
            SizedBox(width: 12),
            GestureDetector(
              onTap: isDeleting ? null : () => _handleDelete(ctx.id),
              child: isDeleting
                  ? Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: const CupertinoActivityIndicator(radius: 10),
                    )
                  : SvgPicture.asset(AppAssets.cancel, height: 30,),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toggleButton(VoidCallback onTap) {
    return  Center(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: AppColors.grey5, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(AppAssets.eye, height: 15,),
              const SizedBox(width: 8),
              Text(
                'Alles anzeigen',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.grey7,
                  height: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

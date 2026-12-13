import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../services/capture_service.dart';

/// What the worker sends when the work is done: both parts are optional
/// (BR-16, FR-053, FR-054).
class WorkSubmission {
  const WorkSubmission({this.note, this.photo});

  final String? note;
  final Uint8List? photo;
}

/// The worker's "I have done it" form (FR-055).
///
/// It only collects. Saving the job is left to `runJobAction`, so there is one
/// path that moves a job between states.
class SubmitWorkSheet extends StatefulWidget {
  const SubmitWorkSheet({super.key, this.capture});

  final CaptureService? capture;

  static const maxNoteLength = 500;

  /// Null when the worker closes the sheet without sending.
  static Future<WorkSubmission?> open(BuildContext context) =>
      showModalBottomSheet<WorkSubmission>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => const SubmitWorkSheet(),
      );

  @override
  State<SubmitWorkSheet> createState() => _SubmitWorkSheetState();
}

class _SubmitWorkSheetState extends State<SubmitWorkSheet> {
  final _note = TextEditingController();
  late final CaptureService _capture = widget.capture ?? CaptureService();
  Uint8List? _photo;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pick(Future<Uint8List?> Function() pick) async {
    final bytes = await pick();
    if (bytes != null && mounted) setState(() => _photo = bytes);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final photo = _photo;

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: BrandSizing.spaceMd,
        right: BrandSizing.spaceMd,
        top: BrandSizing.spaceMd,
        bottom: MediaQuery.viewInsetsOf(context).bottom + BrandSizing.spaceLg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(strings.submitWork, style: theme.textTheme.headlineMedium),
          const SizedBox(height: BrandSizing.spaceMd),
          TextField(
            controller: _note,
            maxLines: 3,
            maxLength: SubmitWorkSheet.maxNoteLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: strings.submitNoteHint),
          ),
          const SizedBox(height: BrandSizing.spaceSm),
          Text(strings.submitPhotoHint, style: theme.textTheme.labelSmall),
          const SizedBox(height: BrandSizing.spaceSm),
          if (photo != null) ...[
            ClipRRect(
              borderRadius: BrandRadius.mediumAll,
              child: Image.memory(
                photo,
                height: 160,
                fit: BoxFit.cover,
                semanticLabel: strings.submitPhotoHint,
              ),
            ),
            const SizedBox(height: BrandSizing.spaceSm),
          ],
          Wrap(
            spacing: BrandSizing.spaceSm,
            runSpacing: BrandSizing.spaceSm,
            children: [
              OutlinedButton.icon(
                onPressed: () => _pick(_capture.takePhoto),
                icon: const Icon(Icons.photo_camera_rounded),
                label: Text(strings.takePhoto),
              ),
              OutlinedButton.icon(
                onPressed: () => _pick(_capture.choosePhoto),
                icon: const Icon(Icons.photo_library_rounded),
                label: Text(strings.choosePhoto),
              ),
            ],
          ),
          const SizedBox(height: BrandSizing.spaceLg),
          ElevatedButton(
            onPressed: () {
              final note = _note.text.trim();
              Navigator.of(context).pop(
                WorkSubmission(note: note.isEmpty ? null : note, photo: photo),
              );
            },
            child: Text(strings.taskCompleted),
          ),
        ],
      ),
    );
  }
}

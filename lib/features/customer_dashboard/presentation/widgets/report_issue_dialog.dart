import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/media_upload_helper.dart';
import '../../../../data/demo_mode_provider.dart';
import '../../../faults/domain/fault_event.dart';
import '../../../faults/presentation/fault_providers.dart';
import '../../../vehicles/domain/vehicle.dart';

Future<void> showReportIssueDialog(
  BuildContext context, {
  required Vehicle vehicle,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => ReportIssueDialog(vehicle: vehicle),
  );
}

class ReportIssueDialog extends ConsumerStatefulWidget {
  const ReportIssueDialog({required this.vehicle, super.key});

  final Vehicle vehicle;

  @override
  ConsumerState<ReportIssueDialog> createState() => _ReportIssueDialogState();
}

class _ReportIssueDialogState extends ConsumerState<ReportIssueDialog> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _dtcController = TextEditingController();
  final _mediaHelper = MediaUploadHelper();

  FaultSeverity _severity = FaultSeverity.warning;
  UploadedMediaResult? _uploadedMedia;
  bool _uploadingMedia = false;
  bool _submitting = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    _dtcController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUpload() async {
    final file = await _mediaHelper.pickIssuePhoto();
    if (file == null) return;

    setState(() => _uploadingMedia = true);
    try {
      final result = await _mediaHelper.uploadIssueMedia(
        file: file,
        orgId: widget.vehicle.orgId,
        vin: widget.vehicle.vin,
        isDemoMode: ref.read(demoModeProvider),
      );
      if (!mounted) return;
      setState(() => _uploadedMedia = result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Media upload failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _uploadingMedia = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final rawDtc = _dtcController.text.trim();
      final result = await ref.read(faultWorkflowServiceProvider).triggerFault(
            vehicle: widget.vehicle,
            dtcCode: rawDtc.isEmpty ? 'MANUAL' : rawDtc.toUpperCase(),
            severity: _severity,
            source: FaultSource.manual,
            customDescription: _descriptionController.text,
            mediaName: _uploadedMedia?.fileName,
            mediaUrl: _uploadedMedia?.downloadUrl,
            alwaysCreateTicket: true,
          );

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Issue submitted! Linked ticket ${result.ticket?.ticketId ?? ''} is now open with your dealer.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDemoMode = ref.watch(demoModeProvider);

    return AlertDialog(
      title: const Text('Report a Vehicle Issue'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${widget.vehicle.model} • VIN ${widget.vehicle.vin}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Describe the issue',
                    hintText: 'Unusual vibration, dashboard warning, brake noise...',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 8) {
                      return 'Please describe the issue (at least 8 characters)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _dtcController,
                  decoration: const InputDecoration(
                    labelText: 'Optional DTC Code (if shown)',
                    hintText: 'e.g., P0300, P0420',
                    prefixIcon: Icon(Icons.memory_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Severity',
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<FaultSeverity>(
                  segments: const [
                    ButtonSegment(
                      value: FaultSeverity.info,
                      label: Text('Info'),
                    ),
                    ButtonSegment(
                      value: FaultSeverity.warning,
                      label: Text('Warning'),
                    ),
                    ButtonSegment(
                      value: FaultSeverity.critical,
                      label: Text('Critical'),
                    ),
                  ],
                  selected: {_severity},
                  onSelectionChanged: (sel) =>
                      setState(() => _severity = sel.first),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.cloud_upload_outlined,
                            size: 18,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isDemoMode
                                  ? 'Attach Photo (Demo Storage helper)'
                                  : 'Attach Photo (Firebase Storage)',
                              style: textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_uploadedMedia != null)
                        Row(
                          children: [
                            const Icon(Icons.check_circle, size: 16),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${_uploadedMedia!.fileName} (${(_uploadedMedia!.sizeBytes / 1024).toStringAsFixed(1)} KB)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () =>
                                  setState(() => _uploadedMedia = null),
                              icon: const Icon(Icons.close, size: 16),
                            ),
                          ],
                        )
                      else
                        OutlinedButton.icon(
                          onPressed: _uploadingMedia ? null : _pickAndUpload,
                          icon: _uploadingMedia
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.add_photo_alternate_outlined),
                          label: Text(
                            _uploadingMedia
                                ? 'Uploading...'
                                : 'Choose Image File',
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: Text(_submitting ? 'Submitting...' : 'Submit Report'),
        ),
      ],
    );
  }
}

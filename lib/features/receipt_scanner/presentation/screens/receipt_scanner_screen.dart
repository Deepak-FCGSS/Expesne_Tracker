import 'package:expense/core/constants/app_routes.dart';
import 'package:expense/core/widgets/loading_overlay.dart';
import 'package:expense/features/receipt_scanner/presentation/bloc/receipt_scanner_bloc.dart';
import 'package:expense/features/receipt_scanner/presentation/bloc/receipt_scanner_event.dart';
import 'package:expense/features/receipt_scanner/presentation/bloc/receipt_scanner_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class ReceiptScannerScreen extends StatefulWidget {
  const ReceiptScannerScreen({super.key});

  @override
  State<ReceiptScannerScreen> createState() => _ReceiptScannerScreenState();
}

class _ReceiptScannerScreenState extends State<ReceiptScannerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showSourceSheet();
    });
  }

  void _showSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  'Choose Image Source',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _SourceTile(
                        icon: Icons.camera_alt_outlined,
                        label: 'Camera',
                        color: const Color(0xFF1565C0),
                        onTap: () {
                          Navigator.pop(sheetContext);
                          context
                              .read<ReceiptScannerBloc>()
                              .add(const PickImage(ImageSource.camera));
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SourceTile(
                        icon: Icons.photo_library_outlined,
                        label: 'Gallery',
                        color: const Color(0xFF42A5F5),
                        onTap: () {
                          Navigator.pop(sheetContext);
                          context
                              .read<ReceiptScannerBloc>()
                              .add(const PickImage(ImageSource.gallery));
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFailureOptions(BuildContext context, String message) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.error_outline,
                      color: Colors.red.shade400, size: 28),
                ),
                const SizedBox(height: 12),
                Text(
                  'Scan Failed',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          context
                              .read<ReceiptScannerBloc>()
                              .add(const ResetReceiptScanner());
                          _showSourceSheet();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          Navigator.of(context)
                              .pushReplacementNamed(AppRoutes.addExpense);
                        },
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Enter Manually'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReceiptScannerBloc, ReceiptScannerState>(
      listener: (context, state) {
        if (state is ReceiptSuccess) {
          Navigator.of(context).pushReplacementNamed(
            AppRoutes.receiptReview,
            arguments: state,
          );
        } else if (state is ReceiptFailure) {
          _showFailureOptions(context, state.message);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Scan Receipt')),
          body: Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1565C0).withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(28),
                        ),
                        child: const Icon(
                          Icons.document_scanner_outlined,
                          size: 52,
                          color: Color(0xFF1565C0),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Scan Your Receipt',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'AI will extract merchant, amount, date\nand category automatically',
                        style:
                            Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey.shade600,
                                  height: 1.5,
                                ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 36),
                      FilledButton.icon(
                        onPressed: state is ReceiptLoading
                            ? null
                            : _showSourceSheet,
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Choose Image'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(200, 48),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: state is ReceiptLoading
                            ? null
                            : () => Navigator.of(context)
                                .pushReplacementNamed(AppRoutes.addExpense),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Enter Manually Instead'),
                      ),
                    ],
                  ),
                ),
              ),
              if (state is ReceiptLoading)
                LoadingOverlay(message: state.message),
            ],
          ),
        );
      },
    );
  }
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

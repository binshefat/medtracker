import 'dart:io';
import 'package:flutter/material.dart';
import '../utils/theme.dart';

class FileViewerScreen extends StatelessWidget {
  final String filePath;
  final String title;

  const FileViewerScreen({super.key, required this.filePath, required this.title});

  bool get _isImage {
    final ext = filePath.toLowerCase();
    return ext.endsWith('.jpg') || ext.endsWith('.jpeg') || ext.endsWith('.png') || ext.endsWith('.webp');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(title, style: const TextStyle(color: kText, fontSize: 14)),
        iconTheme: const IconThemeData(color: kText),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Share feature coming soon')),
              );
            },
          ),
        ],
      ),
      body: _isImage ? _ImageViewer(filePath: filePath) : _PdfViewer(filePath: filePath),
    );
  }
}

// ── Image Viewer ─────────────────────────────────────────────────────────────

class _ImageViewer extends StatefulWidget {
  final String filePath;
  const _ImageViewer({required this.filePath});

  @override
  State<_ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<_ImageViewer> {
  final TransformationController _ctrl = TransformationController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final file = File(widget.filePath);
    if (!file.existsSync()) {
      return const Center(child: Text('File not found', style: TextStyle(color: kTextMuted)));
    }
    return InteractiveViewer(
      transformationController: _ctrl,
      minScale: 0.5,
      maxScale: 5.0,
      child: Center(
        child: Image.file(file, fit: BoxFit.contain),
      ),
    );
  }
}

// ── PDF Viewer ───────────────────────────────────────────────────────────────

class _PdfViewer extends StatelessWidget {
  final String filePath;
  const _PdfViewer({required this.filePath});

  @override
  Widget build(BuildContext context) {
    final file = File(filePath);
    if (!file.existsSync()) {
      return const Center(child: Text('File not found', style: TextStyle(color: kTextMuted)));
    }

    // For PDF, show open-with option since rendering needs a native viewer
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF2B1414),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.picture_as_pdf_outlined, color: kRed, size: 40),
            ),
            const SizedBox(height: 16),
            Text(
              filePath.split('/').last,
              style: const TextStyle(color: kText, fontSize: 14, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '${(file.lengthSync() / 1024).toStringAsFixed(1)} KB',
              style: const TextStyle(color: kTextMuted, fontSize: 12),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.open_in_new, size: 16),
                label: const Text('Open with PDF viewer'),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Use a file manager to open this PDF')),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Path: ${filePath}',
              style: const TextStyle(color: kTextMuted, fontSize: 10),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

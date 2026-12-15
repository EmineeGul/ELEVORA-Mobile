import 'package:flutter/material.dart';
import '../repositories/attachment_repository.dart';
import '../providers/attachment_provider.dart';

class FileImageView extends StatefulWidget {
  const FileImageView(this.repo, this.id, {super.key, this.full = false});
  final AttachmentRepository repo;
  final String id;
  final bool full;
  @override
  State<FileImageView> createState() => _FileImageViewState();
}

class _FileImageViewState extends State<FileImageView> {
  int page = 0;
  late Future<Preview> future = widget.repo.preview(widget.id, page);
  void load(int value) => setState(() {
    page = value;
    future = widget.repo.preview(widget.id, value);
  });
  @override
  Widget build(BuildContext context) => FutureBuilder<Preview>(
    future: future,
    builder: (context, s) {
      if (s.hasError) {
        return Center(
          child: TextButton(
            onPressed: () => load(page),
            child: const Text('Tekrar Dene'),
          ),
        );
      }
      if (s.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      final data = s.requireData;
      final image = Image.memory(
        data.bytes,
        fit: widget.full ? BoxFit.contain : BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
      if (!widget.full) return image;
      return Column(
        children: [
          Expanded(
            child: InteractiveViewer(
              key: ValueKey(page),
              maxScale: 6,
              child: image,
            ),
          ),
          if (data.pages > 1)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: page > 0 ? () => load(page - 1) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Text('${page + 1} / ${data.pages}'),
                IconButton(
                  onPressed: page + 1 < data.pages
                      ? () => load(page + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
        ],
      );
    },
  );
}

class AttachmentViewer extends StatefulWidget {
  const AttachmentViewer(
    this.repo,
    this.files,
    this.index,
    this.labels, {
    super.key,
  });
  final AttachmentRepository repo;
  final List<Fields> files;
  final int index;
  final Map<String, String> labels;
  @override
  State<AttachmentViewer> createState() => _AttachmentViewerState();
}

class _AttachmentViewerState extends State<AttachmentViewer> {
  late final controller = PageController(initialPage: widget.index);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Dosya önizlemesi')),
    body: SafeArea(
      child: PageView.builder(
        controller: controller,
        itemCount: widget.files.length,
        itemBuilder: (context, i) {
          final f = widget.files[i];
          return Column(
            children: [
              Expanded(child: FileImageView(widget.repo, f['id'], full: true)),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  "${widget.labels[f['category']] ?? f['name']} · ${dateOf(f)}\n${f['description'] ?? f['name']}",
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

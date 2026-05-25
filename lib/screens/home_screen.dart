import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import '../models/media_item.dart';
import '../services/vault_service.dart';
import 'media_viewer_screen.dart';
import 'browser_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  List<MediaItem> _items = [];
  bool _isLoading = true;
  final ImagePicker _picker = ImagePicker();
  late AnimationController _fabAnimationController;

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _loadItems();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadItems() async {
    setState(() => _isLoading = true);
    final items = await VaultService.loadItems();
    if (mounted) {
      setState(() {
        _items = items;
        _isLoading = false;
      });
    }
  }

  Future<void> _importImages() async {
    try {
      final List<XFile> files = await _picker.pickMultiImage(imageQuality: 100);
      if (files.isEmpty) return;
      _showProgress('Hiding ${files.length} photo(s)...');
      for (final file in files) {
        await VaultService.hideFile(file.path, MediaType.image);
      }
      if (mounted) Navigator.pop(context); // close progress dialog
      await _loadItems();
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        _showError('Failed to import images: $e');
      }
    }
  }

  Future<void> _importVideo() async {
    try {
      final XFile? file = await _picker.pickVideo(source: ImageSource.gallery);
      if (file == null) return;
      _showProgress('Hiding video...');
      await VaultService.hideFile(file.path, MediaType.video);
      if (mounted) Navigator.pop(context);
      await _loadItems();
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        _showError('Failed to import video: $e');
      }
    }
  }

  void _showProgress(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF1E1E2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: Color(0xFFCBA6F7)),
              const SizedBox(height: 20),
              Text(message, style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFF38BA8),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showImportOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
              ),
              const Text('Import to Vault', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _BottomSheetTile(
                icon: Icons.photo_library_rounded,
                color: const Color(0xFF89B4FA),
                label: 'Hide Photos',
                subtitle: 'Select multiple photos',
                onTap: () { Navigator.pop(context); _importImages(); },
              ),
              _BottomSheetTile(
                icon: Icons.video_library_rounded,
                color: const Color(0xFFA6E3A1),
                label: 'Hide Video',
                subtitle: 'Select a video',
                onTap: () { Navigator.pop(context); _importVideo(); },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF11111B),
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator(color: Color(0xFFCBA6F7))),
            )
          else if (_items.isEmpty)
            SliverFillRemaining(child: _buildEmptyState())
          else
            _buildGrid(),
        ],
      ),
      floatingActionButton: _buildFab(),
    );
  }

  SliverAppBar _buildAppBar() {
    final imageCount = _items.where((i) => i.type == MediaType.image).length;
    final videoCount = _items.where((i) => i.type == MediaType.video).length;

    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      backgroundColor: const Color(0xFF11111B),
      elevation: 0,
      // Collapsed title
      title: _items.isNotEmpty ? const Text('Media Vault', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)) : null,
      centerTitle: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.public_rounded, color: Colors.white70),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BrowserScreen()),
          ),
          tooltip: 'Private Browser',
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.fadeTitle],
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1E1E2E), Color(0xFF11111B)],
            ),
          ),
          child: Padding(
            // We use a larger top padding instead of SafeArea here because SliverAppBar 
            // already accounts for the status bar height.
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFCBA6F7), Color(0xFF89B4FA)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.lock_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Media Vault', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        Text('Your private collection', style: TextStyle(color: Colors.white54, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _StatChip(icon: Icons.photo_rounded, label: '$imageCount Photos', color: const Color(0xFF89B4FA)),
                    const SizedBox(width: 10),
                    _StatChip(icon: Icons.videocam_rounded, label: '$videoCount Videos', color: const Color(0xFFA6E3A1)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [const Color(0xFFCBA6F7).withValues(alpha: 0.15), Colors.transparent],
              ),
            ),
            child: const Icon(Icons.lock_open_rounded, size: 72, color: Color(0xFFCBA6F7)),
          ),
          const SizedBox(height: 20),
          const Text('Vault is Empty', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            'Tap the + button to hide\nyour photos and videos',
            style: TextStyle(color: Colors.white54, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return SliverPadding(
      padding: const EdgeInsets.all(12),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => _GridItem(
            item: _items[index],
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MediaViewerScreen(
                    item: _items[index],
                    onMediaChanged: _loadItems,
                  ),
                ),
              );
            },
          ),
          childCount: _items.length,
        ),
      ),
    );
  }

  Widget _buildFab() {
    return FloatingActionButton.extended(
      onPressed: _showImportOptions,
      backgroundColor: const Color(0xFFCBA6F7),
      foregroundColor: const Color(0xFF11111B),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Hide Files', style: TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Helper Widgets
// ─────────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _BottomSheetTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _BottomSheetTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      onTap: onTap,
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Grid Item with real thumbnail support
// ─────────────────────────────────────────────────────────────

class _GridItem extends StatelessWidget {
  final MediaItem item;
  final VoidCallback onTap;

  const _GridItem({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Hero(
        tag: item.id,
        child: Container(
          color: const Color(0xFF1E1E2E),
          child: Stack(
            fit: StackFit.expand,
            children: [
              item.type == MediaType.image
                  ? _ImageThumb(filePath: item.filePath)
                  : _VideoThumb(filePath: item.filePath),
              if (item.type == MediaType.video)
                Positioned(
                  bottom: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Image Thumbnail ───────────────────────────────────────────

class _ImageThumb extends StatelessWidget {
  final String filePath;
  const _ImageThumb({required this.filePath});

  @override
  Widget build(BuildContext context) {
    return Image.file(
      File(filePath),
      fit: BoxFit.cover,
      cacheWidth: 300, // limit decode size for performance
      errorBuilder: (_, __, ___) => const _ThumbError(),
    );
  }
}

// ─── Video Thumbnail ──────────────────────────────────────────

class _VideoThumb extends StatefulWidget {
  final String filePath;
  const _VideoThumb({required this.filePath});

  @override
  State<_VideoThumb> createState() => _VideoThumbState();
}

class _VideoThumbState extends State<_VideoThumb> {
  // Simple in-memory cache shared across all instances
  static final Map<String, String?> _cache = {};

  String? _thumbPath;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadThumb();
  }

  Future<void> _loadThumb() async {
    final key = widget.filePath;

    // Return cached result immediately
    if (_cache.containsKey(key)) {
      if (mounted) {
        setState(() {
          _thumbPath = _cache[key];
          _loading = false;
        });
      }
      return;
    }

    try {
      final path = await VideoThumbnail.thumbnailFile(
        video: widget.filePath,
        imageFormat: ImageFormat.JPEG,
        maxWidth: 300,
        quality: 70,
      );
      _cache[key] = path;
      if (mounted) {
        setState(() {
          _thumbPath = path;
          _loading = false;
        });
      }
    } catch (_) {
      _cache[key] = null;
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const ColoredBox(
        color: Color(0xFF181825),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFFA6E3A1),
            ),
          ),
        ),
      );
    }

    if (_thumbPath != null) {
      return Image.file(
        File(_thumbPath!),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const _ThumbError(),
      );
    }

    // Fallback when thumbnail generation failed
    return const ColoredBox(
      color: Color(0xFF181825),
      child: Center(
        child: Icon(Icons.videocam_rounded, color: Color(0xFFA6E3A1), size: 36),
      ),
    );
  }
}

// ─── Generic error placeholder ─────────────────────────────────

class _ThumbError extends StatelessWidget {
  const _ThumbError();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFF181825),
      child: Center(
        child: Icon(Icons.broken_image_rounded, color: Colors.white24, size: 32),
      ),
    );
  }
}

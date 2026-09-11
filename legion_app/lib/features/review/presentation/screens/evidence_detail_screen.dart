import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/review_data_model.dart';
import '../widgets/bounding_box_overlay.dart';

/// Full-screen evidence viewer with InteractiveViewer (pinch-to-zoom & pan)
/// and bounding box overlay rendering.
class EvidenceDetailScreen extends StatefulWidget {
  final String title;
  final String? imageUrl;
  final List<BoundingBox> boundingBoxes;
  final FindingItem? relatedFinding;

  const EvidenceDetailScreen({
    super.key,
    required this.title,
    this.imageUrl,
    this.boundingBoxes = const [],
    this.relatedFinding,
  });

  @override
  State<EvidenceDetailScreen> createState() => _EvidenceDetailScreenState();
}

class _EvidenceDetailScreenState extends State<EvidenceDetailScreen> {
  bool _showOverlays = true;
  final TransformationController _transformationController = TransformationController();
  double? _imageWidth;
  double? _imageHeight;

  @override
  void initState() {
    super.initState();
    _resolveImageDimensions();
  }

  void _resolveImageDimensions() {
    if (widget.imageUrl == null || widget.imageUrl!.isEmpty) return;
    try {
      final ImageStream stream =
          Image.network(widget.imageUrl!).image.resolve(const ImageConfiguration());
      stream.addListener(ImageStreamListener(
        (ImageInfo info, bool _) {
          if (mounted) {
            setState(() {
              _imageWidth = info.image.width.toDouble();
              _imageHeight = info.image.height.toDouble();
            });
          }
        },
        onError: (error, stackTrace) {},
      ));
    } catch (_) {}
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (widget.relatedFinding != null)
              Text(
                'AI Screening: ${widget.relatedFinding!.findingType}',
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(_showOverlays ? Icons.layers : Icons.layers_clear),
            tooltip: _showOverlays ? 'Hide Overlays' : 'Show Overlays',
            onPressed: () {
              setState(() {
                _showOverlays = !_showOverlays;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.restore),
            tooltip: 'Reset Zoom',
            onPressed: _resetZoom,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Zoomable & Pannable Image with Exact Bounding Box Alignment
          Center(
            child: InteractiveViewer(
              transformationController: _transformationController,
              minScale: 0.5,
              maxScale: 5.0,
              boundaryMargin: const EdgeInsets.all(40),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double width = _imageWidth ?? 600.0;
                  final double height = _imageHeight ?? 800.0;

                  return FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: width,
                      height: height,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Base Image
                          widget.imageUrl != null && widget.imageUrl!.isNotEmpty
                              ? Image.network(
                                  widget.imageUrl!,
                                  fit: BoxFit.fill,
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Container(
                                      color: Colors.grey[900],
                                      child: const Center(
                                        child: CircularProgressIndicator(color: Colors.white),
                                      ),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) {
                                    return _buildPlaceholderEvidence(width, height);
                                  },
                                )
                              : _buildPlaceholderEvidence(width, height),

                          // Bounding Box Overlay exactly registered to image dimensions
                          if (_showOverlays && widget.boundingBoxes.isNotEmpty)
                            CustomPaint(
                              size: Size(width, height),
                              painter: BoundingBoxPainter(
                                boxes: widget.boundingBoxes,
                                showLabels: true,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Bottom Legend & Details Sheet
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.85),
                border: const Border(
                  top: BorderSide(color: Colors.white24, width: 0.5),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Legend
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildLegendItem(
                          color: AppColors.detectedBoxBorder,
                          label: 'Detected Element',
                          isDashed: false,
                        ),
                        _buildLegendItem(
                          color: AppColors.expectedAreaBorder,
                          label: 'Expected Area (Missing)',
                          isDashed: true,
                        ),
                      ],
                    ),
                    if (widget.relatedFinding != null) ...[
                      const Divider(color: Colors.white24, height: 16),
                      Text(
                        'Potential violation: ${widget.relatedFinding!.description}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (widget.relatedFinding!.applicableRule != null)
                        Text(
                          widget.relatedFinding!.applicableRule!,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required String label,
    required bool isDashed,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 12,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            border: Border.all(
              color: color,
              width: 1.5,
              style: isDashed ? BorderStyle.solid : BorderStyle.solid,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildPlaceholderEvidence(double width, double height) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFF1E293B),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.document_scanner_outlined, size: 64, color: Colors.white38),
            const SizedBox(height: 12),
            Text(
              widget.title,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 4),
            const Text(
              'Evidence Image Placeholder',
              style: TextStyle(color: Colors.white38, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:indo_estate/app/theme/app_colors.dart';
import 'package:indo_estate/core/widgets/property_image.dart';

class PropertyGallery extends StatefulWidget {
  const PropertyGallery({
    super.key,
    required this.urls,
    this.height = 280,
    this.icon = Icons.home_work_rounded,
    this.overlay,
  });

  final List<String> urls;
  final double height;
  final IconData icon;

  final Widget? overlay;

  @override
  State<PropertyGallery> createState() => _PropertyGalleryState();
}

class _PropertyGalleryState extends State<PropertyGallery> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openViewer(List<String> urls, int start) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _FullScreenGallery(urls: urls, start: start),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.urls.where((u) => u.trim().isNotEmpty).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: Stack(fit: StackFit.expand, children: [
            if (urls.isEmpty)
              PropertyImage(icon: widget.icon)
            else
              PageView.builder(
                controller: _controller,
                itemCount: urls.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => _openViewer(urls, i),
                  child: PropertyImage(
                      source: urls[i], icon: widget.icon, fit: BoxFit.cover),
                ),
              ),
            if (widget.overlay != null) widget.overlay!,
            if (urls.length > 1)
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('${_page + 1} / ${urls.length}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ),
              ),
          ]),
        ),
        if (urls.length > 1)
          Container(
            height: 66,
            color: Colors.white,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: urls.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => _controller.animateToPage(i,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut),
                child: Container(
                  width: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          i == _page ? AppColors.royalBlue : AppColors.border,
                      width: i == _page ? 2.5 : 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: PropertyImage(
                      source: urls[i], icon: widget.icon, fit: BoxFit.cover),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FullScreenGallery extends StatefulWidget {
  const _FullScreenGallery({required this.urls, required this.start});

  final List<String> urls;
  final int start;

  @override
  State<_FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<_FullScreenGallery> {
  late final PageController _controller =
      PageController(initialPage: widget.start);
  late int _page = widget.start;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_page + 1} / ${widget.urls.length}'),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.urls.length,
        onPageChanged: (i) => setState(() => _page = i),
        itemBuilder: (_, i) => InteractiveViewer(
          minScale: 1,
          maxScale: 5,
          child: Center(
            child: PropertyImage(source: widget.urls[i], fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}

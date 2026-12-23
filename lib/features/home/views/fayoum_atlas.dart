part of 'directory_map.dart';

class FayoumAtlas extends StatefulWidget {
  const FayoumAtlas(
    this.points, {
    required this.onOpen,
    this.preview = false,
    this.overview = true,
    this.full = false,
    super.key,
  });
  final List<_Row> points;
  final ValueChanged<_Row> onOpen;
  final bool preview, overview, full;
  @override
  State<FayoumAtlas> createState() => _AtlasState();
}

class _AtlasState extends State<FayoumAtlas> {
  final controller = MapController();
  _Row? selected;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  CameraFit get framing => CameraFit.coordinates(
    coordinates: [
      if (widget.overview) ...[
        const LatLng(29.65, 30.02),
        const LatLng(28.94, 31.20),
      ],
      ...widget.points.map(_position),
    ],
    padding: EdgeInsets.fromLTRB(
      28,
      widget.preview ? 46 : 52,
      28,
      widget.preview ? 24 : 50,
    ),
    maxZoom: 14,
  );

  Future<void> expand() async {
    final row = await Navigator.of(context).push<_Row>(
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          backgroundColor: sea,
          body: SafeArea(
            child: RotatedBox(
              quarterTurns:
                  MediaQuery.orientationOf(ctx) == Orientation.portrait ? 1 : 0,
              child: FayoumAtlas(
                widget.points,
                overview: widget.overview,
                full: true,
                onOpen: (r) => Navigator.pop(ctx, r),
              ),
            ),
          ),
        ),
      ),
    );
    if (mounted && row != null) widget.onOpen(row);
  }

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final current = widget.points
        .where((r) => r['id'] == selected?['id'])
        .firstOrNull;
    Widget button(IconData icon, String label, VoidCallback action) => Material(
      color: Colors.white,
      elevation: 3,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: label,
        onPressed: action,
        color: sea,
        icon: Icon(icon),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.full ? 0 : 22),
      child: Stack(
        fit: StackFit.expand,
        children: [
          FlutterMap(
            key: ValueKey((
              widget.points.map((p) => p['id']).join(','),
              widget.overview,
            )),
            mapController: controller,
            options: MapOptions(
              initialCameraFit: framing,
              backgroundColor: const Color(0xfff6ecd5),
              interactionOptions: InteractionOptions(
                flags: widget.preview
                    ? InteractiveFlag.none
                    : InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onTap: (_, __) {
                if (widget.preview) {
                  expand();
                } else {
                  setState(() => selected = null);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.fayouma.fayouma',
              ),
              Builder(
                builder: (ctx) {
                  final camera = MapCamera.of(ctx);
                  final size = widget.preview
                      ? 36.0
                      : widget.full
                      ? 48.0
                      : 42.0;
                  final slots = <Offset>[];
                  final stems = <Polyline>[];
                  final pins = <Marker>[];
                  for (final row in widget.points) {
                    final origin = _position(row);
                    final anchor = camera.latLngToScreenOffset(origin);
                    var slot = anchor;
                    // Fan out neighbours while keeping a line to their true GPS position.
                    for (final delta in const [
                      Offset.zero,
                      Offset(-1, 0),
                      Offset(1, 0),
                      Offset(0, -1),
                      Offset(0, 1),
                      Offset(-1, -1),
                      Offset(1, -1),
                      Offset(-1, 1),
                      Offset(1, 1),
                    ]) {
                      final candidate = anchor + delta * (size + 3);
                      if (candidate.dx < size / 2 ||
                          candidate.dy < size / 2 ||
                          candidate.dx >
                              camera.nonRotatedSize.width - size / 2 ||
                          candidate.dy >
                              camera.nonRotatedSize.height - size / 2)
                        continue;
                      if (slots.every(
                        (s) => (candidate - s).distance >= size,
                      )) {
                        slot = candidate;
                        break;
                      }
                    }
                    slots.add(slot);
                    final point = camera.screenOffsetToLatLng(slot);
                    if (slot != anchor)
                      stems.add(
                        Polyline(
                          points: [origin, point],
                          color: sea,
                          strokeWidth: 2,
                        ),
                      );
                    pins.add(
                      Marker(
                        point: point,
                        width: size,
                        height: size,
                        child: GestureDetector(
                          onTap: () {
                            if (widget.preview) {
                              widget.onOpen(row);
                            } else {
                              setState(() => selected = row);
                            }
                          },
                          child: Tooltip(
                            message: row['name'],
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: current == row ? sea : Colors.white,
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black38,
                                    blurRadius: 7,
                                    offset: Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(3),
                                child: ListingPin(row, size: size - 6),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                  return Stack(
                    children: [
                      PolylineLayer(polylines: stems),
                      MarkerLayer(markers: pins),
                    ],
                  );
                },
              ),
            ],
          ),
          PositionedDirectional(
            start: 10,
            top: 10,
            child: button(
              widget.full ? Icons.close : Icons.open_in_full_rounded,
              widget.full
                  ? (ar ? 'إغلاق' : 'Close')
                  : (ar ? 'عرض أفقي' : 'Landscape'),
              widget.full ? () => Navigator.pop(context) : expand,
            ),
          ),
          if (widget.preview)
            PositionedDirectional(
              end: 12,
              top: 12,
              child: Material(
                color: sea,
                borderRadius: BorderRadius.circular(24),
                child: InkWell(
                  onTap: expand,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    child: Text(
                      ar ? 'اكتشف الفيوم' : 'Explore Fayoum',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (!widget.preview)
            PositionedDirectional(
              end: 10,
              top: 10,
              child: button(
                Icons.center_focus_strong,
                ar ? 'رجوع للخريطة' : 'Recenter',
                () {
                  controller.fitCamera(framing);
                  setState(() => selected = null);
                },
              ),
            ),
          Positioned(
            bottom: 0,
            left: 14,
            child: Material(
              color: Colors.white.withValues(alpha: .92),
              child: InkWell(
                onTap: () => launchUrl(
                  Uri.parse('https://www.openstreetmap.org/copyright'),
                ),
                child: const Text(
                  ' © OpenStreetMap contributors ',
                  style: TextStyle(color: sea, fontSize: 11),
                ),
              ),
            ),
          ),
          if (current != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 22,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Material(
                    color: Colors.white,
                    elevation: 6,
                    borderRadius: BorderRadius.circular(20),
                    child: ListTile(
                      leading: ListingPin(current, size: 46),
                      title: Text(
                        current['name'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        "${current['category']} · ${_score(current, ar)}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: sea,
                        size: 18,
                      ),
                      onTap: () => widget.onOpen(current),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

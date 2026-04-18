import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:http/http.dart' as http;

/// MJPEG Stream Viewer with proper frame handling
class MJPEGStreamViewer extends StatefulWidget {
  final String streamUrl;
  final Duration refreshInterval;

  const MJPEGStreamViewer({
    super.key,
    required this.streamUrl,
    this.refreshInterval = const Duration(milliseconds: 100),
  });

  @override
  State<MJPEGStreamViewer> createState() => _MJPEGStreamViewerState();
}

class _MJPEGStreamViewerState extends State<MJPEGStreamViewer> {
  Timer? _refreshTimer;
  Uint8List? _frameData;
  bool _isLoading = true;
  String? _errorMessage;
  String? _lastTriedUrl;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      // Web can render MJPEG directly via <img> better than manual http frame polling.
      _isLoading = false;
      return;
    }
    _startStreamFetch();
  }

  void _startStreamFetch() {
    // Fetch frames periodically
    _refreshTimer = Timer.periodic(widget.refreshInterval, (_) {
      if (mounted) {
        _fetchFrame();
      }
    });
    // Fetch first frame immediately
    _fetchFrame();
  }

  @override
  void didUpdateWidget(MJPEGStreamViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (kIsWeb) {
      return;
    }
    if (oldWidget.streamUrl != widget.streamUrl) {
      _refreshTimer?.cancel();
      setState(() {
        _frameData = null;
        _isLoading = true;
        _errorMessage = null;
      });
      _startStreamFetch();
    }
  }

  Future<void> _fetchFrame() async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final streamUri = Uri.parse(widget.streamUrl);
      final frameUri = streamUri.replace(
        path: '/frame',
        queryParameters: {'t': '$timestamp'},
      );
      _lastTriedUrl = frameUri.toString();

      final response = await http
          .get(
            frameUri,
            headers: {
              'Cache-Control': 'no-cache, no-store, must-revalidate',
              'Pragma': 'no-cache',
              'Expires': '0',
            },
          )
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () => throw Exception('Stream timeout'),
          );

      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _frameData = response.bodyBytes;
            _isLoading = false;
            _errorMessage = null;
          });
        }
      } else {
        throw Exception('Failed to fetch frame: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              '${e.toString().split('\n').first}\nURL: ${_lastTriedUrl ?? widget.streamUrl}';
        });
      }
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Image.network(
        widget.streamUrl,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.videocam_off, color: Colors.red, size: 48),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Camera stream failed\nURL: ${widget.streamUrl}',
                    style: TextStyle(color: Colors.red[300], fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2DD4BF)),
            ),
            const SizedBox(height: 12),
            Text(
              'Loading Stream...',
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.videocam_off, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Camera Connection Failed\n$_errorMessage',
                style: TextStyle(color: Colors.red[300], fontSize: 13),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    if (_frameData == null) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Text(
            'No Frame Available',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return Image.memory(_frameData!, fit: BoxFit.cover, gaplessPlayback: true);
  }
}

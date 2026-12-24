import 'package:flutter/material.dart';

class BouncingBallRefreshIndicator extends StatefulWidget {
  final double progress;
  final bool isRefreshing;

  const BouncingBallRefreshIndicator({
    super.key,
    required this.progress,
    required this.isRefreshing,
  });

  @override
  State<BouncingBallRefreshIndicator> createState() =>
      _BouncingBallRefreshIndicatorState();
}

class _BouncingBallRefreshIndicatorState
    extends State<BouncingBallRefreshIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _innerBallController;
  late Animation<double> _innerBallAnimation;

  @override
  void initState() {
    super.initState();

    _innerBallController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 300,
      ), // Faster bounce for inner ball
    );

    _innerBallAnimation = Tween<double>(begin: -10.0, end: 10.0).animate(
      CurvedAnimation(parent: _innerBallController, curve: Curves.easeInOut),
    );
    _innerBallController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _innerBallController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: 0.0,
        end: widget.isRefreshing ? 1.0 : widget.progress,
      ),
      duration: const Duration(milliseconds: 600), // Outer ball smoother bounce
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        final outerBounceOffset = -value * 35; // Outer ball moves up smoothly

        return Transform.translate(
          offset: Offset(0, outerBounceOffset),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer Ball
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
              // Inner Ball with continuous bouncing
              AnimatedBuilder(
                animation: _innerBallAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(
                      0,
                      _innerBallAnimation.value,
                    ), // Inner ball bounces vertically
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class BouncingRefreshWrapper extends StatefulWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  final double triggerDistance;

  const BouncingRefreshWrapper({
    super.key,
    required this.onRefresh,
    required this.child,
    this.triggerDistance = 80.0,
  });

  @override
  State<BouncingRefreshWrapper> createState() => _BouncingRefreshWrapperState();
}

class _BouncingRefreshWrapperState extends State<BouncingRefreshWrapper> {
  double _progress = 0;
  bool _isRefreshing = false;

  bool _onScrollNotification(ScrollNotification n) {
    if (_isRefreshing) return false;

    if (n is OverscrollNotification && n.overscroll < 0) {
      final delta = -n.overscroll / widget.triggerDistance;
      setState(() {
        _progress = (_progress + delta).clamp(0.0, 1.0);
      });
    } else if (n is ScrollUpdateNotification) {
      if (n.metrics.pixels > 0 && _progress > 0) {
        setState(() => _progress = 0);
      }
    } else if (n is ScrollEndNotification) {
      if (_progress >= 1.0) {
        _triggerRefresh();
      } else if (_progress > 0) {
        setState(() => _progress = 0);
      }
    }
    return false;
  }

  Future<void> _triggerRefresh() async {
    setState(() => _isRefreshing = true);
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
          _progress = 0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScrollNotification,
          child: widget.child,
        ),
        if (_isRefreshing || _progress > 0)
          Positioned(
            top: 16,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Center(
                child: BouncingBallRefreshIndicator(
                  progress: _progress,
                  isRefreshing: _isRefreshing,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
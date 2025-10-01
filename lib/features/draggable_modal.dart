import 'package:flutter/material.dart';

class DraggableModal extends StatefulWidget {
  final Widget child;

  const DraggableModal({super.key, required this.child});

  @override
  State<DraggableModal> createState() => _DraggableModalState();
}

class _DraggableModalState extends State<DraggableModal> {
  ModalState _currentState = ModalState.half;
  double _currentHeight = 0;
  bool _isDragging = false;
  final _collapsedHeight = 100.0;
  final _halfHeightFactor = 0.5;
  final _fullHeightFactor = 1;
  late double _screenHeight;
  late double _maxHeight;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _screenHeight = MediaQuery.of(context).size.height;
    _maxHeight = (_screenHeight * _fullHeightFactor) - kToolbarHeight;
    _updateHeight();
  }

  void _updateHeight() {
    switch (_currentState) {
      case ModalState.collapsed:
        _currentHeight = _collapsedHeight;
        break;
      case ModalState.half:
        _currentHeight = _screenHeight * _halfHeightFactor;
        break;
      case ModalState.full:
        _currentHeight = _maxHeight;
        break;
    }
  }

  void _animateToState(ModalState newState) {
    _currentState = newState;
    _updateHeight();
    _isDragging = false;
    setState(() {});
  }

  void _handleDragStart(DragStartDetails details) {
    _isDragging = true;
    setState(() {});
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final newHeight = _currentHeight - details.primaryDelta!;
    if (newHeight >= _collapsedHeight && newHeight <= _maxHeight) {
      _currentHeight = newHeight;
      setState(() {});
    }
  }

  void _handleDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity > 500) {
      if (_currentState == ModalState.collapsed) {
        Navigator.pop(context);
      } else if (_currentState == ModalState.full) {
        _animateToState(ModalState.half);
      } else if (_currentState == ModalState.half) {
        _animateToState(ModalState.collapsed);
      }
    } else if (velocity < -500) {
      if (_currentState == ModalState.collapsed) {
        _animateToState(ModalState.half);
      } else if (_currentState == ModalState.half) {
        _animateToState(ModalState.full);
      }
    } else {
      final collapsedDist = (_currentHeight - _collapsedHeight).abs();
      final halfDist = (_currentHeight - _screenHeight * _halfHeightFactor)
          .abs();
      final fullDist = (_currentHeight - _maxHeight).abs();

      final minDist = [
        collapsedDist,
        halfDist,
        fullDist,
      ].reduce((a, b) => a < b ? a : b);

      if (minDist == collapsedDist) {
        _animateToState(ModalState.collapsed);
      } else if (minDist == halfDist) {
        _animateToState(ModalState.half);
      } else {
        _animateToState(ModalState.full);
      }
    }
  }

  void _handleClose() {
    _currentState == ModalState.collapsed
        ? Navigator.pop(context)
        : _animateToState(ModalState.collapsed);
  }

  @override
  Widget build(BuildContext context) {
    if (_currentHeight == 0) _updateHeight();

    return Stack(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(color: Colors.black.withValues(alpha: 0.4)),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AnimatedContainer(
            duration: _isDragging
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            height: _currentHeight,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Column(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragStart: _handleDragStart,
                  onVerticalDragUpdate: _handleDragUpdate,
                  onVerticalDragEnd: _handleDragEnd,
                  child: Container(
                    height: 55,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: _handleClose,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _currentState == ModalState.collapsed
                                      ? Icons.close
                                      : Icons.keyboard_arrow_down,
                                  size: 20,
                                  color: Colors.grey[700],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _currentState == ModalState.collapsed
                                    ? 'Закрити'
                                    : 'Згорнути',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 60,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        SizedBox(width: 110),
                      ],
                    ),
                  ),
                ),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

enum ModalState { collapsed, half, full }

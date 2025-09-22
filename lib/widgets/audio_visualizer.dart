import 'package:flutter/material.dart';

/// Визуализатор аудио активности
class AudioVisualizer extends StatefulWidget {
  final bool isReceiving; // Флаг активности приема
  final double amplitude; // Амплитуда звука (0.0 - 1.0)
  final int barCount; // Количество столбцов в визуализаторе

  const AudioVisualizer({
    super.key,
    this.isReceiving = false,
    this.amplitude = 0.0,
    this.barCount = 20,
  });

  @override
  State<AudioVisualizer> createState() => _AudioVisualizerState();
}

class _AudioVisualizerState extends State<AudioVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void didUpdateWidget(covariant AudioVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Запускаем анимацию при изменении состояния приема
    if (widget.isReceiving != oldWidget.isReceiving) {
      if (widget.isReceiving) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(widget.barCount, (index) {
          return _AudioBar(
            animation: _animation,
            isReceiving: widget.isReceiving,
            amplitude: widget.amplitude,
            index: index,
            totalBars: widget.barCount,
          );
        }),
      ),
    );
  }
}

class _AudioBar extends StatelessWidget {
  final Animation<double> animation;
  final bool isReceiving;
  final double amplitude;
  final int index;
  final int totalBars;

  const _AudioBar({
    required this.animation,
    required this.isReceiving,
    required this.amplitude,
    required this.index,
    required this.totalBars,
  });

  @override
  Widget build(BuildContext context) {
    // Вычисляем высоту столбца на основе амплитуды и позиции
    final positionFactor = (index - totalBars ~/ 2).abs() / (totalBars ~/ 2);
    final positionInfluence = 1.0 - positionFactor;
    
    // Комбинируем амплитуду и позиционное влияние
    final combinedAmplitude = amplitude * positionInfluence;
    
    // Вычисляем целевую высоту столбца
    final targetHeight = isReceiving 
        ? 20.0 + (combinedAmplitude * 60.0) 
        : 20.0;
    
    // Применяем анимацию
    final animatedHeight = Tween<double>(
      begin: 20.0,
      end: targetHeight,
    ).animate(animation).value;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      margin: const EdgeInsets.symmetric(horizontal: 2),
      width: 8,
      height: animatedHeight,
      decoration: BoxDecoration(
        color: isReceiving 
            ? Colors.blue.withValues(alpha: 0.7 + combinedAmplitude * 0.3)
            : Colors.grey.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
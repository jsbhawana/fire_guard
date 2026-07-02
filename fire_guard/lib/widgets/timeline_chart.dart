import 'package:flutter/material.dart';

class TimelineChart extends StatelessWidget {
  final List<double> data;
  final double warnThreshold;
  final double alarmThreshold;

  const TimelineChart({
    super.key,
    required this.data,
    required this.warnThreshold,
    required this.alarmThreshold,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      height: 160,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF11161D) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF2D323E) : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Timeline Tracker',
            style: TextStyle(
              color: isDark ? Colors.white.withOpacity(0.4) : Colors.black.withOpacity(0.4),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: CustomPaint(
              painter: _ChartPainter(
                data: data,
                warnThreshold: warnThreshold,
                alarmThreshold: alarmThreshold,
                isDark: isDark,
              ),
              child: Container(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<double> data;
  final double warnThreshold;
  final double alarmThreshold;
  final bool isDark;

  _ChartPainter({
    required this.data,
    required this.warnThreshold,
    required this.alarmThreshold,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final double width = size.width;
    final double height = size.height;

    // Find min and max for scaling
    double minVal = 15.0; // Baseline temp
    double maxVal = 80.0; // High fire temp

    for (var val in data) {
      if (val < minVal) minVal = val;
      if (val > maxVal) maxVal = val;
    }
    
    // Add some padding to max and min
    maxVal = maxVal + 5.0;
    minVal = (minVal - 5.0).clamp(0.0, minVal);

    double valueRange = maxVal - minVal;
    if (valueRange == 0) valueRange = 1.0;

    // Helper to map a sensor value to Y coordinate
    double getY(double val) {
      final ratio = (val - minVal) / valueRange;
      return height - (ratio * height);
    }

    // Helper to map data index to X coordinate
    double getX(int index) {
      if (data.length <= 1) return 0;
      return (index / (data.length - 1)) * width;
    }

    // 1. Draw Threshold Dotted Lines
    final Paint dottedPaint = Paint()
      ..color = isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.08)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    void drawDashedLine(double yVal) {
      double y = getY(yVal);
      if (y >= 0 && y <= height) {
        double dx = 0;
        const dashWidth = 5.0;
        const dashSpace = 3.0;
        while (dx < width) {
          canvas.drawLine(Offset(dx, y), Offset(dx + dashWidth, y), dottedPaint);
          dx += dashWidth + dashSpace;
        }
      }
    }

    // Draw warn and alarm thresholds
    drawDashedLine(warnThreshold);
    drawDashedLine(alarmThreshold);

    // 2. Build the line path
    final Path linePath = Path();
    linePath.moveTo(getX(0), getY(data[0]));
    
    for (int i = 1; i < data.length; i++) {
      linePath.lineTo(getX(i), getY(data[i]));
    }

    // 3. Draw the gradient fill under the path
    final Path fillPath = Path.from(linePath);
    fillPath.lineTo(getX(data.length - 1), height);
    fillPath.lineTo(getX(0), height);
    fillPath.close();

    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFEF5350).withOpacity(0.24), // Transparent Red
          const Color(0xFFEF5350).withOpacity(0.00),
        ],
      ).createShader(Rect.fromLTRB(0, 0, width, height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // 4. Draw the red line on top
    final Paint linePaint = Paint()
      ..color = const Color(0xFFFF7E29) // Theme primary orange color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    // 5. Draw glowing endpoints on current reading
    final lastIndex = data.length - 1;
    final Offset currentReadingPoint = Offset(getX(lastIndex), getY(data[lastIndex]));
    
    final Paint glowPaint = Paint()
      ..color = const Color(0xFFFF7E29).withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    final Paint corePaint = Paint()
      ..color = const Color(0xFFFF7E29)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(currentReadingPoint, 7, glowPaint);
    canvas.drawCircle(currentReadingPoint, 3.5, corePaint);
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) {
    return oldDelegate.data != data || 
           oldDelegate.warnThreshold != warnThreshold || 
           oldDelegate.alarmThreshold != alarmThreshold ||
           oldDelegate.isDark != isDark;
  }
}

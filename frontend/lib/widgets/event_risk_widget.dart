import 'package:flutter/material.dart';
import '../services/ml_service.dart';

/// Widget to display ML-based event risk assessment
/// Shows risk score, safety level, and recommendation
class EventRiskWidget extends StatefulWidget {
  final double temperature;
  final double humidity;
  final double windSpeed;
  final bool compact;

  const EventRiskWidget({
    super.key,
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    this.compact = false,
  });

  @override
  State<EventRiskWidget> createState() => _EventRiskWidgetState();
}

class _EventRiskWidgetState extends State<EventRiskWidget> {
  final MLService _mlService = MLService();
  bool _isLoading = true;
  double? _riskScore;
  String? _safetyLevel;
  String _recommendation = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRiskScore();
  }

  Future<void> _loadRiskScore() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await _mlService.getEventRiskScore(
        temperature: widget.temperature,
        humidity: widget.humidity,
        windSpeed: widget.windSpeed,
      );

      if (mounted) {
        setState(() {
          _riskScore = result['risk_score'];
          _safetyLevel = result['safety_level'];
          
          // Get detailed info
          final safetyInfo = _mlService.getSafetyInfo(_riskScore!);
          _recommendation = safetyInfo['description'];
          
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Color _getSafetyColor() {
    if (_safetyLevel == null) return Colors.grey;
    
    switch (_safetyLevel!.toLowerCase()) {
      case 'safe':
        return Colors.green;
      case 'caution':
        return Colors.orange;
      case 'unsafe':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getSafetyIcon() {
    if (_safetyLevel == null) return Icons.help_outline;
    
    switch (_safetyLevel!.toLowerCase()) {
      case 'safe':
        return Icons.check_circle;
      case 'caution':
        return Icons.warning;
      case 'unsafe':
        return Icons.dangerous;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return widget.compact
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            );
    }

    if (_error != null) {
      return widget.compact
          ? Icon(Icons.error_outline, color: Colors.grey, size: 20)
          : Card(
              color: Colors.grey.shade100,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.grey),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Risk data unavailable',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
    }

    if (widget.compact) {
      return _buildCompactWidget();
    } else {
      return _buildFullWidget();
    }
  }

  Widget _buildCompactWidget() {
    return Tooltip(
      message: '${_safetyLevel?.toUpperCase()}: $_recommendation',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _getSafetyColor().withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _getSafetyColor(),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getSafetyIcon(),
              size: 14,
              color: _getSafetyColor(),
            ),
            const SizedBox(width: 4),
            Text(
              _safetyLevel?.toUpperCase() ?? 'N/A',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: _getSafetyColor(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFullWidget() {
    final color = _getSafetyColor();
    
    return Card(
      elevation: 2,
      color: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getSafetyIcon(),
                  size: 32,
                  color: color,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Risk Assessment',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        _safetyLevel?.toUpperCase() ?? 'N/A',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${(_riskScore! * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _recommendation,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildWeatherDetails(),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherDetails() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildWeatherItem(
          Icons.thermostat,
          '${widget.temperature.toStringAsFixed(1)}°C',
          'Temperature',
        ),
        _buildWeatherItem(
          Icons.water_drop,
          '${widget.humidity.toStringAsFixed(0)}%',
          'Humidity',
        ),
        _buildWeatherItem(
          Icons.air,
          '${widget.windSpeed.toStringAsFixed(1)} km/h',
          'Wind',
        ),
      ],
    );
  }

  Widget _buildWeatherItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}


/// Simple risk indicator badge for inline display
class RiskBadge extends StatelessWidget {
  final String safetyLevel;
  final double riskScore;

  const RiskBadge({
    super.key,
    required this.safetyLevel,
    required this.riskScore,
  });

  Color _getColor() {
    switch (safetyLevel.toLowerCase()) {
      case 'safe':
        return Colors.green;
      case 'caution':
        return Colors.orange;
      case 'unsafe':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getColor(),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '${safetyLevel.toUpperCase()} (${(riskScore * 100).toStringAsFixed(0)}%)',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

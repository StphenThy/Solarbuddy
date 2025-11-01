import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MonitorScreen extends StatefulWidget {
  final String mode;

  const MonitorScreen({Key? key, required this.mode}) : super(key: key);

  @override
  _MonitorScreenState createState() => _MonitorScreenState();
}

class _MonitorScreenState extends State<MonitorScreen> with SingleTickerProviderStateMixin {
  late Map<String, dynamic> _data;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _data = _getMonitoringData();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _getMonitoringData() {
    switch (widget.mode) {
      case 'energy':
        return {
          'title': 'Energy Generated',
          'icon': Icons.flash_on_rounded,
          'value': '3.2',
          'unit': 'kWh',
          'subtitle': ' 10 hours of TV usage',
          'gradient': [Color(0xFF10B981), Color(0xFF059669)],
          'details': [
            {'label': 'Today', 'value': '3.2 kWh', 'trend': '+14%', 'isPositive': true},
            {'label': 'Yesterday', 'value': '2.8 kWh', 'trend': '', 'isPositive': null},
            {'label': 'This Week', 'value': '22.4 kWh', 'trend': '+8%', 'isPositive': true},
            {'label': 'This Month', 'value': '96.0 kWh', 'trend': '+12%', 'isPositive': true},
            {'label': 'Peak Hour Output', 'value': '1.4 kW', 'trend': '', 'isPositive': null},
            {'label': 'Avg Daily Output', 'value': '3.8 kWh', 'trend': '-5%', 'isPositive': false},
          ],
        };
      case 'live':
        return {
          'title': 'Live Solar Output',
          'icon': Icons.bolt_rounded,
          'value': '1.8',
          'unit': 'kW',
          'subtitle': 'Producing Strongly',
          'gradient': [Color(0xFFF59E0B), Color(0xFFD97706)],
          'details': [
            {'label': 'Capacity', 'value': '5.0 kW', 'trend': '', 'isPositive': null},
            {'label': 'Today Energy', 'value': '3.2 kWh', 'trend': '', 'isPositive': null},
            {'label': 'Efficiency', 'value': '72%', 'trend': '', 'isPositive': null},
            {'label': 'Panel Temp', 'value': '35C', 'trend': '', 'isPositive': null},
            {'label': 'UV Index', 'value': '8', 'trend': '', 'isPositive': null},
          ],
        };
      case 'money':
        return {
          'title': 'Money Saved',
          'icon': Icons.attach_money_rounded,
          'value': '45',
          'unit': '.00',
          'subtitle': 'Today Savings',
          'gradient': [Color(0xFF3B82F6), Color(0xFF2563EB)],
          'details': [
            {'label': 'Today', 'value': '45.00', 'trend': '+6%', 'isPositive': true},
            {'label': 'Yesterday', 'value': '42.50', 'trend': '', 'isPositive': null},
            {'label': 'This Week', 'value': '315.00', 'trend': '+10%', 'isPositive': true},
            {'label': 'This Month', 'value': '1,350.00', 'trend': '+15%', 'isPositive': true},
            {'label': 'Rate', 'value': '14.00/kWh', 'trend': '', 'isPositive': null},
            {'label': 'Est. Monthly', 'value': '4,200.00', 'trend': '', 'isPositive': null},
          ],
        };
      case 'co2':
        return {
          'title': 'CO Reduced',
          'icon': Icons.eco_rounded,
          'value': '1.2',
          'unit': 'kg',
          'subtitle': 'Greener Impact',
          'gradient': [Color(0xFF10B981), Color(0xFF059669)],
          'details': [
            {'label': 'Today', 'value': '1.2 kg', 'trend': '+20%', 'isPositive': true},
            {'label': 'Yesterday', 'value': '1.0 kg', 'trend': '', 'isPositive': null},
            {'label': 'This Week', 'value': '8.4 kg', 'trend': '+18%', 'isPositive': true},
            {'label': 'This Month', 'value': '36.0 kg', 'trend': '+22%', 'isPositive': true},
            {'label': 'Trees', 'value': '12 trees', 'trend': '', 'isPositive': null},
            {'label': 'Car Miles', 'value': '3.2 miles', 'trend': '+0.5 mi', 'isPositive': true},
          ],
        };
      default:
        return {
          'title': 'Live Solar Output',
          'icon': Icons.bolt_rounded,
          'value': '1.8',
          'unit': 'kW',
          'subtitle': 'Producing Strongly',
          'gradient': [Color(0xFFF59E0B), Color(0xFFD97706)],
          'details': [
            {'label': 'Capacity', 'value': '5.0 kW', 'trend': '', 'isPositive': null},
            {'label': 'Today Energy', 'value': '3.2 kWh', 'trend': '', 'isPositive': null},
            {'label': 'Efficiency', 'value': '72%', 'trend': '', 'isPositive': null},
            {'label': 'Panel Temp', 'value': '35C', 'trend': '', 'isPositive': null},
            {'label': 'UV Index', 'value': '8', 'trend': '', 'isPositive': null},
          ],
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    final gradient = _data['gradient'] as List<Color>;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios_new, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          _data['title'],
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 24),
                  padding: EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.4),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          _data['icon'],
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _data['value'],
                            style: TextStyle(
                              fontSize: 64,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1,
                            ),
                          ),
                          SizedBox(width: 8),
                          Padding(
                            padding: EdgeInsets.only(top: 12),
                            child: Text(
                              _data['unit'],
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _data['subtitle'],
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.95),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 32),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'DETAILED STATS',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600],
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _data['details'].length,
                            itemBuilder: (context, index) {
                              return _buildDetailCard(_data['details'][index], gradient);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailCard(Map<String, dynamic> detail, List<Color> gradient) {
    final hasNote = detail['trend'] != null && detail['trend'].toString().isNotEmpty;
    final isPositive = detail['isPositive'] as bool?;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradient,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getDetailIcon(detail['label']),
              size: 20,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail['label'],
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  detail['value'],
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[900],
                  ),
                ),
              ],
            ),
          ),
          if (hasNote)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isPositive == true
                    ? Color(0xFF10B981).withOpacity(0.1)
                    : isPositive == false
                        ? Color(0xFFEF4444).withOpacity(0.1)
                        : Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isPositive != null)
                    Icon(
                      isPositive ? Icons.trending_up : Icons.trending_down,
                      size: 16,
                      color: isPositive ? Color(0xFF10B981) : Color(0xFFEF4444),
                    ),
                  if (isPositive != null) SizedBox(width: 4),
                  Text(
                    detail['trend'],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isPositive == true
                          ? Color(0xFF10B981)
                          : isPositive == false
                              ? Color(0xFFEF4444)
                              : Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  IconData _getDetailIcon(String label) {
    if (label.contains('Today') || label.contains('Yesterday')) {
      return Icons.calendar_today;
    } else if (label.contains('Week')) {
      return Icons.view_week;
    } else if (label.contains('Month')) {
      return Icons.calendar_month;
    } else if (label.contains('Peak') || label.contains('Capacity')) {
      return Icons.speed;
    } else if (label.contains('Efficiency')) {
      return Icons.insights;
    } else if (label.contains('Temp')) {
      return Icons.thermostat;
    } else if (label.contains('UV')) {
      return Icons.wb_sunny;
    } else if (label.contains('Energy')) {
      return Icons.bolt;
    } else if (label.contains('Rate')) {
      return Icons.payments;
    } else if (label.contains('Savings') || label.contains('Monthly')) {
      return Icons.savings;
    } else if (label.contains('Trees')) {
      return Icons.park;
    } else if (label.contains('Miles') || label.contains('Car')) {
      return Icons.directions_car;
    } else if (label.contains('Avg')) {
      return Icons.show_chart;
    }
    return Icons.info_outline;
  }
}

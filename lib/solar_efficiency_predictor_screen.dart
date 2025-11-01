import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'config/supabase_config.dart';

// ⚡ SOLAR ENERGY DURATION CALCULATOR
class SolarEfficiencyPredictorScreen extends StatefulWidget {
  const SolarEfficiencyPredictorScreen({Key? key}) : super(key: key);

  @override
  _SolarEfficiencyPredictorScreenState createState() => _SolarEfficiencyPredictorScreenState();
}

class _SolarEfficiencyPredictorScreenState extends State<SolarEfficiencyPredictorScreen> with TickerProviderStateMixin {
  double _collectedEnergy = 5.0; // kWh collected from solar panels
  bool _isLoading = true;
  
  // Default appliances (cannot be removed, only toggled)
  final Set<String> _defaultAppliances = {
    'Air Conditioner',
    'Refrigerator',
    'Washing Machine',
    'TV',
    'Electric Heater',
    'Dishwasher',
    'Water Heater',
    'Microwave',
    'Dryer',
  };
  
  // Appliance power consumption (watts)
  Map<String, bool> _selectedAppliances = {
    'Air Conditioner': false,
    'Refrigerator': false,
    'Washing Machine': false,
    'TV': false,
    'Electric Heater': false,
    'Dishwasher': false,
    'Water Heater': false,
    'Microwave': false,
    'Dryer': false,
  };

  Map<String, double> _appliancePower = {
    'Air Conditioner': 1500, // watts
    'Refrigerator': 150,
    'Washing Machine': 500,
    'TV': 100,
    'Electric Heater': 2000,
    'Dishwasher': 1800,
    'Water Heater': 3000,
    'Microwave': 1000,
    'Dryer': 3000,
  };

  Map<String, IconData> _applianceIcons = {
    'Air Conditioner': Icons.ac_unit,
    'Refrigerator': Icons.kitchen,
    'Washing Machine': Icons.local_laundry_service,
    'TV': Icons.tv,
    'Electric Heater': Icons.whatshot,
    'Dishwasher': Icons.countertops,
    'Water Heater': Icons.water_drop,
    'Microwave': Icons.microwave,
    'Dryer': Icons.dry_cleaning,
  };

  Map<String, Color> _applianceColors = {
    'Air Conditioner': Color(0xFF00CED1),
    'Refrigerator': Color(0xFF87CEEB),
    'Washing Machine': Color(0xFFFF1493),
    'TV': Color(0xFF9370DB),
    'Electric Heater': Color(0xFFFF6347),
    'Dishwasher': Color(0xFFBA55D3),
    'Water Heater': Color(0xFFFFD700),
    'Microwave': Color(0xFF00FA9A),
    'Dryer': Color(0xFFFFA500),
  };

  // Common appliance types with default wattages
  final Map<String, double> _commonApplianceWatts = {
    'Water Heater': 3000,
    'Dryer': 3000,
    'Electric Heater': 2000,
    'Dishwasher': 1800,
    'Air Conditioner': 1500,
    'Microwave': 1000,
    'Washing Machine': 500,
    'Iron': 1200,
    'Hair Dryer': 1500,
    'Vacuum Cleaner': 1000,
    'Coffee Maker': 800,
    'Toaster': 1000,
    'Electric Kettle': 1500,
    'Rice Cooker': 700,
    'Blender': 400,
    'TV': 100,
    'Computer': 200,
    'Laptop': 60,
    'LED Lights': 10,
    'Refrigerator': 150,
    'Fan': 75,
    'Printer': 50,
    'Other': 100,
  };
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _colorAnimationController;
  late Animation<Color?> _colorAnimation;
  Color _previousColor = Color(0xFF4A90E2);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    
    _colorAnimationController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    
    _colorAnimation = ColorTween(
      begin: _previousColor,
      end: _durationColor,
    ).animate(CurvedAnimation(
      parent: _colorAnimationController,
      curve: Curves.easeInOut,
    ));
    
    _animationController.forward();
    _loadCustomAppliances();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _colorAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadCustomAppliances() async {
    if (!SupabaseConfig.isLoggedIn) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;
      if (userId == null) {
        setState(() => _isLoading = false);
        return;
      }

      final response = await SupabaseConfig.client
          .from('custom_appliances')
          .select()
          .eq('user_id', userId);

      if (response != null && response is List) {
        setState(() {
          for (var appliance in response) {
            String name = appliance['appliance_name'];
            double watts = (appliance['power_watts'] as num).toDouble();
            String type = appliance['appliance_type'] ?? 'Other';
            
            _selectedAppliances[name] = false;
            _appliancePower[name] = watts;
            
            // Assign icon and color based on type
            if (_applianceIcons.containsKey(type)) {
              _applianceIcons[name] = _applianceIcons[type]!;
            } else {
              _applianceIcons[name] = Icons.power;
            }
            
            if (_applianceColors.containsKey(type)) {
              _applianceColors[name] = _applianceColors[type]!;
            } else {
              _applianceColors[name] = Color(0xFF4A90E2);
            }
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading custom appliances: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveApplianceToDatabase(String name, String type, double watts) async {
    if (!SupabaseConfig.isLoggedIn) return;

    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;
      if (userId == null) return;

      await SupabaseConfig.client.from('custom_appliances').insert({
        'user_id': userId,
        'appliance_name': name,
        'appliance_type': type,
        'power_watts': watts,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error saving appliance: $e');
    }
  }

  Future<void> _deleteApplianceFromDatabase(String name) async {
    if (!SupabaseConfig.isLoggedIn) return;

    try {
      final userId = SupabaseConfig.client.auth.currentUser?.id;
      if (userId == null) return;

      await SupabaseConfig.client
          .from('custom_appliances')
          .delete()
          .eq('user_id', userId)
          .eq('appliance_name', name);
    } catch (e) {
      print('Error deleting appliance: $e');
    }
  }

  double get _totalPowerConsumption {
    double total = 0;
    _selectedAppliances.forEach((appliance, isSelected) {
      if (isSelected) {
        total += _appliancePower[appliance] ?? 0;
      }
    });
    return total; // watts
  }

  double get _totalKwNeeded {
    return _totalPowerConsumption / 1000; // convert to kW
  }

  Duration get _energyDuration {
    if (_totalPowerConsumption == 0) {
      return Duration(days: 999); // Infinite if no appliances selected
    }
    double hours = _collectedEnergy / _totalKwNeeded;
    return Duration(minutes: (hours * 60).round());
  }

  String get _durationText {
    if (_totalPowerConsumption == 0) {
      return '∞';
    }
    int totalMinutes = _energyDuration.inMinutes;
    int days = totalMinutes ~/ (24 * 60);
    int hours = (totalMinutes % (24 * 60)) ~/ 60;
    int minutes = totalMinutes % 60;

    if (days > 0) {
      return '${days}d ${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  Color get _durationColor {
    int totalHours = _energyDuration.inHours;
    if (_totalPowerConsumption == 0) return Color(0xFF4A90E2);
    if (totalHours >= 12) return Color(0xFF4A90E2);
    if (totalHours >= 6) return Color(0xFF4A90E2);
    if (totalHours >= 2) return Color(0xFFF59E0B);
    return Color(0xFFEF4444);
  }

  List<Color> get _gradientColors {
    int totalHours = _energyDuration.inHours;
    if (_totalPowerConsumption == 0) return [Color(0xFF4A90E2), Color(0xFF50C9C3)];
    if (totalHours >= 12) return [Color(0xFF4A90E2), Color(0xFF50C9C3)];
    if (totalHours >= 6) return [Color(0xFF4A90E2), Color(0xFF50C9C3)];
    if (totalHours >= 2) return [Color(0xFFF59E0B), Color(0xFFF97316)];
    return [Color(0xFFEF4444), Color(0xFFDC2626)];
  }

  void _updateColorAnimation() {
    Color newColor = _durationColor;
    if (newColor != _previousColor) {
      _colorAnimation = ColorTween(
        begin: _previousColor,
        end: newColor,
      ).animate(CurvedAnimation(
        parent: _colorAnimationController,
        curve: Curves.easeInOut,
      ));
      _previousColor = newColor;
      _colorAnimationController.forward(from: 0.0);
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

    return Scaffold(
      body: AnimatedContainer(
        duration: Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _gradientColors,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Energy Duration',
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

              // Duration Result Card - Hero Section
              FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 24),
                  padding: EdgeInsets.all(36),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.25),
                        Colors.white.withOpacity(0.12),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.4),
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 30,
                        spreadRadius: 2,
                        offset: Offset(0, 15),
                      ),
                      BoxShadow(
                        color: Colors.white.withOpacity(0.1),
                        blurRadius: 20,
                        spreadRadius: -5,
                        offset: Offset(0, -5),
                      ),
                      BoxShadow(
                        color: _durationColor.withOpacity(0.3),
                        blurRadius: 35,
                        spreadRadius: 5,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0.9, end: 1.0),
                        duration: Duration(milliseconds: 1200),
                        curve: Curves.easeInOut,
                        builder: (context, scale, child) {
                          return Transform.scale(
                            scale: scale + (0.05 * (1 - scale).abs()),
                            child: child,
                          );
                        },
                        onEnd: () {
                          // Rebuild to create continuous pulse
                          if (mounted) setState(() {});
                        },
                        child: Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.white.withOpacity(0.35), Colors.white.withOpacity(0.2)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withOpacity(0.5),
                              width: 2.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 15,
                                offset: Offset(0, 6),
                              ),
                              BoxShadow(
                                color: _durationColor.withOpacity(0.4),
                                blurRadius: 25,
                                spreadRadius: 3,
                                offset: Offset(0, 0),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.timer_rounded,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Energy Will Last',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white.withOpacity(0.95),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0.95, end: 1.0),
                        duration: Duration(milliseconds: 400),
                        curve: Curves.elasticOut,
                        builder: (context, scale, child) {
                          return Transform.scale(
                            scale: scale,
                            child: child,
                          );
                        },
                        child: Text(
                          _durationText,
                          key: ValueKey(_durationText),
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            height: 1,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                              Shadow(
                                color: Colors.white.withOpacity(0.5),
                                blurRadius: 20,
                                offset: Offset(0, 0),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: 16),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.white.withOpacity(0.3), Colors.white.withOpacity(0.2)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.4),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.flash_on, color: Colors.white, size: 20),
                            SizedBox(width: 8),
                            Text(
                              '${_totalKwNeeded.toStringAsFixed(2)} kW needed',
                              style: TextStyle(
                                fontSize: 17,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.25),
                                    blurRadius: 5,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 28),

              // Controls Section
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 20,
                        offset: Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(20),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Collected Energy Slider
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                            child: Text(
                              'COLLECTED SOLAR ENERGY',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[600],
                                letterSpacing: 1.5,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 3,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 12),

                          MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: AnimatedContainer(
                              duration: Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              padding: EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white,
                                    Color(0xFFFFF7ED),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: Color(0xFFF59E0B).withOpacity(0.2),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 15,
                                    spreadRadius: 1,
                                    offset: Offset(0, 5),
                                  ),
                                  BoxShadow(
                                    color: Color(0xFFF59E0B).withOpacity(0.15),
                                    blurRadius: 20,
                                    spreadRadius: 3,
                                    offset: Offset(0, 3),
                                  ),
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.7),
                                    blurRadius: 12,
                                    spreadRadius: -3,
                                    offset: Offset(0, -3),
                                  ),
                                ],
                              ),
                              child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Color(0xFFF59E0B).withOpacity(0.4),
                                            blurRadius: 12,
                                            spreadRadius: 2,
                                            offset: Offset(0, 4),
                                          ),
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.1),
                                            blurRadius: 8,
                                            offset: Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: Icon(Icons.battery_charging_full, color: Colors.white, size: 22),
                                    ),
                                    SizedBox(width: 14),
                                    Expanded(
                                      child: Text(
                                        'Stored Energy',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey[800],
                                          shadows: [
                                            Shadow(
                                              color: Colors.black.withOpacity(0.15),
                                              blurRadius: 4,
                                              offset: Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Color(0xFFF59E0B).withOpacity(0.15),
                                            Color(0xFFF59E0B).withOpacity(0.08),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Color(0xFFF59E0B).withOpacity(0.3),
                                          width: 1.2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Color(0xFFF59E0B).withOpacity(0.2),
                                            blurRadius: 6,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        '${_collectedEnergy.toStringAsFixed(1)} kWh',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFF59E0B),
                                          shadows: [
                                            Shadow(
                                              color: Colors.white.withOpacity(0.8),
                                              blurRadius: 4,
                                              offset: Offset(0, 0),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12),
                                SliderTheme(
                                  data: SliderThemeData(
                                    trackHeight: 4,
                                    activeTrackColor: Color(0xFFF59E0B),
                                    inactiveTrackColor: Color(0xFFF59E0B).withOpacity(0.15),
                                    thumbColor: Color(0xFFF59E0B),
                                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8),
                                    overlayColor: Color(0xFFF59E0B).withOpacity(0.2),
                                    overlayShape: RoundSliderOverlayShape(overlayRadius: 18),
                                  ),
                                  child: Slider(
                                    value: _collectedEnergy,
                                    min: 0.5,
                                    max: 20.0,
                                    onChanged: (value) => setState(() {
                                      _collectedEnergy = value;
                                      _updateColorAnimation();
                                    }),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ),

                          SizedBox(height: 24),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                                child: Text(
                                  'SELECT APPLIANCES IN USE',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[600],
                                    letterSpacing: 1.5,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 3,
                                        offset: Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              MouseRegion(
                                cursor: SystemMouseCursors.click,
                                onEnter: (_) => setState(() {}),
                                onExit: (_) => setState(() {}),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween<double>(begin: 1.0, end: 1.0),
                                  duration: Duration(milliseconds: 200),
                                  builder: (context, scale, child) {
                                    return Transform.scale(
                                      scale: scale,
                                      child: child,
                                    );
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Color(0xFF10B981).withOpacity(0.3),
                                          blurRadius: 12,
                                          spreadRadius: 2,
                                          offset: Offset(0, 4),
                                        ),
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 8,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton.icon(
                                      onPressed: _showAddApplianceDialog,
                                      icon: Icon(Icons.add_circle_outline, size: 18),
                                      label: Text(
                                        'Add',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black.withOpacity(0.2),
                                              blurRadius: 3,
                                              offset: Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Color(0xFF10B981),
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        elevation: 0,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),

                          // Appliances Grid
                          ..._selectedAppliances.keys.map((appliance) {
                            return _buildApplianceCard(appliance);
                          }).toList(),

                          SizedBox(height: 12),

                          // Info Card
                          Container(
                            padding: EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  _durationColor.withOpacity(0.15),
                                  _durationColor.withOpacity(0.08),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _durationColor.withOpacity(0.4),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.08),
                                  blurRadius: 15,
                                  spreadRadius: 1,
                                  offset: Offset(0, 4),
                                ),
                                BoxShadow(
                                  color: _durationColor.withOpacity(0.2),
                                  blurRadius: 20,
                                  spreadRadius: 3,
                                  offset: Offset(0, 3),
                                ),
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.6),
                                  blurRadius: 12,
                                  spreadRadius: -3,
                                  offset: Offset(0, -2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        _durationColor.withOpacity(0.25),
                                        _durationColor.withOpacity(0.15),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: _durationColor.withOpacity(0.4),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _durationColor.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.info_outline,
                                    color: _durationColor,
                                    size: 24,
                                  ),
                                ),
                                SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    'Select appliances to see how long your ${_collectedEnergy.toStringAsFixed(1)} kWh of solar energy will last.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[700],
                                      fontWeight: FontWeight.w500,
                                      height: 1.4,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 3,
                                          offset: Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildApplianceCard(String appliance) {
    bool isSelected = _selectedAppliances[appliance] ?? false;
    bool isCustom = !_defaultAppliances.contains(appliance);
    Color color = _applianceColors[appliance] ?? Color(0xFF4A90E2);
    IconData icon = _applianceIcons[appliance] ?? Icons.power;
    double power = _appliancePower[appliance] ?? 0;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          gradient: isSelected 
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withOpacity(0.15),
                    color.withOpacity(0.08),
                  ],
                )
              : LinearGradient(
                  colors: [Colors.white, Colors.grey.shade50],
                ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: 2.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 15,
                    spreadRadius: 1,
                    offset: Offset(0, 5),
                  ),
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 3,
                    offset: Offset(0, 3),
                  ),
                  BoxShadow(
                    color: Colors.white.withOpacity(0.6),
                    blurRadius: 12,
                    spreadRadius: -3,
                    offset: Offset(0, -3),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 12,
                    spreadRadius: 1,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            setState(() {
              _selectedAppliances[appliance] = !isSelected;
              _updateColorAnimation();
            });
          },
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isSelected
                          ? [color, color.withOpacity(0.8)]
                          : [Colors.grey.shade300, Colors.grey.shade200],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: color.withOpacity(0.5),
                              blurRadius: 15,
                              spreadRadius: 2,
                              offset: Offset(0, 4),
                            ),
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 10,
                              offset: Offset(0, 3),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Icon(
                    icon,
                    color: isSelected ? Colors.white : Colors.grey.shade600,
                    size: 24,
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AnimatedDefaultTextStyle(
                              duration: Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? color : Colors.grey[800],
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.15),
                                    blurRadius: 4,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Text(appliance),
                            ),
                          ),
                          if (isCustom)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF10B981).withOpacity(0.2),
                                    Color(0xFF10B981).withOpacity(0.12),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Color(0xFF10B981).withOpacity(0.4),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0xFF10B981).withOpacity(0.2),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                'Custom',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF10B981),
                                  shadows: [
                                    Shadow(
                                      color: Colors.white.withOpacity(0.7),
                                      blurRadius: 3,
                                      offset: Offset(0, 0),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 2),
                      Text(
                        '${power.toInt()} watts',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 2,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                if (isCustom)
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.shade200.withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(Icons.delete_outline, size: 20),
                      color: Colors.red.shade400,
                      tooltip: 'Remove appliance',
                      onPressed: () {
                        _showRemoveApplianceDialog(appliance);
                      },
                      padding: EdgeInsets.all(8),
                      constraints: BoxConstraints(),
                    ),
                  ),
                AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isSelected ? color : Colors.grey.shade200,
                    shape: BoxShape.circle,
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: color.withOpacity(0.4),
                              blurRadius: 8,
                              spreadRadius: 1,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : [],
                  ),
                  child: Icon(
                    isSelected ? Icons.check : Icons.add,
                    color: isSelected ? Colors.white : Colors.grey.shade600,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }

  void _showAddApplianceDialog() {
    String selectedType = 'Other';
    String customName = '';
    double customWatts = 100;
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Color(0xFF1E293B),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF059669)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.add_circle, color: Colors.white, size: 24),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Add Appliance',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Appliance Type',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Color(0xFF334155)),
                      ),
                      child: DropdownButton<String>(
                        value: selectedType,
                        isExpanded: true,
                        dropdownColor: Color(0xFF1E293B),
                        underline: SizedBox(),
                        style: TextStyle(color: Colors.white, fontSize: 15),
                        items: _commonApplianceWatts.keys.map((String type) {
                          return DropdownMenuItem<String>(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setDialogState(() {
                              selectedType = newValue;
                              customWatts = _commonApplianceWatts[newValue] ?? 100;
                            });
                          }
                        },
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Custom Name (Optional)',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    TextField(
                      style: TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'e.g., Bedroom AC',
                        hintStyle: TextStyle(color: Color(0xFF64748B)),
                        filled: true,
                        fillColor: Color(0xFF0F172A),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Color(0xFF334155)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Color(0xFF334155)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Color(0xFF10B981), width: 2),
                        ),
                      ),
                      onChanged: (value) {
                        customName = value;
                      },
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Power Consumption',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Color(0xFF334155)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${customWatts.toInt()} watts',
                                style: TextStyle(
                                  color: Color(0xFF10B981),
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${(customWatts / 1000).toStringAsFixed(2)} kW',
                                style: TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          SliderTheme(
                            data: SliderThemeData(
                              activeTrackColor: Color(0xFF10B981),
                              inactiveTrackColor: Color(0xFF334155),
                              thumbColor: Color(0xFF10B981),
                              overlayColor: Color(0xFF10B981).withOpacity(0.2),
                            ),
                            child: Slider(
                              value: customWatts,
                              min: 10,
                              max: 5000,
                              divisions: 499,
                              onChanged: (value) {
                                setDialogState(() {
                                  customWatts = value;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    String finalName = customName.isEmpty ? selectedType : customName;
                    
                    // Add to maps
                    setState(() {
                      _selectedAppliances[finalName] = false;
                      _appliancePower[finalName] = customWatts;
                      
                      // Assign icon and color based on type
                      if (_applianceIcons.containsKey(selectedType)) {
                        _applianceIcons[finalName] = _applianceIcons[selectedType]!;
                      } else {
                        _applianceIcons[finalName] = Icons.power;
                      }
                      
                      if (_applianceColors.containsKey(selectedType)) {
                        _applianceColors[finalName] = _applianceColors[selectedType]!;
                      } else {
                        _applianceColors[finalName] = Color(0xFF4A90E2);
                      }
                    });
                    
                    // Save to database
                    await _saveApplianceToDatabase(finalName, selectedType, customWatts);
                    
                    Navigator.pop(context);
                    
                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$finalName added successfully!'),
                        backgroundColor: Color(0xFF10B981),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text('Add Appliance'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showRemoveApplianceDialog(String appliance) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.red.shade400,
                  size: 28,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Remove Appliance',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[900],
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to remove this appliance from the list?',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.red.shade50,
                      Colors.red.shade100.withOpacity(0.3),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.red.shade200,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _applianceIcons[appliance] ?? Icons.power,
                      color: Colors.red.shade700,
                      size: 24,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appliance,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[900],
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            '${(_appliancePower[appliance] ?? 0).toInt()} watts',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.amber.shade200,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.amber.shade700,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'This will remove it from your appliance list. You can add it back later.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                setState(() {
                  _selectedAppliances.remove(appliance);
                  _appliancePower.remove(appliance);
                  _applianceIcons.remove(appliance);
                  _applianceColors.remove(appliance);
                  _updateColorAnimation();
                });
                
                // Delete from database
                await _deleteApplianceFromDatabase(appliance);
                
                Navigator.pop(context);
                
                // Show success message
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white),
                        SizedBox(width: 12),
                        Text('$appliance removed successfully!'),
                      ],
                    ),
                    backgroundColor: Color(0xFF10B981),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade400,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text('Remove'),
            ),
          ],
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';

// 💡 SMART SOLAR TIPS & AWARENESS HUB
class SmartSolarTipsScreen extends StatefulWidget {
  const SmartSolarTipsScreen({Key? key}) : super(key: key);

  @override
  _SmartSolarTipsScreenState createState() => _SmartSolarTipsScreenState();
}

class _SmartSolarTipsScreenState extends State<SmartSolarTipsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late List<Map<String, dynamic>> _tipCategories;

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
    _animationController.forward();
    
    // Shuffle tips on init
    _shuffleTips();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _shuffleTips() {
    final random = Random();
    
    // All available tips for each category
    final maintenanceTips = [
      '🧹 Clean panels every 2-3 months for optimal performance',
      '💧 Use soft cloth and water - avoid harsh chemicals',
      '🔍 Inspect for cracks or damage regularly',
      '🌿 Trim nearby trees to prevent shading',
      '🔧 Schedule professional inspection annually',
      '🌧️ Rain naturally cleans panels, reducing maintenance',
      '🪜 Ensure safe access for regular cleaning',
      '🔌 Check all electrical connections quarterly',
      '📸 Document panel condition with photos',
      '🛡️ Install bird guards to prevent nesting',
      '❄️ Remove snow buildup in winter months',
      '🌡️ Check inverter temperature readings monthly',
    ];
    
    final optimizationTips = [
      '⚡ Peak sun hours: 10 AM - 2 PM produces most energy',
      '📊 Monitor daily output to spot efficiency drops',
      '🌡️ Panels work best at 25°C (77°F)',
      '☁️ Even cloudy days generate 10-25% power',
      '🔋 Store excess energy in batteries for night use',
      '📐 Optimal panel angle equals your latitude',
      '🧭 South-facing panels maximize production',
      '💨 Good ventilation prevents overheating',
      '🌅 Morning sun is gentler and more efficient',
      '📱 Use smart apps to track performance',
      '⚙️ Inverter efficiency affects total output',
      '🔄 Micro-inverters can boost output by 5-10%',
    ];
    
    final environmentalTips = [
      '🌍 1 kW solar = 1.5 tons CO₂ saved per year',
      '🌳 Equivalent to planting 40 trees annually',
      '💧 Saves 16,000 gallons of water vs coal',
      '♻️ Solar panels are 95% recyclable',
      '🏡 Reduces carbon footprint by 3-4 tons/year',
      '🌊 Prevents ocean acidification from emissions',
      '🐦 No harm to wildlife unlike fossil fuels',
      '🌬️ Reduces air pollution in your community',
      '🌾 Prevents soil contamination from mining',
      '🔥 Decreases greenhouse gas emissions by 80%',
      '🌏 Helps combat climate change globally',
      '💚 Clean energy for future generations',
    ];
    
    final costSavingsTips = [
      '💰 Average payback period: 5-7 years',
      '📉 Electricity bills can drop by 50-90%',
      '🏠 Increases home value by 4.1% on average',
      '💵 Tax credits can cover 26% of installation',
      '📈 20-year ROI typically exceeds 200%',
      '🔒 Protection against rising energy costs',
      '💳 Many utilities offer net metering credits',
      '🏦 Solar loans available with low interest',
      '📊 Panel warranties last 25+ years',
      '🎯 Zero fuel costs for 25+ years',
      '💎 Long-term investment that pays dividends',
      '🌟 Government rebates reduce upfront costs',
    ];
    
    final smartUsageTips = [
      '⏰ Run heavy appliances during peak sun hours',
      '🔌 Unplug devices when not in use',
      '💡 Switch to LED bulbs - use 75% less energy',
      '❄️ Set AC to 24°C for optimal efficiency',
      '🌙 Use timers for outdoor lighting',
      '� Insulate your home to reduce energy needs',
      '🌀 Use ceiling fans instead of AC when possible',
      '🍳 Batch cook meals to use oven efficiently',
      '🧺 Do laundry during sunny afternoon hours',
      '💻 Enable power-saving modes on electronics',
      '🚿 Install low-flow fixtures to save energy',
      '📺 Unplug chargers when not charging',
    ];
    
    _tipCategories = [
      {
        'icon': Icons.cleaning_services_rounded,
        'title': 'Maintenance Tips',
        'gradient': [Color(0xFF10B981), Color(0xFF059669)],
        'tips': (maintenanceTips..shuffle(random)).take(5).toList(),
      },
      {
        'icon': Icons.wb_sunny_rounded,
        'title': 'Energy Optimization',
        'gradient': [Color(0xFF4A90E2), Color(0xFF50C9C3)],
        'tips': (optimizationTips..shuffle(random)).take(5).toList(),
      },
      {
        'icon': Icons.eco_rounded,
        'title': 'Environmental Impact',
        'gradient': [Color(0xFF4A90E2), Color(0xFF50C9C3)],
        'tips': (environmentalTips..shuffle(random)).take(5).toList(),
      },
      {
        'icon': Icons.attach_money_rounded,
        'title': 'Cost Savings',
        'gradient': [Color(0xFF4A90E2), Color(0xFF50C9C3)],
        'tips': (costSavingsTips..shuffle(random)).take(5).toList(),
      },
      {
        'icon': Icons.lightbulb_outline_rounded,
        'title': 'Smart Usage',
        'gradient': [Color(0xFFEC4899), Color(0xFFDB2777)],
        'tips': (smartUsageTips..shuffle(random)).take(5).toList(),
      },
    ]..shuffle(random);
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
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF4A90E2), // Blue (same as welcome page)
              Color(0xFF50C9C3), // Teal (same as welcome page)
            ],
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
                        'Solar Tips & Awareness',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                            Shadow(
                              color: Color(0xFF50C9C3).withOpacity(0.5),
                              blurRadius: 15,
                              offset: Offset(0, 0),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.white.withOpacity(0.3), Colors.white.withOpacity(0.15)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.4),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                          BoxShadow(
                            color: Colors.amber.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 2,
                            offset: Offset(0, 0),
                          ),
                        ],
                      ),
                      child: Icon(Icons.lightbulb_rounded, color: Colors.white, size: 24),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Header Card
              FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 24),
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.25),
                        Colors.white.withOpacity(0.12),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.4),
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 30,
                        spreadRadius: 2,
                        offset: Offset(0, 12),
                      ),
                      BoxShadow(
                        color: Color(0xFF50C9C3).withOpacity(0.3),
                        blurRadius: 35,
                        spreadRadius: 5,
                        offset: Offset(0, 8),
                      ),
                      BoxShadow(
                        color: Color(0xFF4A90E2).withOpacity(0.25),
                        blurRadius: 25,
                        spreadRadius: 3,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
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
                              color: Colors.amber.withOpacity(0.5),
                              blurRadius: 25,
                              spreadRadius: 3,
                              offset: Offset(0, 0),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.tips_and_updates_rounded,
                          size: 36,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Expert Solar Insights',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 10,
                              offset: Offset(0, 3),
                            ),
                            Shadow(
                              color: Colors.white.withOpacity(0.5),
                              blurRadius: 20,
                              offset: Offset(0, 0),
                            ),
                          ],
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Optimize your solar experience with these tips',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.95),
                          fontWeight: FontWeight.w500,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 28),

              // Tips Categories
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFF8FAFC), Colors.white],
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 30,
                        spreadRadius: 5,
                        offset: Offset(0, -10),
                      ),
                    ],
                  ),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: ListView.builder(
                      padding: EdgeInsets.fromLTRB(20, 24, 20, 20),
                      itemCount: _tipCategories.length,
                      itemBuilder: (context, index) {
                        final category = _tipCategories[index];
                        return _buildCategoryCard(category, index);
                      },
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

  Widget _buildCategoryCard(Map<String, dynamic> category, int index) {
    final gradient = category['gradient'] as List<Color>;
    
    return Container(
      margin: EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFFAFAFA)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: gradient[0].withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 2,
            offset: Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 15,
            offset: Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.7),
            blurRadius: 10,
            spreadRadius: -3,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Gradient
          Container(
            padding: EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradient,
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: gradient[0].withOpacity(0.4),
                  blurRadius: 15,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.white.withOpacity(0.35), Colors.white.withOpacity(0.2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.5),
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(category['icon'], color: Colors.white, size: 28),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Text(
                    category['title'],
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                        Shadow(
                          color: Colors.white.withOpacity(0.3),
                          blurRadius: 12,
                          offset: Offset(0, 0),
                        ),
                      ],
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.white.withOpacity(0.35), Colors.white.withOpacity(0.2)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.4),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '${(category['tips'] as List).length} tips',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Tips List
          Padding(
            padding: EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: (category['tips'] as List<String>).asMap().entries.map((entry) {
                final tipIndex = entry.key;
                final tip = entry.value;
                
                return Container(
                  margin: EdgeInsets.only(bottom: tipIndex < (category['tips'] as List).length - 1 ? 16 : 0),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        gradient[0].withOpacity(0.12),
                        gradient[1].withOpacity(0.06),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: gradient[0].withOpacity(0.25),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: gradient[0].withOpacity(0.1),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                      BoxShadow(
                        color: Colors.white.withOpacity(0.8),
                        blurRadius: 4,
                        spreadRadius: -2,
                        offset: Offset(0, -1),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.only(top: 2),
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: gradient,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: gradient[0].withOpacity(0.4),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          tip,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[800],
                            height: 1.5,
                            fontWeight: FontWeight.w500,
                            shadows: [
                              Shadow(
                                color: Colors.white.withOpacity(0.8),
                                blurRadius: 2,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

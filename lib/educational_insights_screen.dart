import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import 'services/user_profile_service.dart';
import 'config/supabase_config.dart';

// 📚 EDUCATIONAL INSIGHTS - Enhanced with Search, Save, and Did You Know
class EducationalInsightsScreen extends StatefulWidget {
  const EducationalInsightsScreen({Key? key}) : super(key: key);

  @override
  _EducationalInsightsScreenState createState() => _EducationalInsightsScreenState();
}

class _EducationalInsightsScreenState extends State<EducationalInsightsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<String> _savedInsights = [];
  int _currentDidYouKnowIndex = 0;
  final UserProfileService _profileService = UserProfileService();
  late List<Map<String, dynamic>> _insights;

  final List<String> _didYouKnowFacts = const [
    "☀️ The sun provides more energy to Earth in one hour than the entire world uses in a year!",
    "🌍 Solar energy is the most abundant energy resource on Earth - 173,000 terawatts continuously!",
    "💰 Solar panel costs have dropped by 99% since 1977, making it more accessible than ever.",
    "🔋 A single solar panel can power a laptop for over 30 hours on one day's charge.",
    "🏠 Installing solar panels can increase your home's value by an average of 4.1%.",
    "🌱 The average home solar system offsets 3-4 tons of carbon emissions annually.",
    "⚡ Solar panels can still generate electricity on cloudy days at 10-25% efficiency.",
    "🛰️ The International Space Station is powered by solar panels covering half an acre!",
    "🌊 Ocean thermal energy conversion can complement solar in tropical regions.",
    "🏭 Germany generates 50% of its electricity from renewable sources, with solar playing a major role.",
    "🔬 Perovskite solar cells could reach 30% efficiency in the next decade.",
    "🌙 Moonlight contains reflected sunlight - technically it can generate minuscule solar power!",
    "🚗 Solar-powered cars can travel over 400 miles on a single charge.",
    "💡 Solar energy creates more jobs per unit of electricity than coal or natural gas.",
    "🌡️ Solar panels actually work better in cold, sunny conditions than hot ones.",
    "🏘️ Community solar projects allow renters to benefit from solar energy.",
  ];

  @override
  void initState() {
    super.initState();
    _shuffleInsights();
    _loadSavedInsights();
    _rotateFact();
  }

  void _shuffleInsights() {
    final random = Random();
    
    // Define all available facts for each insight
    final allFacts = {
      'How Solar Panels Work': [
        'PV cells are made of semiconductor materials like silicon',
        'Each panel typically contains 60-72 solar cells',
        'Panels can last 25-30 years with minimal maintenance',
        'Converts photons directly into electrons',
        'No moving parts means less wear and tear',
        'Efficiency improves in cooler temperatures',
        'Modern panels are 15-22% efficient',
        'Bifacial panels capture light from both sides',
      ],
      'Peak Sun Hours Explained': [
        'Not the same as daylight hours',
        'Varies by season and location',
        'Philippines averages 4.5-5.5 peak sun hours daily',
        'Measured at 1000 watts per square meter',
        'Best production occurs between 10 AM - 2 PM',
        'Clouds reduce but don\'t eliminate production',
        'Tilting panels optimizes peak sun exposure',
        'Winter has fewer peak sun hours than summer',
      ],
      'Net Metering Benefits': [
        'Excess energy is credited at retail rate',
        'Credits can be used when panels aren\'t producing',
        'Reduces payback period significantly',
        'Effectively uses the grid as a battery',
        'Available in many countries and states',
        'Can result in zero electric bills',
        'Helps stabilize the grid during peak times',
        'Monthly rollover of unused credits in most areas',
      ],
      'Solar vs Traditional Energy': [
        'Zero greenhouse gas emissions during operation',
        'Solar costs have dropped 90% in the last decade',
        'No fuel costs or price volatility',
        'Creates more jobs than fossil fuels',
        'Silent operation vs noisy generators',
        'Renewable unlike finite fossil fuels',
        'Lower long-term maintenance costs',
        'Scalable from small homes to large farms',
      ],
      'Solar Panel Maintenance': [
        'Clean panels 2-4 times per year',
        'Check for debris, bird droppings, and dust',
        'Annual professional inspection recommended',
        'Rain provides natural cleaning',
        'Soft brush and water are best',
        'Avoid harsh chemicals that damage coating',
        'Monitor performance to catch issues early',
        'Trim nearby trees to prevent shading',
      ],
      'Battery Storage Systems': [
        'Lithium-ion batteries are most common',
        'Typical lifespan of 10-15 years',
        'Can power home during grid outages',
        'Stores excess daytime solar energy',
        'Enables energy independence',
        'Prices dropping 70% since 2015',
        'Smart systems optimize charge/discharge cycles',
        'Capacity measured in kilowatt-hours (kWh)',
      ],
      'Solar Inverters': [
        'Converts DC electricity to AC for home use',
        'String inverters are most economical',
        'Microinverters optimize each panel individually',
        'Efficiency ratings typically 95-98%',
        'Modern inverters include monitoring capabilities',
        'Lifespan of 10-15 years',
        'Hybrid inverters work with batteries',
        'Some models include smart home integration',
      ],
      'Environmental Impact': [
        'Reduces carbon footprint by 80% vs coal',
        'Prevents air and water pollution',
        'No toxic emissions during operation',
        'Panels are 95% recyclable',
        'Saves thousands of gallons of water annually',
        'Helps combat climate change',
        'Reduces dependence on fossil fuels',
        'Minimal impact on wildlife habitats',
      ],
      'Grid-Tied vs Off-Grid': [
        'Grid-tied systems are more affordable',
        'Off-grid requires battery storage',
        'Grid-tied allows net metering benefits',
        'Off-grid provides complete independence',
        'Grid-tied has no backup during outages',
        'Off-grid systems need careful sizing',
        'Hybrid systems offer best of both worlds',
        'Grid-tied is easier to maintain',
      ],
      'Solar Financing Options': [
        'Cash purchase offers best long-term ROI',
        'Solar loans available with low interest',
        'Leases require no upfront costs',
        'PPAs charge for electricity produced',
        'Tax credits reduce overall cost by 26-30%',
        'Some utilities offer rebate programs',
        'PACE financing tied to property taxes',
        'ROI typically achieved in 5-8 years',
      ],
      'Seasonal Solar Production': [
        'Summer produces more energy than winter',
        'Panel angle affects seasonal efficiency',
        'Snow can slide off tilted panels',
        'Longer daylight hours boost summer output',
        'Cold temperatures improve panel efficiency',
        'Spring and fall offer balanced production',
        'Tracking systems maximize year-round output',
        'Battery storage smooths seasonal variations',
      ],
      'Solar Technology Advances': [
        'Perovskite cells promise higher efficiency',
        'Transparent solar panels in development',
        'Solar paint and fabrics being researched',
        'Bifacial panels capture reflected light',
        'Concentrated solar uses mirrors for heat',
        'Building-integrated PV blends with architecture',
        'Floating solar farms maximize space',
        'AI optimizes panel performance in real-time',
      ],
    };
    
    _insights = [
      {
        'title': 'How Solar Panels Work',
        'icon': Icons.lightbulb,
        'color': Color(0xFFFFA500),
        'category': 'Technology',
        'content': 'Solar panels convert sunlight into electricity through photovoltaic cells. When sunlight hits these cells, electrons are knocked loose, creating an electric current.',
        'facts': (allFacts['How Solar Panels Work']!..shuffle(random)).take(3).toList(),
      },
      {
        'title': 'Peak Sun Hours Explained',
        'icon': Icons.access_time,
        'color': Color(0xFF00BFFF),
        'category': 'Energy',
        'content': 'Peak sun hours are when solar irradiance reaches 1000 watts per square meter. This typically occurs during midday when the sun is highest.',
        'facts': (allFacts['Peak Sun Hours Explained']!..shuffle(random)).take(3).toList(),
      },
      {
        'title': 'Net Metering Benefits',
        'icon': Icons.swap_horiz,
        'color': Color(0xFF81B29A),
        'category': 'Savings',
        'content': 'Net metering allows you to sell excess solar energy back to the grid, earning credits that offset your electricity costs.',
        'facts': (allFacts['Net Metering Benefits']!..shuffle(random)).take(3).toList(),
      },
      {
        'title': 'Solar vs Traditional Energy',
        'icon': Icons.compare_arrows,
        'color': Color(0xFFE76F51),
        'category': 'Environment',
        'content': 'Solar energy is renewable, clean, and becoming more cost-effective than traditional fossil fuels.',
        'facts': (allFacts['Solar vs Traditional Energy']!..shuffle(random)).take(3).toList(),
      },
      {
        'title': 'Solar Panel Maintenance',
        'icon': Icons.build,
        'color': Color(0xFF9C27B0),
        'category': 'Maintenance',
        'content': 'Solar panels require minimal maintenance but regular cleaning and inspections ensure optimal performance.',
        'facts': (allFacts['Solar Panel Maintenance']!..shuffle(random)).take(3).toList(),
      },
      {
        'title': 'Battery Storage Systems',
        'icon': Icons.battery_charging_full,
        'color': Color(0xFF4CAF50),
        'category': 'Technology',
        'content': 'Solar batteries store excess energy for use during nighttime or cloudy days, increasing energy independence.',
        'facts': (allFacts['Battery Storage Systems']!..shuffle(random)).take(3).toList(),
      },
      {
        'title': 'Solar Inverters',
        'icon': Icons.power,
        'color': Color(0xFF2196F3),
        'category': 'Technology',
        'content': 'Inverters convert DC electricity from solar panels to AC electricity used in your home, making solar energy usable.',
        'facts': (allFacts['Solar Inverters']!..shuffle(random)).take(3).toList(),
      },
      {
        'title': 'Environmental Impact',
        'icon': Icons.eco,
        'color': Color(0xFF66BB6A),
        'category': 'Environment',
        'content': 'Solar energy significantly reduces your carbon footprint and helps combat climate change with zero emissions.',
        'facts': (allFacts['Environmental Impact']!..shuffle(random)).take(3).toList(),
      },
      {
        'title': 'Grid-Tied vs Off-Grid',
        'icon': Icons.electrical_services,
        'color': Color(0xFFFF9800),
        'category': 'Systems',
        'content': 'Grid-tied systems connect to the utility grid while off-grid systems operate independently with battery backup.',
        'facts': (allFacts['Grid-Tied vs Off-Grid']!..shuffle(random)).take(3).toList(),
      },
      {
        'title': 'Solar Financing Options',
        'icon': Icons.account_balance_wallet,
        'color': Color(0xFF00897B),
        'category': 'Savings',
        'content': 'Multiple financing options including cash purchase, loans, leases, and PPAs make solar accessible to everyone.',
        'facts': (allFacts['Solar Financing Options']!..shuffle(random)).take(3).toList(),
      },
      {
        'title': 'Seasonal Solar Production',
        'icon': Icons.wb_sunny,
        'color': Color(0xFFFFB300),
        'category': 'Energy',
        'content': 'Solar production varies by season due to daylight hours and sun angle, with summer typically producing the most energy.',
        'facts': (allFacts['Seasonal Solar Production']!..shuffle(random)).take(3).toList(),
      },
      {
        'title': 'Solar Technology Advances',
        'icon': Icons.science,
        'color': Color(0xFF7B1FA2),
        'category': 'Technology',
        'content': 'Cutting-edge solar technologies like perovskite cells and solar paint promise even greater efficiency in the future.',
        'facts': (allFacts['Solar Technology Advances']!..shuffle(random)).take(3).toList(),
      },
    ]..shuffle(random);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedInsights() async {
    if (SupabaseConfig.isLoggedIn) {
      // Load from Supabase
      try {
        final insights = await _profileService.getSavedInsights();
        setState(() {
          _savedInsights = insights.map((i) => i['title'].toString()).toList();
        });
      } catch (e) {
        print('Error loading saved insights: $e');
      }
    } else {
      // Fallback to SharedPreferences for guest users
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _savedInsights = prefs.getStringList('saved_insights') ?? [];
      });
    }
  }

  Future<void> _toggleSave(String title) async {
    // Find the full insight data
    final insight = _insights.firstWhere(
      (i) => i['title'] == title,
      orElse: () => {},
    );
    
    if (insight.isEmpty) return;

    final isSaved = _savedInsights.contains(title);
    
    if (SupabaseConfig.isLoggedIn) {
      // Save to Supabase
      try {
        if (isSaved) {
          // Remove from saved - find the insight ID first
          final savedInsights = await _profileService.getSavedInsights();
          final savedInsight = savedInsights.firstWhere(
            (i) => i['title'] == title,
            orElse: () => {},
          );
          
          if (savedInsight.isNotEmpty && savedInsight['id'] != null) {
            await _profileService.deleteInsight(savedInsight['id']);
          }
          
          setState(() {
            _savedInsights.remove(title);
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Removed from saved'),
              duration: Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        } else {
          // Add to saved
          await _profileService.saveInsight(
            title: insight['title'] as String,
            content: insight['content'] as String,
            category: insight['category'] as String,
            isShared: false,
          );
          
          setState(() {
            _savedInsights.add(title);
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Saved!'),
              duration: Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Color(0xFF10B981),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving insight: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      // Fallback to SharedPreferences for guest users
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        if (isSaved) {
          _savedInsights.remove(title);
        } else {
          _savedInsights.add(title);
        }
      });
      await prefs.setStringList('saved_insights', _savedInsights);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isSaved ? 'Removed from saved' : 'Saved!'),
          duration: Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isSaved ? Color(0xFFEF4444) : Color(0xFF10B981),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _shareInsight(String title, String content) async {
    // Copy to clipboard
    Clipboard.setData(ClipboardData(text: '$title\n\n$content'));
    
    // Find the full insight data
    final insight = _insights.firstWhere(
      (i) => i['title'] == title,
      orElse: () => {},
    );
    
    // Save to Supabase as shared if user is logged in
    if (SupabaseConfig.isLoggedIn && insight.isNotEmpty) {
      try {
        await _profileService.saveInsight(
          title: insight['title'] as String,
          content: insight['content'] as String,
          category: insight['category'] as String,
          isShared: true,
        );
        
        // Also add to saved list if not already saved
        if (!_savedInsights.contains(title)) {
          setState(() {
            _savedInsights.add(title);
          });
        }
      } catch (e) {
        print('Error saving shared insight: $e');
      }
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied to clipboard!'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color(0xFF3B82F6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _rotateFact() {
    Future.delayed(Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _currentDidYouKnowIndex = (_currentDidYouKnowIndex + 1) % _didYouKnowFacts.length;
        });
        _rotateFact();
      }
    });
  }

  List<Map<String, dynamic>> get _filteredInsights {
    if (_searchQuery.isEmpty) return _insights;
    return _insights.where((insight) {
      final title = insight['title'].toString().toLowerCase();
      final content = insight['content'].toString().toLowerCase();
      final category = insight['category'].toString().toLowerCase();
      final query = _searchQuery.toLowerCase();
      return title.contains(query) || content.contains(query) || category.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _filteredInsights;
    
    return Scaffold(
      backgroundColor: Color(0xFFF8FAFC),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _shuffleInsights();
            _currentDidYouKnowIndex = Random().nextInt(_didYouKnowFacts.length);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Text('New insights loaded!'),
                ],
              ),
              backgroundColor: Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              duration: Duration(seconds: 2),
            ),
          );
        },
        color: Color(0xFF3B82F6),
        child: CustomScrollView(
          slivers: [
          // App Bar with Search
          SliverAppBar(
            expandedHeight: 70,
            floating: false,
            pinned: true,
            backgroundColor: Colors.white,
            foregroundColor: Colors.grey[900],
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Educational Insights',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[900],
                ),
              ),
              centerTitle: false,
              titlePadding: EdgeInsets.only(left: 16, bottom: 16),
            ),
            actions: [
              // Refresh Button
              Padding(
                padding: EdgeInsets.only(right: 8, bottom: 8),
                child: IconButton(
                  icon: Icon(Icons.refresh_rounded, size: 28),
                  tooltip: 'Refresh insights',
                  onPressed: () {
                    setState(() {
                      _shuffleInsights();
                      _currentDidYouKnowIndex = Random().nextInt(_didYouKnowFacts.length);
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.white),
                            SizedBox(width: 12),
                            Text('New insights loaded!'),
                          ],
                        ),
                        backgroundColor: Color(0xFF10B981),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          
          // Search Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF3B82F6).withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search topics, categories...',
                    prefixIcon: Icon(Icons.search, color: Color(0xFF3B82F6)),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
            ),
          ),
          
          // Did You Know Card
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: 500),
                child: _buildDidYouKnowCard(
                  _didYouKnowFacts[_currentDidYouKnowIndex],
                  key: ValueKey(_currentDidYouKnowIndex),
                ),
              ),
            ),
          ),
          
          // Results Count
          if (_searchQuery.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  '${filteredList.length} result${filteredList.length != 1 ? 's' : ''} found',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          
          // Insights List
          SliverPadding(
            padding: EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final insight = filteredList[index];
                  return _buildInsightCard(context, insight);
                },
                childCount: filteredList.length,
              ),
            ),
          ),
          
          // Footer Info
          if (_searchQuery.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF3B82F6).withOpacity(0.12),
                        Color(0xFF8B5CF6).withOpacity(0.12),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Color(0xFF3B82F6).withOpacity(0.25),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF3B82F6).withOpacity(0.15),
                        blurRadius: 15,
                        offset: Offset(0, 6),
                      ),
                      BoxShadow(
                        color: Color(0xFF8B5CF6).withOpacity(0.1),
                        blurRadius: 20,
                        spreadRadius: 2,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF3B82F6).withOpacity(0.4),
                              blurRadius: 15,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.auto_awesome,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        '${_insights.length} Topics Available',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[900],
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Color(0xFF3B82F6).withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.refresh, size: 16, color: Color(0xFF3B82F6)),
                          ),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Pull down or tap refresh to see new insights',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[700],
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
                    ],
                  ),
                ),
              ),
            ),
        ],
        ),
      ),
    );
  }

  Widget _buildDidYouKnowCard(String fact, {Key? key}) {
    return Container(
      key: key,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF8B5CF6).withOpacity(0.4),
            blurRadius: 25,
            spreadRadius: 2,
            offset: Offset(0, 8),
          ),
          BoxShadow(
            color: Color(0xFF6366F1).withOpacity(0.3),
            blurRadius: 30,
            spreadRadius: 5,
            offset: Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.white.withOpacity(0.3), Colors.white.withOpacity(0.2)],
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
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Icon(Icons.auto_awesome, color: Colors.white, size: 28),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Did You Know?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white.withOpacity(0.95),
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
                SizedBox(height: 6),
                Text(
                  fact,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    height: 1.5,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard(BuildContext context, Map<String, dynamic> insight) {
    final isSaved = _savedInsights.contains(insight['title']);
    
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFFAFAFA)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (insight['color'] as Color).withOpacity(0.25),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: (insight['color'] as Color).withOpacity(0.15),
            blurRadius: 20,
            spreadRadius: 2,
            offset: Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.7),
            blurRadius: 8,
            spreadRadius: -3,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Category Badge
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  (insight['color'] as Color).withOpacity(0.15),
                  (insight['color'] as Color).withOpacity(0.08),
                ],
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: (insight['color'] as Color).withOpacity(0.1),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            (insight['color'] as Color),
                            (insight['color'] as Color).withOpacity(0.7),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (insight['color'] as Color).withOpacity(0.4),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(insight['icon'] as IconData, color: Colors.white, size: 24),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  (insight['color'] as Color).withOpacity(0.25),
                                  (insight['color'] as Color).withOpacity(0.15),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: (insight['color'] as Color).withOpacity(0.3),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (insight['color'] as Color).withOpacity(0.15),
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              insight['category'] as String,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: insight['color'] as Color,
                                letterSpacing: 0.5,
                                shadows: [
                                  Shadow(
                                    color: Colors.white.withOpacity(0.5),
                                    blurRadius: 2,
                                    offset: Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            insight['title'] as String,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[900],
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 4,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Content
          Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight['content'] as String,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[800],
                    height: 1.6,
                    shadows: [
                      Shadow(
                        color: Colors.white.withOpacity(0.8),
                        blurRadius: 2,
                        offset: Offset(0, 1),
                      ),
                    ],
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
                        Color(0xFFF8FAFC),
                        Colors.white,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: (insight['color'] as Color).withOpacity(0.25),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (insight['color'] as Color).withOpacity(0.08),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Key Facts:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[900],
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 3,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 12),
                      ...(insight['facts'] as List<String>).map((fact) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: EdgeInsets.only(top: 2),
                                padding: EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      (insight['color'] as Color).withOpacity(0.2),
                                      (insight['color'] as Color).withOpacity(0.1),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: (insight['color'] as Color).withOpacity(0.3),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (insight['color'] as Color).withOpacity(0.2),
                                      blurRadius: 4,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.check,
                                  color: insight['color'] as Color,
                                  size: 12,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  fact,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[700],
                                    height: 1.5,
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
                    ],
                  ),
                ),
                SizedBox(height: 16),
                
                // Save and Share Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _toggleSave(insight['title'] as String),
                        icon: Icon(
                          isSaved ? Icons.bookmark : Icons.bookmark_border,
                          size: 18,
                        ),
                        label: Text(isSaved ? 'Saved' : 'Save'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: insight['color'] as Color,
                          side: BorderSide(color: (insight['color'] as Color).withOpacity(0.5)),
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _shareInsight(
                          insight['title'] as String,
                          insight['content'] as String,
                        ),
                        icon: Icon(Icons.share, size: 18),
                        label: Text('Share'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: insight['color'] as Color,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

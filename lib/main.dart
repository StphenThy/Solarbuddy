import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'config/supabase_config.dart';
import 'services/auth_service.dart';
import 'welcome_screen.dart';
import 'dashboard_screen.dart';
import 'forecast_screen.dart';
import 'smart_solar_tips_screen.dart';
import 'solar_efficiency_predictor_screen.dart';
import 'educational_insights_screen.dart';
import 'smart_usage_planner_screen.dart';
import 'profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await dotenv.load(fileName: ".env");
  
  // Initialize Supabase
  await SupabaseConfig.initialize();
  
  runApp(SolarBuddyApp());
}

class SolarBuddyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SolarBuddy',
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Color(0xFFFAFBFF),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF1565C0),
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Color(0xFF1565C0),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: Color(0xFF2196F3),
          unselectedItemColor: Colors.grey[600],
        ),
        cardColor: Colors.white.withOpacity(0.95),
        dividerColor: Color(0xFFE3F2FD),
        textTheme: TextTheme(
          bodyLarge: TextStyle(color: Color(0xFF1565C0)),
          bodyMedium: TextStyle(color: Color(0xFF757575)),
        ),
        colorScheme: ColorScheme.light(
          primary: Color(0xFF2196F3),
          secondary: Color(0xFF64B5F6),
          surface: Colors.white,
          onSurface: Color(0xFF1565C0),
        ).copyWith(background: Color(0xFFFAFBFF)),
      ),
      debugShowCheckedModeBanner: false,
      home: AuthChecker(),
    );
  }
}

// Check if user is logged in and restore previous page
class AuthChecker extends StatefulWidget {
  @override
  _AuthCheckerState createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final authService = AuthService();
    final isLoggedIn = await authService.isLoggedIn();
    
    if (isLoggedIn) {
      // User is logged in, navigate to MainNavigation
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MainNavigation()),
      );
    } else {
      // User is not logged in, show welcome screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => WelcomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show a loading screen while checking auth status
    return Scaffold(
      backgroundColor: Color(0xFFFAFBFF),
      body: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2196F3)),
        ),
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({Key? key}) : super(key: key);

  @override
  _MainNavigationState createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  // ✅ GlobalKey to control drawer reliably
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _selectedIndex = 0;

  final List<Widget> _screens = [
    DashboardScreen(),
    SmartUsagePlannerScreen(),
    SmartSolarTipsScreen(),
    EducationalInsightsScreen(),
    SolarEfficiencyPredictorScreen(),
    ForecastScreen(),
  ];

  final List<BottomNavigationBarItem> _navItems = [
    BottomNavigationBarItem(
      icon: Icon(Icons.dashboard_outlined, size: 24),
      activeIcon: Icon(Icons.dashboard, size: 24, color: Color(0xFF2196F3)),
      label: 'Dashboard',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.calendar_today_outlined, size: 24),
      activeIcon: Icon(Icons.calendar_today, size: 24, color: Color(0xFF2196F3)),
      label: 'Planner',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.lightbulb_outline, size: 24),
      activeIcon: Icon(Icons.lightbulb, size: 24, color: Color(0xFF2196F3)),
      label: 'Tips',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.school_outlined, size: 24),
      activeIcon: Icon(Icons.school, size: 24, color: Color(0xFF2196F3)),
      label: 'Learn',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.analytics_outlined, size: 24),
      activeIcon: Icon(Icons.analytics, size: 24, color: Color(0xFF2196F3)),
      label: 'Predictor',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.wb_sunny_outlined, size: 24),
      activeIcon: Icon(Icons.wb_sunny, size: 24, color: Color(0xFF2196F3)),
      label: 'Forecast',
    ),
  ];

  void _onItemTapped(int index) async {
    setState(() {
      _selectedIndex = index;
    });
    // Save the current page index
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('selectedPageIndex', index);
  }

  // 🔑 Weather API Key from environment
  String get _weatherApiKey => dotenv.env['WEATHER_API_KEY'] ?? '';
  final String _city = "Davao";
  final String _countryCode = "PH";

  // 📩 Notifications State
  List<Map<String, dynamic>> _notifications = [];
  int _unreadCount = 0;
  bool _isLoadingWeather = false;
  String? _weatherError;

  // 🕒 Format "time ago"
  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes == 1) return '1 min ago';
    if (difference.inMinutes < 60) return '${difference.inMinutes} min ago';
    if (difference.inHours == 1) return '1 hr ago';
    if (difference.inHours < 24) return '${difference.inHours} hrs ago';
    if (difference.inDays == 1) return '1 day ago';
    return '${difference.inDays} days ago';
  }

  // 🌦️ Fetch weather and generate smart notification
  Future<void> _fetchWeatherAndGenerateNotification() async {
    setState(() {
      _isLoadingWeather = true;
      _weatherError = null;
    });

    try {
      final response = await http.get(
        Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?q=$_city,$_countryCode&appid=$_weatherApiKey&units=metric',
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to load weather');
      }

      final data = jsonDecode(response.body);
      final main = data['weather'][0]['main'];
      final description = data['weather'][0]['description'];

      String title, subtitle;
      IconData icon;
      Color color;
      DateTime now = DateTime.now();

      if (main == 'Rain' || main == 'Drizzle' || main == 'Thunderstorm') {
        title = '🌧️ Rainy Weather Detected';
        subtitle = 'Cloudy skies — solar output reduced';
        icon = Icons.cloud;
        color = Color(0xFF64B5F6);
      } else if (main == 'Clear') {
        title = '🌞 HIGH ENERGY OUTPUT TODAY';
        subtitle = 'Sunny all day! Peak production expected';
        icon = Icons.wb_sunny;
        color = Color(0xFF42A5F5);
      } else if (main == 'Clouds') {
        title = '⛅ Partly Cloudy';
        subtitle = 'Moderate solar output expected';
        icon = Icons.cloud;
        color = Color(0xFF90CAF9);
      } else {
        title = '🌤️ $main Weather';
        subtitle = description[0].toUpperCase() + description.substring(1);
        icon = Icons.wb_sunny;
        color = Color(0xFF2196F3);
      }

      // ✅ Add new notification to top of list
      final newNotification = {
        'title': title,
        'subtitle': subtitle,
        'icon': icon,
        'color': color,
        'timestamp': now,
        'read': false,
      };

      setState(() {
        _notifications.insert(0, newNotification); // Add to top
        _unreadCount++;
        _isLoadingWeather = false;
      });

    } catch (e) {
      setState(() {
        _weatherError = "Failed to fetch weather: $e";
        _isLoadingWeather = false;
      });
    }
  }

  // ✅ Mark all as read when drawer opens
  void _markAllAsRead() {
    setState(() {
      for (var notif in _notifications) {
        notif['read'] = true;
      }
      _unreadCount = 0;
    });
  }

  // 🧩 Hardcoded static notifications (always there)
  List<Map<String, dynamic>> get _staticNotifications => [
    {
      'title': 'Peak Energy Production',
      'subtitle': 'Your panels are producing 3.8 kW right now',
      'icon': Icons.wb_sunny,
      'color': Color(0xFF42A5F5),
      'timestamp': DateTime.now().subtract(Duration(hours: 1)),
      'read': false,
    },
    {
      'title': 'Energy Milestone Reached',
      'subtitle': 'You have generated 150 kWh this month!',
      'icon': Icons.emoji_events,
      'color': Color(0xFF64B5F6),
      'timestamp': DateTime.now().subtract(Duration(hours: 3)),
      'read': false,
    },
    {
      'title': 'Optimal Solar Hours',
      'subtitle': 'Best time to run appliances: 10 AM - 2 PM',
      'icon': Icons.schedule,
      'color': Color(0xFF2196F3),
      'timestamp': DateTime.now().subtract(Duration(hours: 6)),
      'read': true,
    },
    {
      'title': 'Weekly Report Ready',
      'subtitle': 'Generated 42.5 kWh this week (+12%)',
      'icon': Icons.assessment,
      'color': Color(0xFF1976D2),
      'timestamp': DateTime.now().subtract(Duration(days: 1)),
      'read': true,
    },
    {
      'title': 'Rain Expected Tomorrow',
      'subtitle': 'Reduced solar output likely',
      'icon': Icons.cloud,
      'color': Color(0xFF90CAF9),
      'timestamp': DateTime.now().subtract(Duration(days: 1)),
      'read': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    // Load static notifications on start
    _notifications = List.from(_staticNotifications);
    _unreadCount = _notifications.where((n) => !n['read']).length;
    // Restore the saved page index
    _loadSavedPageIndex();
  }

  // Load the saved page index from SharedPreferences
  Future<void> _loadSavedPageIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIndex = prefs.getInt('selectedPageIndex') ?? 0;
    setState(() {
      _selectedIndex = savedIndex;
    });
  }

  // ✅ Navigate to Settings Screen
  void _openSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SettingsScreen()),
    );
  }

  // 🚪 Handle Logout
  void _handleLogout(BuildContext context) async {
    // Show confirmation dialog
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout', style: TextStyle(color: Colors.black)),
        content: Text('Are you sure you want to logout?', style: TextStyle(color: Colors.black)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: Colors.black)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF2196F3),
            ),
            child: Text('Logout', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      try {
        // Sign out from Supabase
        final authService = AuthService();
        await authService.signOut();
        
        // Navigate to Welcome Screen and remove all previous routes
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => WelcomeScreen()),
          (route) => false,
        );
      } catch (e) {
        // Show error if logout fails
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error logging out: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Style status bar
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      key: _scaffoldKey, // ✅ GlobalKey for drawer
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF1565C0),
        elevation: 0,
        leading: Padding(
          padding: EdgeInsets.only(left: 8.0), // Add small padding for visual comfort
          child: Image.asset(
            'assets/images/logo.png',
            width: 52, // ✅ Slightly larger than before — not too small
            height: 52,
            fit: BoxFit.contain,
          ),
        ),
        actions: [
          // 🔔 Notification Icon — ✅ FIXED WITH GLOBALKEY
          Stack(
            children: [
              IconButton(
                icon: Icon(
                  Icons.notifications_outlined,
                  color: Colors.grey[600],
                  size: 26,
                ),
                onPressed: () async {
                  await _fetchWeatherAndGenerateNotification();

                  // ✅ Use GlobalKey to open drawer — 100% reliable
                  if (_scaffoldKey.currentState != null &&
                      _scaffoldKey.currentState!.hasDrawer) {
                    _scaffoldKey.currentState!.openDrawer();
                  }

                  _markAllAsRead(); // Mark as read after opening
                },
                splashRadius: 24,
                splashColor: Color(0xFF2196F3).withOpacity(0.3),
                highlightColor: Color(0xFF64B5F6).withOpacity(0.2),
              ),
              // 🔴 Unread badge
              if (_unreadCount > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: BoxConstraints(
                      minWidth: 12,
                      minHeight: 12,
                    ),
                    child: Text(
                      _unreadCount > 9 ? '9+' : '$_unreadCount',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(width: 8),
          // 👤 Profile Icon with Menu
          PopupMenuButton<String>(
            icon: Icon(
              Icons.account_circle_outlined,
              color: Colors.grey[600],
              size: 30,
            ),
            offset: Offset(0, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            splashRadius: 24,
            onSelected: (value) {
              if (value == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProfileScreen()),
                );
              } else if (value == 'settings') {
                _openSettings(context);
              } else if (value == 'logout') {
                _handleLogout(context);
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person_outline, color: Color(0xFF2196F3), size: 20),
                    SizedBox(width: 12),
                    Text('View Profile'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings_outlined, color: Color(0xFF42A5F5), size: 20),
                    SizedBox(width: 12),
                    Text('Open Settings'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout_rounded, color: Color(0xFF64B5F6), size: 20),
                    SizedBox(width: 12),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(width: 12), // Add right padding for visual balance
        ],
      ),
      drawer: Drawer(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFF8FAFC),
                Color(0xFFE3F2FD),
                Color(0xFFBBDEFB).withOpacity(0.5),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Enhanced Modern Header
                Container(
                  margin: EdgeInsets.all(16),
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF2196F3),
                        Color(0xFF1976D2),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF2196F3).withOpacity(0.3),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          Icons.notifications_active_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notifications',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                            SizedBox(height: 4),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${_unreadCount} new',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_unreadCount > 0)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: _markAllAsRead,
                              borderRadius: BorderRadius.circular(10),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.done_all,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Clear',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Loading/Error State
                if (_isLoadingWeather)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2196F3)),
                            ),
                          ),
                          SizedBox(width: 16),
                          Text(
                            'Loading weather data...',
                            style: TextStyle(
                              color: Color(0xFF1565C0),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_weatherError != null)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Color(0xFFEF5350).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: Color(0xFFEF5350), size: 24),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _weatherError!,
                              style: TextStyle(
                                color: Color(0xFFC62828),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Notifications List
                Expanded(
                  child: _notifications.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.7),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.notifications_off_outlined,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No notifications yet',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Check back later for updates',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: _notifications.length,
                          itemBuilder: (context, index) {
                            final notif = _notifications[index];
                            final isUnread = !notif['read'];
                            
                            return Container(
                              margin: EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isUnread 
                                      ? Color(0xFF2196F3).withOpacity(0.3)
                                      : Colors.grey[200]!,
                                  width: isUnread ? 1.5 : 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: isUnread
                                        ? Color(0xFF2196F3).withOpacity(0.1)
                                        : Colors.black.withOpacity(0.03),
                                    blurRadius: isUnread ? 12 : 6,
                                    offset: Offset(0, isUnread ? 4 : 2),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      notif['read'] = true;
                                      _unreadCount = _notifications.where((n) => !n['read']).length;
                                    });
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Row(
                                          children: [
                                            Icon(Icons.check_circle, color: Colors.white, size: 20),
                                            SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                'Opened: ${notif["title"]}',
                                                style: TextStyle(fontWeight: FontWeight.w500),
                                              ),
                                            ),
                                          ],
                                        ),
                                        backgroundColor: Color(0xFF2196F3),
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        margin: EdgeInsets.all(16),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(16),
                                  child: Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            gradient: isUnread
                                                ? LinearGradient(
                                                    colors: [
                                                      notif['color'],
                                                      notif['color'].withOpacity(0.7),
                                                    ],
                                                    begin: Alignment.topLeft,
                                                    end: Alignment.bottomRight,
                                                  )
                                                : null,
                                            color: isUnread ? null : Colors.grey[300],
                                            borderRadius: BorderRadius.circular(14),
                                            boxShadow: isUnread
                                                ? [
                                                    BoxShadow(
                                                      color: notif['color'].withOpacity(0.3),
                                                      blurRadius: 8,
                                                      offset: Offset(0, 4),
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                          child: Icon(
                                            notif['icon'],
                                            color: isUnread ? Colors.white : Colors.grey[500],
                                            size: 24,
                                          ),
                                        ),
                                        SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      notif['title'],
                                                      style: TextStyle(
                                                        fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                                                        color: isUnread ? Color(0xFF1A1A1A) : Color(0xFF424242),
                                                        fontSize: 15,
                                                        letterSpacing: 0.2,
                                                      ),
                                                    ),
                                                  ),
                                                  if (isUnread)
                                                    Container(
                                                      width: 8,
                                                      height: 8,
                                                      decoration: BoxDecoration(
                                                        gradient: LinearGradient(
                                                          colors: [
                                                            Color(0xFF2196F3),
                                                            Color(0xFF1976D2),
                                                          ],
                                                        ),
                                                        shape: BoxShape.circle,
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Color(0xFF2196F3).withOpacity(0.5),
                                                            blurRadius: 4,
                                                            spreadRadius: 1,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              SizedBox(height: 6),
                                              Text(
                                                notif['subtitle'],
                                                style: TextStyle(
                                                  color: Color(0xFF616161),
                                                  fontSize: 13,
                                                  height: 1.4,
                                                ),
                                              ),
                                              SizedBox(height: 8),
                                              Container(
                                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: isUnread
                                                      ? Color(0xFF2196F3).withOpacity(0.1)
                                                      : Colors.grey[100],
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons.access_time_rounded,
                                                      size: 12,
                                                      color: isUnread ? Color(0xFF2196F3) : Colors.grey[600],
                                                    ),
                                                    SizedBox(width: 4),
                                                    Text(
                                                      _formatTimeAgo(notif['timestamp']),
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color: isUnread ? Color(0xFF2196F3) : Colors.grey[600],
                                                        fontWeight: FontWeight.w600,
                                                      ),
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
                              ),
                            );
                          },
                        ),
                ),

                // Enhanced Footer Settings Button
                Container(
                  margin: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        _openSettings(context);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF2196F3),
                                    Color(0xFF1976D2),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0xFF2196F3).withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.settings_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                'Notification Settings',
                                style: TextStyle(
                                  color: Color(0xFF1565C0),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Color(0xFF2196F3),
                              size: 16,
                            ),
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
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: _screens,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            items: _navItems,
            backgroundColor: Colors.white,
            selectedItemColor: Color(0xFF2196F3),
            unselectedItemColor: Colors.grey[600],
            selectedLabelStyle: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
            unselectedLabelStyle: TextStyle(fontSize: 10),
            iconSize: 24,
          ),
        ),
      ),
    );
  }
}

// ✅ SETTINGS SCREEN — Fully Featured, with WHITE AppBar
class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedLanguage = 'English';
  bool _dailySummary = true;
  bool _peakHours = true;
  bool _lowProduction = true;
  bool _weeklyReport = true;
  String _forecastSource = 'OpenWeatherMap';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedLanguage = prefs.getString('language') ?? 'English';
      _dailySummary = prefs.getBool('dailySummary') ?? true;
      _peakHours = prefs.getBool('peakHours') ?? true;
      _lowProduction = prefs.getBool('lowProduction') ?? true;
      _weeklyReport = prefs.getBool('weeklyReport') ?? true;
      _forecastSource = prefs.getString('forecastSource') ?? 'OpenWeatherMap';
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      prefs.setBool(key, value);
    } else if (value is String) {
      prefs.setString(key, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFAFBFF),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              Color(0xFFE3F2FD),
              Color(0xFFFAFBFF),
            ],
            stops: [0.0, 0.3, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Modern Header
              Padding(
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.arrow_back_ios, color: Color(0xFF1565C0), size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    SizedBox(width: 16),
                    Text(
                      'Settings',
                      style: TextStyle(
                        color: Color(0xFF1565C0),
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Settings Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 8),

                      // Language Card
                      Container(
                        margin: EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          leading: Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Color(0xFF3B82F6).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.language, color: Color(0xFF3B82F6), size: 24),
                          ),
                          title: Text(
                            'Language',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(
                            _selectedLanguage,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                          trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              backgroundColor: Colors.transparent,
                              builder: (context) {
                                return Container(
                                  padding: EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(24),
                                      topRight: Radius.circular(24),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      ),
                                      SizedBox(height: 20),
                                      Text(
                                        'Select Language',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 20),
                                      ListTile(
                                        leading: Icon(Icons.language, color: Color(0xFF3B82F6)),
                                        title: Text('English'),
                                        trailing: _selectedLanguage == 'English'
                                            ? Icon(Icons.check_circle, color: Color(0xFF3B82F6))
                                            : null,
                                        onTap: () {
                                          setState(() => _selectedLanguage = 'English');
                                          _saveSetting('language', 'English');
                                          Navigator.pop(context);
                                        },
                                      ),
                                      ListTile(
                                        leading: Icon(Icons.language, color: Color(0xFF3B82F6)),
                                        title: Text('Filipino'),
                                        trailing: _selectedLanguage == 'Filipino'
                                            ? Icon(Icons.check_circle, color: Color(0xFF3B82F6))
                                            : null,
                                        onTap: () {
                                          setState(() => _selectedLanguage = 'Filipino');
                                          _saveSetting('language', 'Filipino');
                                          Navigator.pop(context);
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),

                      // Notifications Section Header
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                        child: Text(
                          'Notifications',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),

                      // Notifications Card
                      Container(
                        margin: EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _buildModernSwitch(
                              icon: Icons.today,
                              iconColor: Color(0xFFFFA500),
                              title: 'Daily Summary Alert',
                              subtitle: 'You generated 4.5 kWh today!',
                              value: _dailySummary,
                              onChanged: (value) {
                                setState(() => _dailySummary = value);
                                _saveSetting('dailySummary', value);
                              },
                              isFirst: true,
                            ),
                            Divider(height: 1, color: Colors.grey[200]),
                            _buildModernSwitch(
                              icon: Icons.wb_sunny,
                              iconColor: Color(0xFFF59E0B),
                              title: 'Peak Hours Reminder',
                              subtitle: 'Solar output is high right now',
                              value: _peakHours,
                              onChanged: (value) {
                                setState(() => _peakHours = value);
                                _saveSetting('peakHours', value);
                              },
                            ),
                            Divider(height: 1, color: Colors.grey[200]),
                            _buildModernSwitch(
                              icon: Icons.battery_alert,
                              iconColor: Color(0xFFEF4444),
                              title: 'Low Production Alert',
                              subtitle: 'Solar output is unusually low',
                              value: _lowProduction,
                              onChanged: (value) {
                                setState(() => _lowProduction = value);
                                _saveSetting('lowProduction', value);
                              },
                            ),
                            Divider(height: 1, color: Colors.grey[200]),
                            _buildModernSwitch(
                              icon: Icons.assessment,
                              iconColor: Color(0xFF8B5CF6),
                              title: 'Weekly Report',
                              subtitle: 'Summary every Sunday evening',
                              value: _weeklyReport,
                              onChanged: (value) {
                                setState(() => _weeklyReport = value);
                                _saveSetting('weeklyReport', value);
                              },
                              isLast: true,
                            ),
                          ],
                        ),
                      ),

                      // General Section Header
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                        child: Text(
                          'General',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),

                      // Forecast Source Card
                      Container(
                        margin: EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          leading: Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Color(0xFF3B82F6).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.cloud, color: Color(0xFF3B82F6), size: 24),
                          ),
                          title: Text(
                            'Forecast Source',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(
                            _forecastSource,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                          trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              backgroundColor: Colors.transparent,
                              builder: (context) {
                                return Container(
                                  padding: EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(24),
                                      topRight: Radius.circular(24),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      ),
                                      SizedBox(height: 20),
                                      Text(
                                        'Select Forecast Source',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 20),
                                      ListTile(
                                        leading: Icon(Icons.cloud, color: Color(0xFF3B82F6)),
                                        title: Text('OpenWeatherMap'),
                                        trailing: _forecastSource == 'OpenWeatherMap'
                                            ? Icon(Icons.check_circle, color: Color(0xFF3B82F6))
                                            : null,
                                        onTap: () {
                                          setState(() => _forecastSource = 'OpenWeatherMap');
                                          _saveSetting('forecastSource', 'OpenWeatherMap');
                                          Navigator.pop(context);
                                        },
                                      ),
                                      ListTile(
                                        leading: Icon(Icons.cloud, color: Color(0xFF3B82F6)),
                                        title: Text('WeatherAPI'),
                                        trailing: _forecastSource == 'WeatherAPI'
                                            ? Icon(Icons.check_circle, color: Color(0xFF3B82F6))
                                            : null,
                                        onTap: () {
                                          setState(() => _forecastSource = 'WeatherAPI');
                                          _saveSetting('forecastSource', 'WeatherAPI');
                                          Navigator.pop(context);
                                        },
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),

                      // Support Section Header
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                        child: Text(
                          'Support',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),

                      // Feedback Card
                      Container(
                        margin: EdgeInsets.only(bottom: 32),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          leading: Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Color(0xFF10B981).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.feedback, color: Color(0xFF10B981), size: 24),
                          ),
                          title: Text(
                            'Feedback & Support',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(
                            'Contact us or report an issue',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                          trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                title: Row(
                                  children: [
                                    Icon(Icons.support_agent, color: Color(0xFF10B981)),
                                    SizedBox(width: 12),
                                    Text('Contact Support'),
                                  ],
                                ),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.email, size: 18, color: Colors.grey[600]),
                                        SizedBox(width: 8),
                                        Text(
                                          'support@solarbuddy.ph',
                                          style: TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Icon(Icons.phone, size: 18, color: Colors.grey[600]),
                                        SizedBox(width: 8),
                                        Text(
                                          '+63 912 345 6789',
                                          style: TextStyle(fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(
                                      'Close',
                                      style: TextStyle(color: Color(0xFF10B981)),
                                    ),
                                  ),
                                ],
                              ),
                            );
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
    );
  }

  Widget _buildModernSwitch({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: iconColor,
          ),
        ],
      ),
    );
  }
}

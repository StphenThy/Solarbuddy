
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

class HourlyForecastScreen extends StatefulWidget {
  final Map<String, dynamic> day;
  final List<dynamic> dailyForecast;
  final int currentIndex;

  const HourlyForecastScreen({
    Key? key,
    required this.day,
    required this.dailyForecast,
    required this.currentIndex,
  }) : super(key: key);

  @override
  _HourlyForecastScreenState createState() => _HourlyForecastScreenState();
}

class _HourlyForecastScreenState extends State<HourlyForecastScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.currentIndex);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // ✅ Set system UI only once, on dependency change
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final date = DateTime.parse(widget.day['date'] ?? DateTime.now().toIso8601String());
    final isToday = date.day == DateTime.now().day;
    
    return Scaffold(
      backgroundColor: Color(0xFF4A90E2),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF4A90E2), // Blue
              Color(0xFF50C9C3), // Teal
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            isToday ? 'Today' : DateFormat('EEEE').format(date),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            DateFormat('MMMM d, yyyy').format(date),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 48), // Balance the back button
                  ],
                ),
              ),

              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 8),

                      // Temperature Summary Card
                      Container(
                        padding: EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.25),
                              Colors.white.withOpacity(0.15),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                Text(
                                  'High',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 14,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "${widget.day['temp_max']?.round() ?? '--'}°",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 36,
                                    fontWeight: FontWeight.w300,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              height: 60,
                              width: 1,
                              color: Colors.white.withOpacity(0.3),
                            ),
                            Column(
                              children: [
                                Text(
                                  'Low',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 14,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "${widget.day['temp_min']?.round() ?? '--'}°",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 36,
                                    fontWeight: FontWeight.w300,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                              SizedBox(height: 24),

                      // Temperature Chart Section
                      Text(
                        'Temperature',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 12),

                      Container(
                        height: 220,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.2),
                              Colors.white.withOpacity(0.1),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final hourlyData = widget.day['hourly_data'] as List<dynamic>;
                            if (hourlyData.isEmpty) {
                              return Center(
                                child: Text(
                                  "No hourly data available",
                                  style: TextStyle(color: Colors.white.withOpacity(0.7)),
                                ),
                              );
                            }

                            final temps = hourlyData.map((item) => item['main']['temp'] as double).toList();
                            final maxTemp = temps.fold(double.negativeInfinity, (prev, element) => prev > element ? prev : element);
                            final minTemp = temps.fold(double.infinity, (prev, element) => prev < element ? prev : element);
                            final tempRange = maxTemp - minTemp;

                            return LineChart(
                              LineChartData(
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  horizontalInterval: 1,
                                  getDrawingHorizontalLine: (value) {
                                    return FlLine(
                                      color: Colors.white.withOpacity(0.1),
                                      strokeWidth: 1,
                                    );
                                  },
                                ),
                                titlesData: FlTitlesData(
                                  show: true,
                                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 35,
                                      getTitlesWidget: (value, meta) {
                                        final temp = minTemp + (value * tempRange);
                                        return Text(
                                          '${temp.toInt()}°',
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(0.7),
                                            fontSize: 11,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      interval: (hourlyData.length / 4).ceilToDouble(),
                                      getTitlesWidget: (value, meta) {
                                        if (value.toInt() >= hourlyData.length) return Text('');
                                        final dt = DateTime.parse(hourlyData[value.toInt()]['dt_txt']);
                                        return Padding(
                                          padding: EdgeInsets.only(top: 8),
                                          child: Text(
                                            DateFormat('ha').format(dt),
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(0.7),
                                              fontSize: 11,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                borderData: FlBorderData(show: false),
                                maxX: (hourlyData.length - 1).toDouble(),
                                maxY: 1.0,
                                minY: 0.0,
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: List.generate(
                                      hourlyData.length,
                                      (i) {
                                        final temp = temps[i];
                                        final normalized = tempRange > 0 ? (temp - minTemp) / tempRange : 0.5;
                                        return FlSpot(i.toDouble(), normalized);
                                      },
                                    ),
                                    isCurved: true,
                                    color: Colors.white,
                                    barWidth: 3,
                                    belowBarData: BarAreaData(
                                      show: true,
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.white.withOpacity(0.3),
                                          Colors.white.withOpacity(0.0),
                                        ],
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                      ),
                                    ),
                                    dotData: FlDotData(
                                      show: true,
                                      getDotPainter: (spot, percent, barData, index) {
                                        return FlDotCirclePainter(
                                          radius: 3,
                                          color: Colors.white,
                                          strokeWidth: 0,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: 24),

                      // Precipitation Section
                      Text(
                        'Precipitation',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Chance: ${calculateMaxPrecip(widget.day['hourly_data']).toInt()}%",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13,
                        ),
                      ),
                      SizedBox(height: 12),
                      
                      Container(
                        height: 200,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withOpacity(0.2),
                              Colors.white.withOpacity(0.1),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final hourlyData = widget.day['hourly_data'] as List<dynamic>;
                            if (hourlyData.isEmpty) {
                              return Center(
                                child: Text(
                                  "No precipitation data",
                                  style: TextStyle(color: Colors.white.withOpacity(0.7)),
                                ),
                              );
                            }

                            final maxPrecip = calculateMaxPrecip(hourlyData);
                            final barWidth = 12.0;

                            return BarChart(
                              BarChartData(
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  horizontalInterval: 25,
                                  getDrawingHorizontalLine: (value) {
                                    return FlLine(
                                      color: Colors.white.withOpacity(0.1),
                                      strokeWidth: 1,
                                    );
                                  },
                                ),
                                titlesData: FlTitlesData(
                                  show: true,
                                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 35,
                                      interval: 25,
                                      getTitlesWidget: (value, meta) {
                                        return Text(
                                          '${value.toInt()}%',
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(0.7),
                                            fontSize: 11,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                ),
                                borderData: FlBorderData(show: false),
                                alignment: BarChartAlignment.spaceAround,
                                maxY: 100,
                                barGroups: List.generate(
                                  hourlyData.length,
                                  (i) {
                                    final precip = hourlyData[i]['rain']?['3h'] ?? 0.0;
                                    final snow = hourlyData[i]['snow']?['3h'] ?? 0.0;
                                    final total = precip + snow;
                                    final percentage = maxPrecip > 0 ? (total / maxPrecip) * 100 : 0.0;
                                    return BarChartGroupData(
                                      x: i,
                                      barRods: [
                                        BarChartRodData(
                                          toY: percentage.clamp(0, 100),
                                          color: Colors.white.withOpacity(0.8),
                                          width: barWidth,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: 40),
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

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // ✅ SAFE: Uses .fold() — won't crash on empty lists
  double calculateMaxPrecip(List<dynamic> hourlyData) {
    return hourlyData.map((item) {
      final rain = item['rain']?['3h'] ?? 0.0;
      final snow = item['snow']?['3h'] ?? 0.0;
      return rain + snow;
    }).fold(0.0, (max, current) => current > max ? current : max);
  }

  double calculateTotalPrecipLast24(List<dynamic> hourlyData) {
    return hourlyData.take(8).map((item) {
      final rain = item['rain']?['3h'] ?? 0.0;
      final snow = item['snow']?['3h'] ?? 0.0;
      return rain + snow;
    }).fold(0.0, (sum, current) => sum + current);
  }

  double calculateTotalPrecipNext24(List<dynamic> hourlyData) {
    return hourlyData.skip(8).take(8).map((item) {
      final rain = item['rain']?['3h'] ?? 0.0;
      final snow = item['snow']?['3h'] ?? 0.0;
      return rain + snow;
    }).fold(0.0, (sum, current) => sum + current);
  }
}

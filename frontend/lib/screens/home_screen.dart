import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/weather_service.dart';
import '../services/auth_service.dart';
import '../services/event_service.dart';
import 'login_screen.dart';
import 'calendar_screen.dart';
import 'map_screen.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _weatherService = WeatherService();
  final _authService = AuthService();
  final _eventService = EventService();
  int _currentIndex = 0;
  Map<DateTime, Map<String, dynamic>> _weatherData = {};
  List<Map<String, dynamic>> _upcomingEvents = [];
  bool _isLoading = true;

  final double _lat = 7.1907;
  final double _lng = 125.4553;
  final String _location = 'Davao City';

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final startDate = DateTime.now();
      final endDate = DateTime.now().add(const Duration(days: 7));

      final weatherData = await _weatherService.getWeatherForRange(
        lat: _lat,
        lng: _lng,
        startDate: startDate,
        endDate: endDate,
      );

      final events = await _eventService.getEvents();

      if (mounted) {
        setState(() {
          // Normalize weather data dates
          _weatherData = {};
          weatherData.forEach((key, value) {
            final normalizedKey = DateTime(key.year, key.month, key.day);
            _weatherData[normalizedKey] = value;
          });
          _upcomingEvents = events;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load data: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF2B5876),
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF2B5876),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHomeView(),
          CalendarScreen(user: widget.user),
          MapScreen(user: widget.user),
          ChatScreen(user: widget.user),
          _buildProfileView(),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHomeView() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2B5876),
            Color(0xFF4E7A8C),
            Color(0xFF8FC998),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    _buildWeatherCard(),
                    const SizedBox(height: 24),
                    _buildHourlyForecast(),
                    const SizedBox(height: 24),
                    _buildActivitySafetyCards(),
                    const SizedBox(height: 24),
                    _buildUpcomingEvents(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.white, size: 24),
              const SizedBox(width: 8),
              Text(
                _location,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white, size: 28),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherCard() {
    final today = DateTime.now();
    final todayWeather = _weatherData[DateTime(today.year, today.month, today.day)];
    final temp = (todayWeather?['temperature'] ?? 24).round();
    final windSpeed = (todayWeather?['wind_speed'] ?? 10).round();
    final humidity = (todayWeather?['humidity'] ?? 60).round();
    final condition = todayWeather?['condition'] ?? 'Partly Cloudy';
    final status = _getWeatherStatus(temp, windSpeed, humidity);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: -15,
                      right: -40,
                      child: Icon(Icons.wb_sunny, color: Colors.yellow.shade600, size: 60),
                    ),
                    const Icon(Icons.cloud, color: Colors.white, size: 90),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '$temp°C | $condition',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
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

  IconData _getWeatherIconForHourly(int temp, int precipitation, int windSpeed) {
    if (precipitation > 70) return Icons.thunderstorm;
    if (precipitation > 50) return Icons.umbrella;
    if (precipitation > 30) return Icons.grain;
    if (windSpeed > 30) return Icons.air;
    if (temp > 32) return Icons.wb_sunny;
    if (temp > 28) return Icons.wb_sunny_outlined;
    if (temp < 15) return Icons.ac_unit;
    if (temp < 20) return Icons.cloud;
    return Icons.wb_cloudy;
  }

  String _getWeatherDescription(int temp, int precipitation, int windSpeed) {
    if (precipitation > 70) return 'Stormy';
    if (precipitation > 50) return 'Rainy';
    if (precipitation > 30) return 'Drizzle';
    if (windSpeed > 30) return 'Windy';
    if (temp > 32) return 'Hot';
    if (temp > 28) return 'Sunny';
    if (temp < 15) return 'Cold';
    if (temp < 20) return 'Cool';
    return 'Cloudy';
  }

  String _getWeatherStatus(int temp, int windSpeed, int humidity) {
    if (temp > 35) return '🔥 Very Hot';
    if (temp > 30) return '☀️ Hot';
    if (temp < 10) return '🥶 Very Cold';
    if (temp < 15) return '❄️ Cold';
    if (windSpeed > 30) return '💨 Very Windy';
    if (windSpeed > 20) return '🌬️ Windy';
    if (humidity > 80 || humidity < 30) return '😰 Very Uncomfortable';
    if (temp >= 20 && temp <= 28) return '😊 Comfortable';
    return '🌤️ Moderate';
  }

  Widget _buildHourlyForecast() {
    final today = DateTime.now();
    final List<Map<String, dynamic>> hourlyData = [];

    for (int i = 0; i < 24; i += 3) {
      final hour = (today.hour + i) % 24;
      final dayOffset = (today.hour + i) ~/ 24;
      final date = DateTime(today.year, today.month, today.day + dayOffset);
      final normalizedDate = DateTime(date.year, date.month, date.day);
      final weather = _weatherData[normalizedDate];

      final temp = (weather?['temperature'] ?? 25).round();
      final precipitation = (weather?['precipitation_probability'] ?? 0).round();
      final windSpeed = (weather?['wind_speed'] ?? 10).round();

      hourlyData.add({
        'hour': i == 0 ? 'Now' : '${hour.toString().padLeft(2, '0')}:00',
        'temp': temp,
        'icon': _getWeatherIconForHourly(temp, precipitation, windSpeed),
        'description': _getWeatherDescription(temp, precipitation, windSpeed),
      });
    }

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: hourlyData.length,
        itemBuilder: (context, index) {
          final data = hourlyData[index];
          final isSelected = index == 0;

          return Container(
            width: 75,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF4A90A4) : Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  data['hour'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Icon(
                  data['icon'],
                  color: Colors.white,
                  size: 28,
                ),
                const SizedBox(height: 4),
                Text(
                  '${data['temp']}°',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  data['description'],
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  bool _isActivitySafe(String activity, int temp, int precipitation, int windSpeed) {
    switch (activity) {
      case 'Running':
        return temp >= 15 && temp <= 32 && precipitation < 40 && windSpeed < 25;
      case 'Cycling':
        return temp >= 10 && temp <= 35 && precipitation < 30 && windSpeed < 30;
      case 'Hiking':
        return temp >= 10 && temp <= 30 && precipitation < 50 && windSpeed < 35;
      case 'Gardening':
        return temp >= 15 && temp <= 35 && precipitation < 60;
      case 'Swimming':
        return temp >= 24 && precipitation < 40;
      case 'Camping':
        return temp >= 10 && temp <= 30 && precipitation < 30 && windSpeed < 30;
      default:
        return true;
    }
  }

  Widget _buildActivitySafetyCards() {
    final today = DateTime.now();
    final todayWeather = _weatherData[DateTime(today.year, today.month, today.day)];
    final temp = (todayWeather?['temperature'] ?? 24).round();
    final precipitation = (todayWeather?['precipitation_probability'] ?? 0).round();
    final windSpeed = (todayWeather?['wind_speed'] ?? 10).round();

    final activities = [
      {'name': 'Running', 'icon': Icons.directions_run},
      {'name': 'Cycling', 'icon': Icons.directions_bike},
      {'name': 'Hiking', 'icon': Icons.hiking},
      {'name': 'Gardening', 'icon': Icons.yard},
      {'name': 'Swimming', 'icon': Icons.pool},
      {'name': 'Camping', 'icon': Icons.cabin},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Activity Safety',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 138,
          child: PageView.builder(
            controller: PageController(viewportFraction: 0.88),
            itemCount: activities.length,
            itemBuilder: (context, index) {
              final activity = activities[index];
              final isSafe = _isActivitySafe(
                activity['name'] as String,
                temp,
                precipitation,
                windSpeed,
              );

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSafe
                      ? Colors.green.withOpacity(0.2)
                      : Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSafe
                        ? Colors.green.withOpacity(0.5)
                        : Colors.red.withOpacity(0.5),
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      activity['icon'] as IconData,
                      color: Colors.white,
                      size: 38,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      activity['name'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isSafe
                            ? Colors.green.withOpacity(0.3)
                            : Colors.red.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSafe ? Icons.check_circle : Icons.cancel,
                            color: isSafe ? Colors.greenAccent : Colors.redAccent,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isSafe ? 'Safe' : 'Unsafe',
                            style: TextStyle(
                              color: isSafe ? Colors.greenAccent : Colors.redAccent,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingEvents() {
    final nextEvent = _upcomingEvents.isNotEmpty ? _upcomingEvents.first : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: _buildEventCard(nextEvent)),
          const SizedBox(width: 16),
          _buildAddEventButton(),
        ],
      ),
    );
  }

  Widget _buildEventCard(Map<String, dynamic>? event) {
    final isSample = event == null;
    final title = isSample ? 'Mt. Dinor Hike' : (event['title'] ?? 'Event');
    final date = isSample ? DateTime.now().add(const Duration(days: 10)) : (event['final_date'] != null ? DateTime.tryParse(event['final_date']) : null);
    final daysToGo = date != null ? date.difference(DateTime.now()).inDays.clamp(0, 99) : 10;

    // Get weather for event date
    final eventWeather = date != null ? _weatherData[DateTime(date.year, date.month, date.day)] : null;
    final temp = eventWeather != null ? (eventWeather['temperature'] ?? 24).round() : 27;
    final windSpeed = eventWeather != null ? (eventWeather['wind_speed'] ?? 10).round() : 10;
    final humidity = eventWeather != null ? (eventWeather['humidity'] ?? 60).round() : 60;
    final weatherStatus = _getWeatherStatus(temp, windSpeed, humidity);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF66FFB2),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _buildEventInfoColumn(daysToGo.toString(), 'days to go'),
                          ),
                          Expanded(
                            child: _buildEventInfoColumnWithIcon(Icons.thermostat, '$temp°C', 'temp'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          weatherStatus,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.more_vert, color: Colors.white, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEventInfoColumn(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 10)),
      ],
    );
  }

  Widget _buildEventInfoColumnWithIcon(IconData icon, String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 2),
            Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 10)),
      ],
    );
  }

  Widget _buildAddEventButton() {
    return GestureDetector(
      onTap: () {
        // Navigate to Calendar tab (index 1)
        setState(() => _currentIndex = 1);
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 30),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('add event', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 11)),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    try {
      await _authService.logout();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildProfileView() {
    final name = widget.user['name'] ?? 'User';
    final email = widget.user['email'] ?? 'No email';

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2B5876),
            Color(0xFF4E7A8C),
            Color(0xFF8FC998),
          ],
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 40),
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : 'U',
                style: const TextStyle(fontSize: 40, color: Colors.white),
              ),
            ),
            const SizedBox(height: 16),
            Center(child: Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white))),
            const SizedBox(height: 4),
            Center(child: Text(email, style: const TextStyle(color: Colors.white70, fontSize: 16))),
            const SizedBox(height: 32),
            _buildProfileCard(
              leading: const Icon(Icons.settings_outlined, color: Colors.white),
              title: const Text('Settings', style: TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white70),
              onTap: () {},
            ),
            const SizedBox(height: 8),
            _buildProfileCard(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
              onTap: _handleLogout,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard({required Widget leading, required Widget title, Widget? trailing, VoidCallback? onTap}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: ListTile(
            leading: leading,
            title: title,
            trailing: trailing,
            onTap: onTap,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: const BorderRadius.all(Radius.circular(24)),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(Icons.home_filled, Icons.home_outlined, 0),
                _buildNavItem(Icons.calendar_today, Icons.calendar_today_outlined, 1),
                _buildNavItem(Icons.map, Icons.map_outlined, 2),
                _buildNavItem(Icons.chat_bubble, Icons.chat_bubble_outline, 3),
                _buildNavItem(Icons.person, Icons.person_outline, 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData activeIcon, IconData inactiveIcon, int index) {
    final isSelected = _currentIndex == index;
    return IconButton(
      onPressed: () => setState(() => _currentIndex = index),
      icon: Icon(
        isSelected ? activeIcon : inactiveIcon,
        size: 28,
        color: Colors.white,
      ),
      splashRadius: 25,
    );
  }
}

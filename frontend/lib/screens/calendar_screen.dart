import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/event_service.dart';
import '../services/weather_service.dart';
import '../widgets/weather_calendar_widget.dart';

class CalendarScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const CalendarScreen({super.key, required this.user});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final _eventService = EventService();
  final _weatherService = WeatherService();
  List<Map<String, dynamic>> _events = [];
  Map<DateTime, Map<String, dynamic>> _weatherData = {};
  List<Map<String, dynamic>> _aiSuggestions = [];
  bool _isLoadingEvents = false;
  bool _isLoadingWeather = false;
  DateTime? _selectedDate;

  double _lat = 7.1907;
  double _lng = 125.4553;
  String _location = 'Davao City';

  @override
  void initState() {
    super.initState();
    _loadEvents();
    _loadWeatherData();
  }

  Future<void> _loadEvents() async {
    setState(() => _isLoadingEvents = true);
    try {
      final events = await _eventService.getEvents();
      if (mounted) {
        setState(() {
          _events = events;
          _isLoadingEvents = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingEvents = false);
      }
    }
  }

  Future<void> _loadWeatherData() async {
    setState(() => _isLoadingWeather = true);
    try {
      final startDate = DateTime.now();
      final endDate = DateTime.now().add(const Duration(days: 30));

      final weatherData = await _weatherService.getWeatherForRange(
        lat: _lat,
        lng: _lng,
        startDate: startDate,
        endDate: endDate,
      );

      if (mounted) {
        setState(() {
          _weatherData = weatherData;
          _isLoadingWeather = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingWeather = false);
      }
    }
  }

  Future<void> _joinEvent(String eventUuid) async {
    try {
      await _eventService.joinEvent(eventUuid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Successfully joined event!'),
            backgroundColor: Colors.green,
          ),
        );
        _loadEvents();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to join event: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _calculateSafetyLevel(Map<String, dynamic> weather, String activityType) {
    final temp = weather['temperature'] ?? 25;
    final rain = weather['precipitation_probability'] ?? 0;
    final wind = weather['wind_speed'] ?? 0;

    if (activityType == 'outdoor') {
      if (rain > 60 || wind > 30) return 'Unsafe';
      if (rain > 30 || wind > 20 || temp > 35 || temp < 15) return 'Moderate';
      return 'Safe';
    } else {
      if (rain > 80) return 'Moderate';
      return 'Safe';
    }
  }

  Color _getSafetyColor(String level) {
    switch (level) {
      case 'Safe':
        return Colors.green;
      case 'Moderate':
        return Colors.orange;
      case 'Unsafe':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showCreateEventDialog() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final locationController = TextEditingController(text: _location);
    DateTime? selectedDate;
    TimeOfDay? startTime;
    TimeOfDay? endTime;
    String activityType = 'outdoor';
    String safetyLevel = '';
    bool showSuggestions = false;
    List<Map<String, dynamic>> availableUsers = [];
    List<int> selectedUserIds = [];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Create Event'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: activityType,
                  decoration: const InputDecoration(
                    labelText: 'Activity Type',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'outdoor', child: Text('Outdoor')),
                    DropdownMenuItem(value: 'indoor', child: Text('Indoor')),
                    DropdownMenuItem(value: 'sports', child: Text('Sports')),
                    DropdownMenuItem(value: 'social', child: Text('Social')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => activityType = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: locationController,
                  decoration: InputDecoration(
                    labelText: 'Location',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.my_location),
                      onPressed: () {
                        locationController.text = _location;
                      },
                    ),
                  ),
                  onChanged: (value) {
                    _location = value;
                  },
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: dialogContext,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setDialogState(() {
                        selectedDate = date;
                        final weather = _weatherData[DateTime(date.year, date.month, date.day)];
                        if (weather != null) {
                          safetyLevel = _calculateSafetyLevel(weather, activityType);
                        }
                      });
                    }
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    selectedDate != null
                        ? DateFormat('MMM dd, yyyy').format(selectedDate!)
                        : 'Select Date',
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
                if (safetyLevel.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getSafetyColor(safetyLevel).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _getSafetyColor(safetyLevel)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          safetyLevel == 'Safe' ? Icons.check_circle :
                          safetyLevel == 'Moderate' ? Icons.warning : Icons.cancel,
                          color: _getSafetyColor(safetyLevel),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Safety Level: $safetyLevel',
                            style: TextStyle(
                              color: _getSafetyColor(safetyLevel),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    setDialogState(() => showSuggestions = true);
                    try {
                      final startDate = DateTime.now();
                      final endDate = DateTime.now().add(const Duration(days: 14));

                      final suggestions = await _weatherService.getOptimizedDates(
                        eventUuid: 'temp-${DateTime.now().millisecondsSinceEpoch}',
                        startDate: startDate,
                        endDate: endDate,
                        startTime: '14:00',
                        durationHours: 3,
                      );

                      setDialogState(() {
                        _aiSuggestions = suggestions.take(3).toList();
                      });
                    } catch (e) {
                      setDialogState(() => showSuggestions = false);
                    }
                  },
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Get AI Date Suggestions'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
                if (showSuggestions && _aiSuggestions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.lightbulb, color: Colors.blue, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'AI Recommendations',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ..._aiSuggestions.map((suggestion) {
                          final date = DateTime.parse(suggestion['date']);
                          final score = suggestion['score'];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: InkWell(
                              onTap: () {
                                setDialogState(() {
                                  selectedDate = date;
                                  final weather = _weatherData[DateTime(date.year, date.month, date.day)];
                                  if (weather != null) {
                                    safetyLevel = _calculateSafetyLevel(weather, activityType);
                                  }
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      DateFormat('MMM dd').format(date),
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    const Spacer(),
                                    Text('Score: ${score.toStringAsFixed(0)}'),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final time = await showTimePicker(
                            context: dialogContext,
                            initialTime: TimeOfDay.now(),
                          );
                          if (time != null) {
                            setDialogState(() => startTime = time);
                          }
                        },
                        icon: const Icon(Icons.access_time),
                        label: Text(
                          startTime != null
                              ? startTime!.format(context)
                              : 'Start Time',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final time = await showTimePicker(
                            context: dialogContext,
                            initialTime: TimeOfDay.now(),
                          );
                          if (time != null) {
                            setDialogState(() => endTime = time);
                          }
                        },
                        icon: const Icon(Icons.access_time),
                        label: Text(
                          endTime != null ? endTime!.format(context) : 'End Time',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      final response = await _eventService.getAvailableUsers();
                      setDialogState(() {
                        availableUsers = response;
                      });
                      if (response.isEmpty) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          const SnackBar(
                            content: Text('No users available to add'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        SnackBar(
                          content: Text('Failed to load users: ${e.toString()}'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.person_add),
                  label: const Text('Add Participants'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
                if (availableUsers.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Select Participants:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        ...availableUsers.map((user) {
                          final isSelected = selectedUserIds.contains(user['id']);
                          return CheckboxListTile(
                            title: Text(user['name'] ?? 'User'),
                            subtitle: Text(user['email'] ?? ''),
                            value: isSelected,
                            dense: true,
                            onChanged: (value) {
                              setDialogState(() {
                                if (value == true) {
                                  selectedUserIds.add(user['id']);
                                } else {
                                  selectedUserIds.remove(user['id']);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a title'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                try {
                  final eventData = await _eventService.createEvent(
                    title: titleController.text,
                    description: descriptionController.text,
                    activityType: activityType,
                    lat: _lat,
                    lng: _lng,
                    locationName: locationController.text,
                    finalDate: selectedDate,
                    startTime: startTime,
                    endTime: endTime,
                  );

                  // Add participants
                  if (selectedUserIds.isNotEmpty) {
                    for (final userId in selectedUserIds) {
                      try {
                        await _eventService.addParticipant(eventData['uuid'], userId);
                      } catch (e) {
                        // Continue adding others
                      }
                    }
                  }

                  Navigator.pop(dialogContext);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Event created successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    _loadEvents();
                  }
                } catch (e) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(
                      content: Text('Failed: ${e.toString().replaceAll('Exception: ', '')}'),
                      backgroundColor: Colors.red,
                      duration: const Duration(seconds: 5),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditEventDialog(Map<String, dynamic> event) {
    final titleController = TextEditingController(text: event['title']);
    final descriptionController = TextEditingController(text: event['description']);
    final locationController = TextEditingController(text: event['location']?['name']);
    List<Map<String, dynamic>> participants = [];
    List<Map<String, dynamic>> availableUsers = [];
    bool isLoadingParticipants = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Edit Event'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                const Text(
                  'Manage Participants',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    setDialogState(() => isLoadingParticipants = true);
                    try {
                      final eventData = await _eventService.getEvent(event['uuid']);
                      final users = await _eventService.getAvailableUsers();

                      setDialogState(() {
                        participants = List<Map<String, dynamic>>.from(eventData['participants'] ?? []);
                        availableUsers = users;
                        isLoadingParticipants = false;
                      });
                    } catch (e) {
                      setDialogState(() => isLoadingParticipants = false);
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
                      );
                    }
                  },
                  icon: const Icon(Icons.people),
                  label: const Text('Load Participants'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 45),
                  ),
                ),
                if (isLoadingParticipants)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                if (participants.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Current Participants:', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        ...participants.map((participant) {
                          return ListTile(
                            dense: true,
                            title: Text(participant['name'] ?? 'User'),
                            subtitle: Text(participant['email'] ?? ''),
                            trailing: IconButton(
                              icon: const Icon(Icons.remove_circle, color: Colors.red),
                              onPressed: () async {
                                try {
                                  final participantId = participant['id'];
                                  if (participantId != null) {
                                    await _eventService.removeParticipant(event['uuid'], participantId);
                                    setDialogState(() {
                                      participants.removeWhere((p) => p['id'] == participantId);
                                    });
                                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                                      const SnackBar(content: Text('Participant removed'), backgroundColor: Colors.green),
                                    );
                                  }
                                } catch (e) {
                                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                                    SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
                                  );
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ],
                if (availableUsers.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Add New Participants:', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        ...availableUsers.map((user) {
                          final isAlreadyParticipant = participants.any((p) => p['email'] == user['email']);
                          return ListTile(
                            dense: true,
                            title: Text(user['name'] ?? 'User'),
                            subtitle: Text(user['email'] ?? ''),
                            trailing: isAlreadyParticipant
                                ? const Icon(Icons.check, color: Colors.green)
                                : IconButton(
                                    icon: const Icon(Icons.add_circle, color: Colors.green),
                                    onPressed: () async {
                                      try {
                                        await _eventService.addParticipant(event['uuid'], user['id']);
                                        final eventData = await _eventService.getEvent(event['uuid']);
                                        setDialogState(() {
                                          participants = List<Map<String, dynamic>>.from(eventData['participants'] ?? []);
                                        });
                                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                                          const SnackBar(content: Text('Participant added'), backgroundColor: Colors.green),
                                        );
                                      } catch (e) {
                                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                                          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
                                        );
                                      }
                                    },
                                  ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await _eventService.updateEvent(
                    eventUuid: event['uuid'],
                    title: titleController.text,
                    description: descriptionController.text,
                    locationName: locationController.text,
                    lat: event['location']?['lat'] ?? _lat,
                    lng: event['location']?['lng'] ?? _lng,
                  );

                  Navigator.pop(context);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Event updated successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    _loadEvents();
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed: ${e.toString()}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Events Calendar'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle),
            onPressed: _showCreateEventDialog,
            tooltip: 'Create Event',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _loadEvents();
              _loadWeatherData();
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadEvents();
          await _loadWeatherData();
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              if (_isLoadingWeather)
                const LinearProgressIndicator()
              else
                WeatherCalendarWidget(
                  selectedDate: _selectedDate,
                  onDateSelected: (date) {
                    setState(() => _selectedDate = date);
                  },
                  weatherData: _weatherData,
                  isOrganizer: true,
                ),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.event, color: Colors.blue),
                    SizedBox(width: 8),
                    Text(
                      'Your Events',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              _isLoadingEvents
                  ? const Center(child: CircularProgressIndicator())
                  : _events.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'No events yet',
                                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton.icon(
                                onPressed: _showCreateEventDialog,
                                icon: const Icon(Icons.add),
                                label: const Text('Create Event'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _events.length,
                          itemBuilder: (context, index) => _buildEventCard(_events[index]),
                        ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event) {
    final isCreator = event['is_creator'] ?? false;
    final title = event['title'] ?? 'Untitled Event';
    final description = event['description'] ?? '';
    final activityType = event['activity_type'] ?? 'outdoor';
    final status = event['status'] ?? 'draft';
    final participantsCount = event['participants_count'] ?? 0;
    final locationName = event['location']?['name'] ?? 'Unknown Location';
    final finalDate = event['final_date'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    activityType == 'outdoor' ? Icons.park : Icons.sports_basketball,
                    color: Colors.blue[800],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getStatusColor(status),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isCreator)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.purple,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'ORGANIZER',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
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
            if (description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                description,
                style: TextStyle(color: Colors.grey[700]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    locationName,
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.people, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  '$participantsCount participant${participantsCount != 1 ? 's' : ''}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            if (finalDate != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.event, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Date: $finalDate',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            if (isCreator)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showEditEventDialog(event),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Event'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _joinEvent(event['uuid']),
                  icon: const Icon(Icons.person_add),
                  label: const Text('Join Event'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'draft':
        return Colors.grey;
      case 'voting':
        return Colors.orange;
      case 'scheduled':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'api_service.dart';

class EventService {
  final ApiService _apiService = ApiService();

  Future<List<Map<String, dynamic>>> getEvents() async {
    final response = await _apiService.get('events');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data['data']);
    } else {
      throw Exception('Failed to load events');
    }
  }

  Future<Map<String, dynamic>> createEvent({
    required String title,
    required String description,
    required String activityType,
    required double lat,
    required double lng,
    required String locationName,
    DateTime? finalDate,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
  }) async {
    final Map<String, dynamic> eventData = {
      'title': title,
      'description': description,
      'activity_type': activityType,
      'location': {
        'lat': lat,
        'lng': lng,
        'name': locationName,
      },
    };

    if (finalDate != null) {
      eventData['final_date'] = DateFormat('yyyy-MM-dd').format(finalDate);
    }

    if (startTime != null) {
      eventData['final_start_time'] = '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
    }

    if (endTime != null) {
      eventData['final_end_time'] = '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';
    }

    final response = await _apiService.post('events', eventData);

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data['data'];
    } else {
      throw Exception('Failed to create event');
    }
  }

  Future<void> joinEvent(String eventUuid) async {
    final response = await _apiService.post('events/$eventUuid/join', {});

    if (response.statusCode != 200) {
      throw Exception('Failed to join event');
    }
  }
}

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

  Future<List<Map<String, dynamic>>> getAvailableUsers() async {
    try {
      final response = await _apiService.get('users');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['data'] ?? []);
      }
    } catch (e) {
      throw Exception('Failed to load users: ${e.toString()}');
    }
    return [];
  }

  Future<void> addParticipant(String eventUuid, int userId) async {
    try {
      print('🔵 Adding participant: eventUuid=$eventUuid, userId=$userId');
      print('🔵 API URL: ${ApiService.baseUrl}/events/$eventUuid/participants');
      
      final response = await _apiService.post(
        'events/$eventUuid/participants',
        {'user_id': userId},
      );

      print('🔵 Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode != 201) {
        throw Exception('Failed to add participant: ${response.body}');
      }
      
      print('✅ Participant added successfully');
    } catch (e) {
      print('❌ Error adding participant: $e');
      rethrow;
    }
  }

  Future<void> removeParticipant(String eventUuid, int userId) async {
    final response = await _apiService.delete('events/$eventUuid/participants/$userId');

    if (response.statusCode != 200) {
      throw Exception('Failed to remove participant');
    }
  }

  Future<Map<String, dynamic>> getEvent(String eventUuid) async {
    final response = await _apiService.get('events/$eventUuid');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data'];
    } else {
      throw Exception('Failed to load event');
    }
  }

  Future<void> updateEvent({
    required String eventUuid,
    String? title,
    String? description,
    String? activityType,
    double? lat,
    double? lng,
    String? locationName,
    DateTime? finalDate,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
  }) async {
    final Map<String, dynamic> eventData = {};

    if (title != null) eventData['title'] = title;
    if (description != null) eventData['description'] = description;
    if (activityType != null) eventData['activity_type'] = activityType;

    if (lat != null && lng != null && locationName != null) {
      eventData['location'] = {
        'lat': lat,
        'lng': lng,
        'name': locationName,
      };
    }

    if (finalDate != null) {
      eventData['final_date'] = DateFormat('yyyy-MM-dd').format(finalDate);
    }

    if (startTime != null) {
      eventData['final_start_time'] = '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
    }

    if (endTime != null) {
      eventData['final_end_time'] = '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';
    }

    final response = await _apiService.put('events/$eventUuid', eventData);

    if (response.statusCode != 200) {
      throw Exception('Failed to update event');
    }
  }
}

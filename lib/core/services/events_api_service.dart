import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../shared/models/event_models.dart';
import '../constants/app_constants.dart';

class EventsApiException implements Exception {
  final int? statusCode;
  final String message;
  final Map<String, String> fieldErrors;
  final int? retryAfterSeconds;
  final bool isNetworkOrCors;

  const EventsApiException({
    this.statusCode,
    required this.message,
    this.fieldErrors = const {},
    this.retryAfterSeconds,
    this.isNetworkOrCors = false,
  });

  bool get isDuplicate =>
      statusCode == 409 &&
      !isFull;

  bool get isFull {
    if (statusCode != 409) return false;
    final lower = message.toLowerCase();
    return lower.contains('capacity') || lower.contains('full');
  }

  bool get isRateLimited => statusCode == 429;
  bool get isValidationError => statusCode == 422;
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;

  @override
  String toString() => message;
}

class TicketsLoadResult {
  final List<MemberTicket> tickets;
  final bool fromCache;
  final String? warning;

  const TicketsLoadResult({
    required this.tickets,
    required this.fromCache,
    this.warning,
  });
}

class EventsApiService {
  final SupabaseClient _supabase;
  final http.Client _client;
  final FlutterSecureStorage _secureStorage;

  EventsApiService({
    SupabaseClient? supabase,
    http.Client? client,
    FlutterSecureStorage? secureStorage,
  })  : _supabase = supabase ?? Supabase.instance.client,
        _client = client ?? http.Client(),
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  String _ticketsCacheKey(String userId) => 'ilckl_det_tickets_v1_$userId';

  String? get _currentUserId => _supabase.auth.currentUser?.id;

  Future<List<IlcklEvent>> listActiveEvents() async {
    final uri = Uri.parse('${AppConstants.eventsApiBase}/events');
    final response = await _send(() => _client.get(uri, headers: _jsonHeaders()));

    if (response.statusCode == 200) {
      final decoded = _decodeJsonMap(response.body);
      final rawList = decoded['data'];
      if (rawList is List) {
        return rawList
            .whereType<Map>()
            .map((e) => IlcklEvent.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      return const [];
    }

    throw _buildException(response, fallback: 'Unable to load events right now.');
  }

  Future<IlcklEvent> getEvent(String idOrSlug) async {
    final uri = Uri.parse(
      '${AppConstants.eventsApiBase}/events/${Uri.encodeComponent(idOrSlug)}',
    );
    final response = await _send(() => _client.get(uri, headers: _jsonHeaders()));

    if (response.statusCode == 200) {
      final decoded = _decodeJsonMap(response.body);
      final data = decoded['data'];
      if (data is Map) {
        return IlcklEvent.fromJson(Map<String, dynamic>.from(data));
      }
    }

    throw _buildException(
      response,
      fallback: response.statusCode == 404
          ? 'This event is no longer available.'
          : 'Unable to load event details.',
    );
  }

  /// Registers for an event via the Events API (directly on native mobile/desktop,
  /// or through the same-origin `/api/v1` proxy on the deployed web portal).
  Future<RegistrationReceipt> registerForEvent(
    String idOrSlug,
    EventRegistrationRequest payload,
  ) async {
    final uri = Uri.parse(
      '${AppConstants.eventsApiBase}/events/${Uri.encodeComponent(idOrSlug)}/register',
    );
    final response = await _send(
      () => _client.post(
        uri,
        headers: _jsonHeaders(),
        body: jsonEncode(payload.toJson()),
      ),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final decoded = _decodeJsonMap(response.body);
      final data = decoded['data'];
      if (data is Map && data['ticket_code'] != null) {
        return RegistrationReceipt.fromJson(Map<String, dynamic>.from(data));
      }
      throw const EventsApiException(
        statusCode: 200,
        message: 'Registration was accepted but no ticket was returned.',
      );
    }

    throw _buildException(
      response,
      fallback: 'Could not complete registration. Please try again.',
    );
  }

  Future<EventsMeProfile?> getMeProfile() async {
    final token = await _getValidAccessToken();
    if (token == null) return null;

    final uri = Uri.parse('${AppConstants.eventsApiBase}/me');
    final response = await _authedGet(uri, token);

    if (response.statusCode == 200) {
      final decoded = _decodeJsonMap(response.body);
      final data = decoded['data'];
      if (data is Map) {
        return EventsMeProfile.fromJson(Map<String, dynamic>.from(data));
      }
      return null;
    }

    throw _buildException(response, fallback: 'Unable to load event role profile.');
  }

  Future<TicketsLoadResult> getMyTicketsWithCache() async {
    final userId = _currentUserId;
    final token = await _getValidAccessToken();

    if (token == null) {
      final cached = userId != null ? await readCachedTickets(userId) : <MemberTicket>[];
      return TicketsLoadResult(
        tickets: cached,
        fromCache: true,
        warning: cached.isNotEmpty
            ? 'Showing saved offline tickets. Sign in again to refresh.'
            : null,
      );
    }

    try {
      final uri = Uri.parse('${AppConstants.eventsApiBase}/me/tickets');
      final response = await _authedGet(uri, token);

      if (response.statusCode == 200) {
        final decoded = _decodeJsonMap(response.body);
        final rawList = decoded['data'];
        final tickets = rawList is List
            ? rawList
                .whereType<Map>()
                .map((t) => MemberTicket.fromJson(Map<String, dynamic>.from(t)))
                .toList()
            : <MemberTicket>[];

        if (userId != null) {
          await cacheTickets(userId, tickets);
        }
        return TicketsLoadResult(tickets: tickets, fromCache: false);
      }

      throw _buildException(response, fallback: 'Unable to load your tickets.');
    } catch (e) {
      final cached = userId != null ? await readCachedTickets(userId) : <MemberTicket>[];
      if (cached.isNotEmpty) {
        return TicketsLoadResult(
          tickets: cached,
          fromCache: true,
          warning: e is EventsApiException && e.isNetworkOrCors
              ? 'Offline or portal unreachable — showing your saved tickets.'
              : 'Could not refresh tickets — showing your saved copies.',
        );
      }
      rethrow;
    }
  }

  Future<void> cacheTickets(String userId, List<MemberTicket> tickets) async {
    final key = _ticketsCacheKey(userId);
    final payload = jsonEncode(tickets.map((t) => t.toJson()).toList());
    try {
      await _secureStorage.write(key: key, value: payload);
    } catch (_) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(key, payload);
      } catch (_) {}
    }
  }

  Future<void> upsertCachedTicket(MemberTicket ticket) async {
    final userId = _currentUserId;
    if (userId == null) return;
    final existing = await readCachedTickets(userId);
    final filtered = existing
        .where((t) => t.id != ticket.id && t.ticketCode != ticket.ticketCode)
        .toList();
    await cacheTickets(userId, [ticket, ...filtered]);
  }

  Future<List<MemberTicket>> readCachedTickets(String userId) async {
    final key = _ticketsCacheKey(userId);
    String? raw;
    try {
      raw = await _secureStorage.read(key: key);
    } catch (_) {
      raw = null;
    }
    if (raw == null || raw.isEmpty) {
      try {
        final prefs = await SharedPreferences.getInstance();
        raw = prefs.getString(key);
      } catch (_) {
        raw = null;
      }
    }
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((m) => MemberTicket.fromJson(Map<String, dynamic>.from(m)))
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  Future<http.Response> _authedGet(Uri uri, String initialToken) async {
    var response = await _send(
      () => _client.get(uri, headers: _jsonHeaders(bearerToken: initialToken)),
    );

    if (response.statusCode == 401) {
      final refreshed = await _refreshAccessToken();
      if (refreshed != null && refreshed.isNotEmpty) {
        response = await _send(
          () => _client.get(uri, headers: _jsonHeaders(bearerToken: refreshed)),
        );
      }
    }
    return response;
  }

  Future<http.Response> _send(Future<http.Response> Function() fn) async {
    try {
      return await fn().timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const EventsApiException(
        isNetworkOrCors: true,
        message: 'Connection to the ILCKL Events server timed out. Please try again.',
      );
    } catch (e) {
      throw EventsApiException(
        isNetworkOrCors: true,
        message: kIsWeb
            ? 'Unable to reach the Events API directly from your browser. Open the ILCKL Events portal to continue.'
            : 'Unable to connect to the ILCKL Events server. Check your internet connection and try again.',
      );
    }
  }

  Future<String?> _getValidAccessToken() async {
    final session = _supabase.auth.currentSession;
    if (session == null) return null;
    if (session.isExpired) {
      return _refreshAccessToken();
    }
    return session.accessToken;
  }

  Future<String?> _refreshAccessToken() async {
    try {
      final res = await _supabase.auth.refreshSession();
      return res.session?.accessToken;
    } catch (_) {
      return null;
    }
  }

  Map<String, String> _jsonHeaders({String? bearerToken}) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (bearerToken != null && bearerToken.isNotEmpty)
        'Authorization': 'Bearer $bearerToken',
    };
  }

  Map<String, dynamic> _decodeJsonMap(String body) {
    if (body.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}
    return const {};
  }

  EventsApiException _buildException(
    http.Response response, {
    required String fallback,
  }) {
    final body = _decodeJsonMap(response.body);
    String message = fallback;
    final rawError = body['error'] ?? body['message'];
    if (rawError is String && rawError.trim().isNotEmpty) {
      message = rawError.trim();
    } else if (rawError is Map && rawError['message'] is String) {
      message = (rawError['message'] as String).trim();
    }

    final fieldErrors = <String, String>{};
    final rawFields = body['errors'];
    if (rawFields is Map) {
      rawFields.forEach((key, value) {
        if (value is List && value.isNotEmpty) {
          fieldErrors[key.toString()] = value.first.toString();
        } else if (value != null) {
          fieldErrors[key.toString()] = value.toString();
        }
      });
    }

    int? retryAfter;
    final retryHeader = response.headers['retry-after'];
    if (retryHeader != null) {
      retryAfter = int.tryParse(retryHeader.trim());
    }
    if (response.statusCode == 429 && (retryAfter == null || retryAfter <= 0)) {
      retryAfter = 60;
    }

    if (response.statusCode == 400 && rawError == null) {
      message = 'The registration request could not be processed. Please review your details.';
    } else if (response.statusCode == 403 && rawError == null) {
      message = 'Registration for this event is currently closed.';
    } else if (response.statusCode == 429 && rawError == null) {
      message = 'Too many attempts. Please wait a moment before trying again.';
    }

    return EventsApiException(
      statusCode: response.statusCode,
      message: message,
      fieldErrors: fieldErrors,
      retryAfterSeconds: retryAfter,
    );
  }
}

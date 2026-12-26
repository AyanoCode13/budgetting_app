import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../config/env.dart';
import '../../domain/models/bank_account.dart';
import '../../domain/models/bank_institution.dart';
import '../auth/token_storage.dart';

typedef JwtRefresher = Future<String?> Function();

class FunctionException implements Exception {
  FunctionException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class CheckoutSession {
  const CheckoutSession({required this.url});
  final String url;
}

class BankConnectSession {
  const BankConnectSession({required this.redirectUrl, this.requisitionId});

  final String redirectUrl;
  final String? requisitionId;
}

/// Authenticated client for the Neon Function (Stripe + open banking).
class FunctionClient {
  FunctionClient({
    required String baseUrl,
    required TokenStorage tokenStorage,
    required JwtRefresher refreshJwt,
    Dio? dio,
  }) : _tokenStorage = tokenStorage,
       _refreshJwt = refreshJwt,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: _normalizeBase(baseUrl),
               headers: const {
                 'Content-Type': 'application/json',
                 'Accept': 'application/json',
               },
             ),
           ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final jwt = await _tokenStorage.readJwt();
          if (jwt != null && jwt.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $jwt';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode != 401) {
            return handler.next(error);
          }
          final refreshed = await _refreshJwt();
          if (refreshed == null || refreshed.isEmpty) {
            return handler.next(error);
          }
          final opts = error.requestOptions;
          opts.headers['Authorization'] = 'Bearer $refreshed';
          try {
            final response = await _dio.fetch(opts);
            return handler.resolve(response);
          } catch (_) {
            return handler.next(error);
          }
        },
      ),
    );
  }

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final JwtRefresher _refreshJwt;

  Future<CheckoutSession> createCheckout({
    String? successUrl,
    String? cancelUrl,
  }) async {
    final data = await _post(
      '/billing/checkout',
      body: {'success_url': ?successUrl, 'cancel_url': ?cancelUrl},
    );
    return CheckoutSession(
      url: _requireUrl(data, const ['url', 'checkout_url', 'checkoutUrl']),
    );
  }

  Future<CheckoutSession> createPortal({String? returnUrl}) async {
    final data = await _post(
      '/billing/portal',
      body: {'return_url': ?returnUrl},
    );
    return CheckoutSession(
      url: _requireUrl(data, const ['url', 'portal_url', 'portalUrl']),
    );
  }

  Future<List<BankInstitution>> listInstitutions({
    String country = 'RO',
  }) async {
    final data = await _get('/banks/institutions', query: {'country': country});
    final rows = _asMapList(data, keys: const ['institutions', 'data']);
    return rows
        .map(BankInstitution.fromJson)
        .where((item) => item.id.isNotEmpty && item.name.isNotEmpty)
        .toList();
  }

  Future<BankConnectSession> connectBank({
    required String institutionId,
    String? redirectUrl,
  }) async {
    final data = await _post(
      '/banks/connect',
      body: {'institution_id': institutionId, 'redirect_url': ?redirectUrl},
    );
    return BankConnectSession(
      redirectUrl: _requireUrl(data, const [
        'redirect_url',
        'redirectUrl',
        'link',
        'url',
      ]),
      requisitionId: _optionalString(
        data is Map
            ? (data['requisition_id'] ?? data['requisitionId'] ?? data['id'])
            : null,
      ),
    );
  }

  Future<List<LinkedBankAccount>> completeBankCallback({
    String? requisitionId,
    String? ref,
  }) async {
    final data = await _post(
      '/banks/callback',
      body: {'requisition_id': ?requisitionId, 'ref': ?ref},
    );
    final rows = _asMapList(data, keys: const ['accounts', 'data']);
    return rows.map(LinkedBankAccount.fromJson).toList();
  }

  Future<void> syncBanks() async {
    await _post('/banks/sync');
  }

  Future<void> confirmTransaction({
    required String id,
    String? categoryId,
  }) async {
    await _post(
      '/banks/transactions/${Uri.encodeComponent(id)}/confirm',
      body: {'category_id': ?categoryId},
    );
  }

  Future<void> ignoreTransaction({required String id}) async {
    await _post('/banks/transactions/${Uri.encodeComponent(id)}/ignore');
  }

  Future<void> updateTransactionCategory({
    required String id,
    required String categoryId,
  }) async {
    await _post(
      '/banks/transactions/${Uri.encodeComponent(id)}/category',
      body: {'category_id': categoryId},
    );
  }

  Future<dynamic> _get(String path, {Map<String, dynamic>? query}) async {
    _ensureConfigured();
    try {
      final response = await _dio.get<dynamic>(path, queryParameters: query);
      return response.data;
    } on DioException catch (e) {
      throw _toFunctionException(e);
    }
  }

  Future<dynamic> _post(String path, {Map<String, dynamic>? body}) async {
    _ensureConfigured();
    try {
      final response = await _dio.post<dynamic>(path, data: body ?? const {});
      return response.data;
    } on DioException catch (e) {
      throw _toFunctionException(e);
    }
  }

  void _ensureConfigured() {
    if (!Env.isFunctionConfigured) {
      throw FunctionException('Missing NEON_FUNCTION_URL dart-define.');
    }
  }

  static FunctionException _toFunctionException(DioException error) {
    final status = error.response?.statusCode;
    final body = error.response?.data;
    var detail = error.message ?? error.toString();
    if (body is Map) {
      final message = body['message'] ?? body['error'] ?? body['detail'];
      if (message != null) detail = message.toString();
    } else if (body is String && body.trim().isNotEmpty) {
      detail = body;
    }
    if (kDebugMode) {
      debugPrint(
        'Function ${error.requestOptions.method} ${error.requestOptions.uri.path} -> $status $detail',
      );
    }
    return FunctionException(detail, statusCode: status);
  }

  static String _requireUrl(dynamic data, List<String> keys) {
    if (data is String && data.trim().isNotEmpty) return data.trim();
    if (data is Map) {
      for (final key in keys) {
        final value = data[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
      }
    }
    throw FunctionException('Function response did not include a URL.');
  }

  static List<Map<String, dynamic>> _asMapList(
    dynamic data, {
    required List<String> keys,
  }) {
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    if (data is Map) {
      for (final key in keys) {
        final value = data[key];
        if (value is List) {
          return value
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
    }
    return const [];
  }

  static String? _optionalString(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static String _normalizeBase(String baseUrl) {
    var url = baseUrl.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }
}

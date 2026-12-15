import '../../config/env.dart';
import '../../domain/models/user.dart';
import '../neon/data_api_client.dart';
import '../repositories/category_repository.dart';
import '../repositories/income_category_repository.dart';
import 'auth_client.dart';
import 'token_storage.dart';

class AuthRepository {
  AuthRepository({
    required AuthClient authClient,
    required TokenStorage tokenStorage,
    required DataApiClient Function(JwtRefresher refresh) dataApiFactory,
  })  : _authClient = authClient,
        _tokenStorage = tokenStorage,
        _dataApiFactory = dataApiFactory;

  final AuthClient _authClient;
  final TokenStorage _tokenStorage;
  final DataApiClient Function(JwtRefresher refresh) _dataApiFactory;

  DataApiClient? _dataApi;

  DataApiClient get dataApi {
    _dataApi ??= _dataApiFactory(refreshJwt);
    return _dataApi!;
  }

  Future<AppUser?> restoreSession() async {
    if (!Env.isConfigured) return null;

    final sessionToken = await _tokenStorage.readSessionToken();
    final userId = await _tokenStorage.readUserId();
    final email = await _tokenStorage.readUserEmail();

    if (sessionToken == null || userId == null || email == null) {
      return null;
    }

    final refreshed = await refreshJwt();
    if (refreshed == null) {
      await _tokenStorage.clear();
      return null;
    }

    final name = await _tokenStorage.readUserName();
    final user = AppUser(id: userId, email: email, name: name);
    await _ensureProfileAndSeed(user);
    return user;
  }

  Future<AppUser> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    final session = await _authClient.signUp(
      email: email,
      password: password,
      name: name,
    );
    await _persist(session);
    await _ensureProfileAndSeed(session.user);
    return session.user;
  }

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final session = await _authClient.signIn(
      email: email,
      password: password,
    );
    await _persist(session);
    await _ensureProfileAndSeed(session.user);
    return session.user;
  }

  Future<AppUser> signInWithGoogleIdToken({
    required String idToken,
    String? accessToken,
  }) async {
    final session = await _authClient.signInWithGoogleIdToken(
      idToken: idToken,
      accessToken: accessToken,
    );
    await _persist(session);
    await _ensureProfileAndSeed(session.user);
    return session.user;
  }

  Future<String> startGoogleOAuthRedirect({
    required String callbackURL,
  }) {
    return _authClient.startGoogleOAuthRedirect(callbackURL: callbackURL);
  }

  Future<void> signOut() async {
    final sessionToken = await _tokenStorage.readSessionToken();
    if (sessionToken != null) {
      try {
        await _authClient.signOut(sessionToken);
      } catch (_) {
        // Still clear local credentials.
      }
    }
    await _tokenStorage.clear();
  }

  Future<String?> refreshJwt() async {
    final sessionToken = await _tokenStorage.readSessionToken();
    if (sessionToken == null) return null;

    try {
      final session = await _authClient.getSession(sessionToken);
      if (session == null) {
        await _tokenStorage.clear();
        return null;
      }
      await _persist(session);
      return session.jwt;
    } catch (_) {
      await _tokenStorage.clear();
      return null;
    }
  }

  Future<void> _persist(AuthSession session) async {
    await _tokenStorage.saveSession(
      jwt: session.jwt,
      sessionToken: session.sessionToken,
      userId: session.user.id,
      email: session.user.email,
      name: session.user.name,
    );
  }

  Future<void> _ensureProfileAndSeed(AppUser user) async {
    try {
      await dataApi.insert('profiles', {
        'id': user.id,
        'display_name': user.name,
        'categories_seeded': false,
      });
    } catch (_) {
      // Profile may already exist.
    }

    final categories = CategoryRepository(dataApi);
    await categories.seedDefaultsIfNeeded();
    final incomeCategories = IncomeCategoryRepository(dataApi);
    await incomeCategories.seedDefaultsIfNeeded();
  }
}

import 'dart:convert';

/// Unsigned access token for mocked Supabase auth responses.
///
/// Built at runtime so no token-shaped literal is committed to the repository.
final fakeAccessToken = ['{"alg":"HS256"}', '{"sub":"owner","exp":2000000000}']
    .map((part) => base64Url.encode(utf8.encode(part)).replaceAll('=', ''))
    .followedBy(['fake'])
    .join('.');

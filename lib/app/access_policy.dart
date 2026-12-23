/// Pure route policy. Firestore rules remain the authoritative data boundary.
String? protectedRedirect({
  required Uri uri,
  required bool signedIn,
  required bool admin,
}) {
  final path = uri.path;
  final administrative = path.startsWith('/admin');
  final owner =
      path == '/user/profile' ||
      path == '/user/history' ||
      (path == '/user/publications' &&
          !uri.queryParameters.containsKey('object')) ||
      path == '/user/publications/new' ||
      path.endsWith('/edit');
  if ((owner || administrative) && !signedIn) {
    return Uri(
      path: '/auth/login',
      queryParameters: {'next': uri.toString()},
    ).toString();
  }
  if (administrative && !admin) return '/user/profile?access=denied';
  return null;
}

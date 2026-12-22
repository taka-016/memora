const dvcReadScope = 'dvc:read';
const calendarReadScope = 'calendar:read';
const supportedScopes = [dvcReadScope, calendarReadScope];

typedef McpAccess = ({String uid, Set<String> scopes});

String? normalizeScope(Object? value) {
  if (value is! String) return null;
  final requested = value.split(' ').toSet();
  if (!supportedScopes.toSet().containsAll(requested)) return null;
  return supportedScopes.where(requested.contains).join(' ');
}

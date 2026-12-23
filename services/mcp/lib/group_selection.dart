typedef GroupLoader = Future<Map<String, String>> Function(String uid);

Future<(MapEntry<String, String>?, Map<String, Object>?)> selectGroup(
  GroupLoader loadGroups,
  String uid,
  String requested,
  Map<String, Object> period, {
  bool singleMonth = false,
}) async {
  final groups = await loadGroups(uid);
  if (groups.isEmpty) return (null, null);
  final matches = groups.entries
      .where((group) => requested.isEmpty || group.value.trim() == requested)
      .toList();
  if (matches.length != 1) {
    if (requested.isNotEmpty && matches.length > 1) {
      return (null, {'message': '同名のグループが複数あり特定できません。Memoraでグループ名を区別してください。'});
    }
    return (
      null,
      {
        ...period,
        'groupNames': groups.values.toSet().toList(),
        'message': matches.isEmpty
            ? '指定した名前の所属グループが見つかりません。候補を示してグループ名を確認してください。'
            : singleMonth
            ? 'どのグループを照会しますか？候補を示して利用者に確認し、回答後に同じ年月と選んだグループ名で再度照会してください。'
            : 'どのグループを照会しますか？候補を示して利用者に確認し、回答後に同じ期間と選んだグループ名で再度照会してください。',
      },
    );
  }
  return (matches.single, null);
}

String parseGroupName(Object? name) {
  if (name != null && name is! String) {
    throw const FormatException('グループ名を文字列で指定してください。');
  }
  return (name as String?)?.trim() ?? '';
}

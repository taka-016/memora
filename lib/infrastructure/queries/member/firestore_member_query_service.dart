import 'package:memora/application/usecases/member/membership_operation.dart';
import 'package:memora/infrastructure/services/management_functions.dart';
import 'package:memora/infrastructure/services/firestore_account_member_source.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/member/member_dto.dart';
import 'package:memora/application/queries/member/member_query_service.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/infrastructure/mappers/member/firestore_member_mapper.dart';
import 'package:memora/application/queries/order_by.dart';

class FirestoreMemberQueryService implements MemberQueryService {
  final ManagementCall call;

  FirestoreMemberQueryService({
    FirebaseFirestore? firestore,
    FirestoreAccountMemberSource? accountMember,
    this.call = callManagement,
  }) : _accountMember =
           accountMember ??
           FirestoreAccountMemberSource(
             firestore ?? FirebaseFirestore.instance,
           );
  final FirestoreAccountMemberSource _accountMember;

  @override
  Future<List<MemberDto>> getMembers({List<OrderBy>? orderBy}) async {
    final current = await _accountMember.current();
    if (current == null) return [];
    return getMembersByOwnerId(current.id, orderBy: orderBy);
  }

  @override
  Future<MemberDto?> getMemberById(String memberId) async {
    return _member(await call('getMemberDetail', {'targetId': memberId}));
  }

  MemberDto _member(dynamic row) {
    final data = Map<String, dynamic>.from(row as Map);
    final birthday = data['birthday'] as int?;
    if (birthday != null) {
      data['birthday'] = DateTime.fromMillisecondsSinceEpoch(birthday);
    }
    return FirestoreMemberMapper.fromFields(data['id'] as String, data);
  }

  @override
  Future<MemberDto?> getMemberByAccountId(String accountId) async {
    try {
      final member = await _accountMember.forAccount(accountId);
      return member == null
          ? null
          : FirestoreMemberMapper.fromFirestore(member);
    } catch (e, stack) {
      logger.e(
        'FirestoreMemberQueryService.getMemberByAccountId: ${e.toString()}',
        error: e,
        stackTrace: stack,
      );
      rethrow;
    }
  }

  @override
  Future<List<MemberDto>> getMembersByOwnerId(
    String ownerId, {
    List<OrderBy>? orderBy,
  }) async {
    final rows = await call('getManagedMembers', {});
    final result = (rows as List).map(_member).toList();
    for (final order in orderBy ?? const <OrderBy>[]) {
      if (order.field == 'displayName') {
        result.sort(
          (a, b) =>
              a.displayName.compareTo(b.displayName) *
              (order.descending ? -1 : 1),
        );
      }
    }
    return result;
  }
}

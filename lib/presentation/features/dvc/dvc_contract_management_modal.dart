import 'package:material_ui/material_ui.dart';
import 'package:memora/application/dtos/dvc/dvc_point_contract_dto.dart';
import 'package:memora/core/time/app_clock.dart';
import 'package:memora/presentation/features/dvc/dvc_point_calculation_date_utils.dart';
import 'package:memora/presentation/features/dvc/dvc_year_month_selector.dart';

typedef DvcContractSaveCallback = Future<bool> Function(
  List<DvcEditableContract> contracts,
);

Future<void> showDvcContractManagementModal({
  required BuildContext context,
  required List<DvcPointContractDto> contracts,
  required DvcContractSaveCallback onSave,
  required AppClock clock,
  Set<String> protectedContractIds = const {},
}) async {
  final now = clock.now();
  final editable = contracts
      .map(
        (contract) => DvcEditableContract.fromDto(
          contract,
          expanded: contracts.length == 1,
        ),
      )
      .toList();
  if (editable.isEmpty) {
    editable.add(
      DvcEditableContract(
        contractName: '',
        contractStartYearMonth: dvcMonthStart(now),
        contractEndYearMonth: dvcMonthStart(now),
        useYearStartMonth: now.month,
        annualPointText: '',
        expanded: true,
      ),
    );
  }
  var validationError = '';
  var isSaving = false;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return PopScope(
            canPop: !isSaving,
            child: AlertDialog(
              title: const Text('契約管理'),
              content: AbsorbPointer(
                absorbing: isSaving,
                child: SizedBox(
                  width: 520,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ...editable.asMap().entries.map((entry) {
                          final index = entry.key;
                          final contract = entry.value;
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(
                                      contract.contractName.isEmpty
                                          ? '新しい契約'
                                          : contract.contractName,
                                    ),
                                    trailing: Icon(
                                      contract.expanded
                                          ? Icons.expand_less
                                          : Icons.expand_more,
                                    ),
                                    onTap: () {
                                      setState(() {
                                        editable[index] = contract.copyWith(
                                          expanded: !contract.expanded,
                                        );
                                      });
                                    },
                                  ),
                                  if (protectedContractIds.contains(
                                    contract.id,
                                  ))
                                    const Text('利用履歴・期間限定ポイントがある契約は削除できません'),
                                  if (contract.expanded) ...[
                                    _ContractForm(
                                      contract: contract,
                                      onChanged: (updated) {
                                        setState(() {
                                          editable[index] = updated;
                                        });
                                      },
                                    ),
                                    const Divider(),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton.icon(
                                        key: ValueKey(
                                          'dvc_contract_delete_button_$index',
                                        ),
                                        icon: const Icon(Icons.delete_outline),
                                        label: const Text('この契約を削除'),
                                        style: TextButton.styleFrom(
                                          foregroundColor: Theme.of(context)
                                              .colorScheme
                                              .error,
                                        ),
                                        onPressed:
                                            protectedContractIds.contains(
                                              contract.id,
                                            )
                                            ? null
                                            : () {
                                                setState(() {
                                                  editable.removeAt(index);
                                                });
                                              },
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }),
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            key: const Key('dvc_contract_add_button'),
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () {
                              final addNow = clock.now();
                              setState(() {
                                editable.add(
                                  DvcEditableContract(
                                    contractName: '',
                                    contractStartYearMonth: dvcMonthStart(
                                      addNow,
                                    ),
                                    contractEndYearMonth: dvcMonthStart(addNow),
                                    useYearStartMonth: addNow.month,
                                    annualPointText: '',
                                    expanded: true,
                                  ),
                                );
                              });
                            },
                          ),
                        ),
                        if (validationError.isNotEmpty)
                          Text(
                            validationError,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('キャンセル'),
                ),
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (isSaving) return;
                          final hasInvalid = editable.any(
                            (contract) => !contract.isValid,
                          );
                          if (hasInvalid) {
                            setState(() {
                              validationError = '入力内容を確認してください';
                            });
                            return;
                          }
                          setState(() {
                            isSaving = true;
                          });
                          try {
                            final didSave = await onSave(editable);
                            if (didSave && dialogContext.mounted) {
                              Navigator.of(dialogContext).pop();
                            }
                          } finally {
                            if (dialogContext.mounted) {
                              setState(() {
                                isSaving = false;
                              });
                            }
                          }
                        },
                  child: Text(contracts.isEmpty ? '作成' : '保存'),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class _ContractForm extends StatelessWidget {
  const _ContractForm({required this.contract, required this.onChanged});

  final DvcEditableContract contract;
  final ValueChanged<DvcEditableContract> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          initialValue: contract.contractName,
          decoration: const InputDecoration(labelText: '契約名'),
          onChanged: (value) {
            onChanged(contract.copyWith(contractName: value));
          },
        ),
        DvcYearMonthSelector(
          label: '契約開始年月',
          selected: contract.contractStartYearMonth,
          onSelected: (value) {
            onChanged(contract.copyWith(contractStartYearMonth: value));
          },
        ),
        DvcYearMonthSelector(
          label: '契約終了年月',
          selected: contract.contractEndYearMonth,
          onSelected: (value) {
            onChanged(contract.copyWith(contractEndYearMonth: value));
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Expanded(child: Text('ユースイヤー開始月')),
            const SizedBox(width: 16),
            DropdownMenu<int>(
              selectOnly: true,
              menuStyle: const MenuStyle(
                alignment: AlignmentDirectional.bottomStart,
              ),
              requestFocusOnTap: false,
              initialSelection: contract.useYearStartMonth,
              dropdownMenuEntries: List.generate(
                12,
                (index) =>
                    DropdownMenuEntry(value: index + 1, label: '${index + 1}月'),
              ),
              onSelected: (value) {
                if (value == null) {
                  return;
                }
                onChanged(contract.copyWith(useYearStartMonth: value));
              },
            ),
          ],
        ),
        TextFormField(
          initialValue: contract.annualPointText,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: '年間ポイント'),
          onChanged: (value) {
            onChanged(contract.copyWith(annualPointText: value));
          },
        ),
      ],
    );
  }
}

class DvcEditableContract {
  DvcEditableContract({
    this.version,
    this.id = '',
    required this.contractName,
    required this.contractStartYearMonth,
    required this.contractEndYearMonth,
    required this.useYearStartMonth,
    required this.annualPointText,
    required this.expanded,
  });

  factory DvcEditableContract.fromDto(
    DvcPointContractDto dto, {
    required bool expanded,
  }) {
    return DvcEditableContract(
      version: dto.version,
      id: dto.id,
      contractName: dto.contractName,
      contractStartYearMonth: dvcMonthStart(dto.contractStartYearMonth),
      contractEndYearMonth: dvcMonthStart(dto.contractEndYearMonth),
      useYearStartMonth: dto.useYearStartMonth,
      annualPointText: dto.annualPoint.toString(),
      expanded: expanded,
    );
  }

  final int? version;
  final String id;
  final String contractName;
  final DateTime contractStartYearMonth;
  final DateTime contractEndYearMonth;
  final int useYearStartMonth;
  final String annualPointText;
  final bool expanded;

  int get annualPoint => int.tryParse(annualPointText) ?? 0;

  bool get isValid {
    return contractName.trim().isNotEmpty &&
        annualPoint > 0 &&
        !contractEndYearMonth.isBefore(contractStartYearMonth);
  }

  DvcEditableContract copyWith({
    String? contractName,
    DateTime? contractStartYearMonth,
    DateTime? contractEndYearMonth,
    int? useYearStartMonth,
    String? annualPointText,
    bool? expanded,
  }) {
    return DvcEditableContract(
      version: version,
      id: id,
      contractName: contractName ?? this.contractName,
      contractStartYearMonth:
          contractStartYearMonth ?? this.contractStartYearMonth,
      contractEndYearMonth: contractEndYearMonth ?? this.contractEndYearMonth,
      useYearStartMonth: useYearStartMonth ?? this.useYearStartMonth,
      annualPointText: annualPointText ?? this.annualPointText,
      expanded: expanded ?? this.expanded,
    );
  }
}

import 'dart:collection';

import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/utils/vietnamese_search_normalize.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/model/product/product_detail_model.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:flutter/material.dart';

class ProductTechnicalInfoTable extends StatelessWidget {
  const ProductTechnicalInfoTable({super.key, required this.attributes});

  final List<ProductDetailAttribute> attributes;

  @override
  Widget build(BuildContext context) {
    if (attributes.isEmpty) return const SizedBox.shrink();

    final grouped = _groupAttributes(attributes);
    final previewRows = <ProductDetailAttribute>[
      for (final entry in grouped.entries) ...entry.value.take(2),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          text: context.tr('productDetail.technicalInfo'),
          style: context.appText.titleLarge,
          fontWeight: FontWeight.w800,
          color: context.appColors.textPrimary,
        ),
        const SizedBox(height: 10),
        _SpecsTable(rows: previewRows),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: () => _showAllSpecs(context, grouped),
            child: AppText(
              text: context.tr('productDetail.viewAllSpecs'),
              style: context.appText.bodyMedium,
              fontWeight: FontWeight.w700,
              color: context.appColors.info,
            ),
          ),
        ),
      ],
    );
  }

  void _showAllSpecs(
    BuildContext context,
    Map<String, List<ProductDetailAttribute>> grouped,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.appColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.9,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                    Expanded(
                      child: AppText(
                        text: context.tr('productDetail.technicalInfo'),
                        style: context.appText.headlineMedium,
                        fontWeight: FontWeight.w700,
                        color: context.appColors.textPrimary,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                  children: [
                    for (final entry in grouped.entries) ...[
                      AppText(
                        text: _groupLabel(entry.key),
                        style: context.appText.headlineMedium,
                        fontWeight: FontWeight.w700,
                        color: context.appColors.textPrimary,
                      ),
                      const SizedBox(height: 8),
                      _SpecsTable(rows: entry.value),
                      const SizedBox(height: 14),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  LinkedHashMap<String, List<ProductDetailAttribute>> _groupAttributes(
    List<ProductDetailAttribute> rows,
  ) {
    final LinkedHashMap<String, List<ProductDetailAttribute>> map = LinkedHashMap.of({});
    for (final row in rows) {
      final name = row.name.trim();
      final value = row.value.trim();
      if (name.isEmpty || value.isEmpty) continue;
      final group = _resolveGroupTitle(row);
      map.putIfAbsent(group, () => <ProductDetailAttribute>[]).add(row);
    }
    return map;
  }

  String _resolveGroupTitle(ProductDetailAttribute attribute) {
    final fromApi = attribute.group.trim();
    if (fromApi.isNotEmpty) return fromApi;

    final key = normalizeVietnameseForSearch(attribute.name);
    if (_containsAny(key, ['man hinh', 'display', 'screen'])) {
      return '$_groupKeyPrefix.display';
    }
    if (_containsAny(key, ['camera', 'quay video'])) {
      return '$_groupKeyPrefix.camera';
    }
    if (_containsAny(key, [
      'chip',
      'cpu',
      'gpu',
      'ram',
      'bo nho',
      'nho trong',
    ])) {
      return '$_groupKeyPrefix.performance';
    }
    if (_containsAny(key, ['sim', 'nfc', 'gps', 'wifi', 'bluetooth', '5g'])) {
      return '$_groupKeyPrefix.connectivity';
    }
    if (_containsAny(key, ['pin', 'sac', 'cong sac'])) {
      return '$_groupKeyPrefix.battery';
    }
    if (_containsAny(key, ['kich thuoc', 'trong luong', 'khang nuoc'])) {
      return '$_groupKeyPrefix.design';
    }
    if (_containsAny(key, ['he dieu hanh', 'os'])) {
      return '$_groupKeyPrefix.os';
    }
    return '$_groupKeyPrefix.other';
  }

  // Group titles that start with this prefix are translation keys; anything
  // else comes straight from the API and is shown as-is.
  static const String _groupKeyPrefix = 'productDetail.specGroup';

  static String _groupLabel(String group) =>
      group.startsWith('$_groupKeyPrefix.') ? tr(group) : group;

  bool _containsAny(String source, List<String> candidates) {
    for (final candidate in candidates) {
      if (source.contains(candidate)) return true;
    }
    return false;
  }
}

class _SpecsTable extends StatelessWidget {
  const _SpecsTable({required this.rows});

  final List<ProductDetailAttribute> rows;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: context.appColors.border),
      ),
      child: ClipRRect(
        borderRadius: AppRadii.mdAll,
        child: Column(
          children: [
            for (int i = 0; i < rows.length; i++)
              _SpecsRow(
                title: rows[i].name,
                value: rows[i].value,
                isLast: i == rows.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}

class _SpecsRow extends StatelessWidget {
  const _SpecsRow({
    required this.title,
    required this.value,
    required this.isLast,
  });

  final String title;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.appColors.surface,
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: context.appColors.border)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 36,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
                color: context.appColors.surfaceMuted,
                child: AppText(
                  text: title,
                  style: context.appText.labelMedium,
                  fontWeight: FontWeight.w500,
                  color: context.appColors.textPrimary,
                ),
              ),
            ),
            Expanded(
              flex: 64,
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: AppText(
                  text: value,
                  style: context.appText.labelMedium,
                  fontWeight: FontWeight.w500,
                  color: context.appColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

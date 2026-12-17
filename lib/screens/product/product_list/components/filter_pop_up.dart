import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/general/app_button.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/data/service/product_service.dart';
import 'package:ecommerce_app/screens/product/product_list/components/price_filter_pop_up.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:decimal/decimal.dart';

/// Values applied from the full filter sheet (price, stock, attribute chips).
class FilterSheetApply {
  FilterSheetApply({
    required this.priceRange,
    required this.availableOnly,
    required Map<String, List<String>> attributes,
  }) : attributes = Map<String, List<String>>.from(
         attributes.map((k, v) => MapEntry(k, List<String>.from(v))),
       );

  final PriceRange priceRange;
  final bool availableOnly;
  final Map<String, List<String>> attributes;
}

class _AttrSection {
  const _AttrSection(this.title, this.queryKey, this.options);

  final String title;
  final String queryKey;
  final List<String> options;
}

/// Keys must match backend query parameter names.
abstract final class ProductFilterQueryKeys {
  static const usageNeeds = 'usageNeeds';
  static const chipset = 'chipset';
  static const operatingSystem = 'operatingSystem';
  static const ram = 'ram';
  static const internalStorage = 'internalStorage';
  static const specialFeatures = 'specialFeatures';
  static const cameraFeatures = 'cameraFeatures';
  static const refreshRate = 'refreshRate';
  static const screenSize = 'screenSize';
  static const screenType = 'screenType';
  static const nfc = 'nfc';
}

/// Usage-need option values. They must match backend data exactly and are
/// shared by this sheet and the shop-by-need cards on the product list.
const List<String> kUsageNeedOptions = [
  'Chơi game',
  'Pin trâu',
  'Dung lượng lớn',
  'Cấu hình cao',
  'Mỏng nhẹ',
  'Chụp ảnh đẹp',
  'Nhỏ gọn, dễ cầm nắm',
  'Livestream',
];

/// Display-label translation keys for backend option values. The map key is
/// the exact backend value (never changed); options without an entry are
/// shown as-is.
const Map<String, String> kFilterOptionLabelKeys = {
  'Chơi game': 'filter.option.usageNeeds.gaming',
  'Pin trâu': 'filter.option.usageNeeds.longBattery',
  'Dung lượng lớn': 'filter.option.usageNeeds.largeStorage',
  'Cấu hình cao': 'filter.option.usageNeeds.highPerformance',
  'Mỏng nhẹ': 'filter.option.usageNeeds.slimLight',
  'Chụp ảnh đẹp': 'filter.option.usageNeeds.greatPhotos',
  'Nhỏ gọn, dễ cầm nắm': 'filter.option.usageNeeds.compact',
  'Điện thoại phổ thông': 'filter.option.operatingSystem.basicPhone',
  'Dưới 3 GB': 'filter.option.ram.under3',
  'Dưới 4 GB': 'filter.option.ram.under4',
  '12GB trở lên': 'filter.option.ram.over12',
  'Dưới 64 GB': 'filter.option.internalStorage.under64',
  'Dưới 32GB': 'filter.option.internalStorage.under32',
  '32GB và 64GB': 'filter.option.internalStorage.range32to64',
  '128GB và 256GB': 'filter.option.internalStorage.range128to256',
  'Trên 512GB': 'filter.option.internalStorage.over512',
  'Sạc không dây': 'filter.option.specialFeatures.wirelessCharging',
  'Bảo mật vân tay': 'filter.option.specialFeatures.fingerprint',
  'Nhận diện khuôn mặt': 'filter.option.specialFeatures.faceRecognition',
  'Kháng nước, kháng bụi': 'filter.option.specialFeatures.waterDustResistant',
  'Hỗ trợ 5G': 'filter.option.specialFeatures.support5g',
  'Điện thoại AI': 'filter.option.specialFeatures.aiPhone',
  'Đi kèm bút cảm ứng': 'filter.option.specialFeatures.stylus',
  'Pin khủng': 'filter.option.specialFeatures.hugeBattery',
  'Chế độ đọc sách': 'filter.option.specialFeatures.readingMode',
  'Chế độ cho trẻ em': 'filter.option.specialFeatures.kidsMode',
  'Chụp xóa phông': 'filter.option.cameraFeatures.portraitBlur',
  'Chụp góc rộng': 'filter.option.cameraFeatures.wideAngle',
  'Chụp Zoom xa': 'filter.option.cameraFeatures.telephoto',
  'Chụp macro': 'filter.option.cameraFeatures.macro',
  'Chống rung': 'filter.option.cameraFeatures.stabilization',
  'Chụp ảnh chuyển động': 'filter.option.cameraFeatures.motionPhoto',
  'Chụp đêm': 'filter.option.cameraFeatures.nightMode',
  'Từ 144Hz trở lên': 'filter.option.refreshRate.over144',
  'Trên 6 inch': 'filter.option.screenSize.over6',
  'Dưới 6 inch': 'filter.option.screenSize.under6',
  'Tai thỏ': 'filter.option.screenType.notch',
  'Tràn viền (Không khiếm khuyết)': 'filter.option.screenType.fullScreen',
  'Màn hình gập': 'filter.option.screenType.foldable',
  'Giọt nước': 'filter.option.screenType.waterdrop',
  'Đục lỗ (Nốt ruồi)': 'filter.option.screenType.punchHole',
  'Có': 'filter.option.nfc.yes',
  'Không': 'filter.option.nfc.no',
};

/// Label shown for a backend filter [value]; falls back to the raw value.
String filterOptionLabel(String value) {
  final key = kFilterOptionLabelKeys[value];
  return key == null ? value : tr(key);
}

const List<_AttrSection> _kAttributeSections = [
  _AttrSection(
    'filter.section.needs',
    ProductFilterQueryKeys.usageNeeds,
    kUsageNeedOptions,
  ),
  _AttrSection('filter.section.chipset', ProductFilterQueryKeys.chipset, [
    'Snapdragon',
    'Apple A',
    'Mediatek Dimensity',
    'Mediatek Helio',
    'Exynos',
    'Unisoc',
    'A19',
  ]),
  _AttrSection(
    'filter.section.phoneType',
    ProductFilterQueryKeys.operatingSystem,
    ['iPhone (iOS)', 'Android', 'Điện thoại phổ thông', 'iOS'],
  ),
  _AttrSection('filter.section.ram', ProductFilterQueryKeys.ram, [
    'Dưới 3 GB',
    '3 GB',
    '4 GB',
    '6 GB',
    '8 GB',
    '12 GB',
    '16 GB',
    'Dưới 4 GB',
    '4G - 6GB',
    '8GB - 12GB',
    '12GB trở lên',
    '8G',
  ]),
  _AttrSection(
    'filter.section.storage',
    ProductFilterQueryKeys.internalStorage,
    [
      'Dưới 64 GB',
      '64 GB',
      '128 GB',
      '256 GB',
      '512 GB',
      '1 TB',
      '2 TB',
      'Dưới 32GB',
      '32GB và 64GB',
      '128GB và 256GB',
      'Trên 512GB',
    ],
  ),
  _AttrSection(
    'filter.section.specialFeatures',
    ProductFilterQueryKeys.specialFeatures,
    [
      'Sạc không dây',
      'Bảo mật vân tay',
      'Nhận diện khuôn mặt',
      'Kháng nước, kháng bụi',
      'Hỗ trợ 5G',
      'Điện thoại AI',
      'Đi kèm bút cảm ứng',
      'Pin khủng',
      'Chế độ đọc sách',
      'Chế độ cho trẻ em',
    ],
  ),
  _AttrSection(
    'filter.section.cameraFeatures',
    ProductFilterQueryKeys.cameraFeatures,
    [
      'Chụp xóa phông',
      'Chụp góc rộng',
      'Quay video 4K',
      'Chụp Zoom xa',
      'Chụp macro',
      'Chống rung',
      'Quay video 8K',
      'Camera AI',
      'Chụp ảnh chuyển động',
      'Chụp đêm',
    ],
  ),
  _AttrSection(
    'filter.section.refreshRate',
    ProductFilterQueryKeys.refreshRate,
    ['60Hz', '120Hz', '90Hz', 'Từ 144Hz trở lên'],
  ),
  _AttrSection('filter.section.screenSize', ProductFilterQueryKeys.screenSize, [
    'Trên 6 inch',
    'Dưới 6 inch',
  ]),
  _AttrSection('filter.section.screenType', ProductFilterQueryKeys.screenType, [
    'Tai thỏ',
    'Tràn viền (Không khiếm khuyết)',
    'Màn hình gập',
    'Giọt nước',
    'Đục lỗ (Nốt ruồi)',
    'Dynamic Island',
  ]),
  _AttrSection('filter.section.nfc', ProductFilterQueryKeys.nfc, [
    'Có',
    'Không',
  ]),
];

class FilterPopUp extends StatefulWidget {
  const FilterPopUp({
    super.key,
    this.categoryId,
    this.brandId,
    this.initialMinPrice,
    this.initialMaxPrice,
    this.initialAvailableOnly = false,
    this.initialAttributes = const {},
    required this.onApply,
  });

  final String? categoryId;
  final String? brandId;
  final Decimal? initialMinPrice;
  final Decimal? initialMaxPrice;
  final bool initialAvailableOnly;
  final Map<String, List<String>> initialAttributes;
  final ValueChanged<FilterSheetApply> onApply;

  @override
  State<FilterPopUp> createState() => _FilterPopUpState();
}

class _FilterPopUpState extends State<FilterPopUp> {
  bool _loadingPrice = true;
  double _maxAvailablePrice = 0;
  RangeValues _selectedRange = const RangeValues(0, 0);

  late bool _availableOnly;
  final Map<String, Set<String>> _selectedByKey = {};

  late final TextEditingController _minField;
  late final TextEditingController _maxField;

  @override
  void initState() {
    super.initState();
    _availableOnly = widget.initialAvailableOnly;
    for (final section in _kAttributeSections) {
      final initial = widget.initialAttributes[section.queryKey];
      _selectedByKey[section.queryKey] = {if (initial != null) ...initial};
    }
    _minField = TextEditingController();
    _maxField = TextEditingController();
    _loadHighestPrice();
  }

  @override
  void dispose() {
    _minField.dispose();
    _maxField.dispose();
    super.dispose();
  }

  Future<void> _loadHighestPrice() async {
    setState(() => _loadingPrice = true);
    final max = await ProductService.getHighestPrice(
      categoryId: widget.categoryId,
      brandId: widget.brandId,
    );

    final safeMax = max > 0 ? max : 0.0;
    final initMin = widget.initialMinPrice?.toDouble() ?? 0.0;
    final initMax = widget.initialMaxPrice?.toDouble() ?? safeMax;

    final minClamped = initMin.clamp(0, safeMax);
    final maxClamped = initMax.clamp(minClamped, safeMax);

    final snappedStart = PriceRangeFilterHelper.snapToStep(
      minClamped.toDouble(),
    );
    final snappedEnd = PriceRangeFilterHelper.snapToStep(maxClamped.toDouble());

    setState(() {
      _loadingPrice = false;
      _maxAvailablePrice = safeMax;
      _selectedRange = RangeValues(snappedStart, snappedEnd);
      _syncMoneyFieldsToRange();
    });
  }

  void _syncMoneyFieldsToRange() {
    _minField.text = PriceRangeFilterHelper.formatVnPrice(_selectedRange.start);
    _maxField.text = PriceRangeFilterHelper.formatVnPrice(_selectedRange.end);
  }

  void _applyParsedFieldsToRange() {
    final minD =
        PriceRangeFilterHelper.parseLooseMoneyToDecimal(_minField.text) ??
        Decimal.zero;
    final maxD =
        PriceRangeFilterHelper.parseLooseMoneyToDecimal(_maxField.text) ??
        Decimal.zero;
    var minV = minD.toDouble();
    var maxV = maxD.toDouble();
    minV = minV.clamp(0.0, _maxAvailablePrice);
    maxV = maxV.clamp(0.0, _maxAvailablePrice);
    if (maxV < minV) {
      final t = minV;
      minV = maxV;
      maxV = t;
    }
    final snappedStart = PriceRangeFilterHelper.snapToStep(
      minV,
    ).clamp(0.0, _maxAvailablePrice);
    final snappedEnd = PriceRangeFilterHelper.snapToStep(
      maxV,
    ).clamp(snappedStart, _maxAvailablePrice);
    setState(() {
      _selectedRange = RangeValues(snappedStart, snappedEnd);
      _syncMoneyFieldsToRange();
    });
  }

  void _resetDraft() {
    setState(() {
      _availableOnly = false;
      for (final k in _selectedByKey.keys.toList()) {
        _selectedByKey[k] = {};
      }
      final safeMax = _maxAvailablePrice;
      _selectedRange = RangeValues(0, safeMax <= 0 ? 0 : safeMax);
      _syncMoneyFieldsToRange();
    });
  }

  void _submitApply() {
    final min = _selectedRange.start;
    final max = _selectedRange.end;
    final attributes = <String, List<String>>{};
    for (final section in _kAttributeSections) {
      final set = _selectedByKey[section.queryKey] ?? {};
      final ordered = <String>[
        for (final o in section.options)
          if (set.contains(o)) o,
        for (final s in set)
          if (!section.options.contains(s)) s,
      ];
      attributes[section.queryKey] = ordered;
    }
    widget.onApply(
      FilterSheetApply(
        priceRange: PriceRange(
          minPrice: Decimal.parse(min.toStringAsFixed(0)),
          maxPrice: Decimal.parse(max.toStringAsFixed(0)),
        ),
        availableOnly: _availableOnly,
        attributes: attributes,
      ),
    );
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.92;

    return SafeArea(
      top: false,
      child: Material(
        color: context.appColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: height,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Row(
                  children: [
                    const SizedBox(width: 40),
                    Expanded(
                      child: AppText(
                        text: tr('filter.title'),
                        style: context.appText.titleLarge,
                        fontWeight: FontWeight.w700,
                        color: context.appColors.textPrimary,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      tooltip: tr('filter.close'),
                      icon: const Icon(Icons.close_rounded),
                      color: context.appColors.textSecondary,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle(tr('filter.section.price')),
                      const SizedBox(height: 10),
                      _priceBlock(context),
                      const SizedBox(height: 20),
                      _sectionTitle(tr('filter.section.stockStatus')),
                      const SizedBox(height: 10),
                      _stockChip(context),
                      const SizedBox(height: 8),
                      for (final section in _kAttributeSections) ...[
                        const SizedBox(height: 16),
                        _sectionTitle(tr(section.title)),
                        const SizedBox(height: 10),
                        _chipWrap(section),
                      ],
                    ],
                  ),
                ),
              ),
              const Divider(height: 1, thickness: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        text: tr('filter.reset'),
                        color: context.appColors.surface,
                        textColor: context.appColors.textPrimary,
                        border: Border.all(
                          color: context.appColors.borderStrong,
                        ),
                        borderRadius: 12,
                        height: 50,
                        style: context.appText.titleMedium,
                        fontWeight: FontWeight.w700,
                        onTap: _resetDraft,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        text: tr('filter.apply'),
                        color: context.appColors.accent,
                        textColor: context.appColors.onAccent,
                        borderRadius: 12,
                        height: 50,
                        style: context.appText.titleMedium,
                        fontWeight: FontWeight.w700,
                        onTap: _submitApply,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return AppText(
      text: text,
      style: context.appText.bodyMedium,
      fontWeight: FontWeight.w700,
      color: context.appColors.textPrimary,
    );
  }

  Widget _priceBlock(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_loadingPrice)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: SizedBox(
                  height: 32,
                  width: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: context.appColors.accent,
                  ),
                ),
              ),
            )
          else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppText(
                  text: PriceRangeFilterHelper.formatVnPrice(0),
                  style: context.appText.bodySmall,
                  fontWeight: FontWeight.w600,
                  color: context.appColors.textSecondary,
                ),
                AppText(
                  text: PriceRangeFilterHelper.formatVnPrice(
                    _maxAvailablePrice,
                  ),
                  style: context.appText.bodySmall,
                  fontWeight: FontWeight.w600,
                  color: context.appColors.textSecondary,
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 6,
                rangeThumbShape: const RoundRangeSliderThumbShape(
                  enabledThumbRadius: 10,
                  disabledThumbRadius: 10,
                ),
              ),
              child: RangeSlider(
                values: _selectedRange,
                min: 0,
                max: _maxAvailablePrice <= 0 ? 1.0 : _maxAvailablePrice,
                activeColor: context.appColors.accent,
                inactiveColor: context.appColors.border,
                labels: RangeLabels(
                  PriceRangeFilterHelper.formatVnPrice(_selectedRange.start),
                  PriceRangeFilterHelper.formatVnPrice(_selectedRange.end),
                ),
                onChanged: (values) {
                  final snappedStart = PriceRangeFilterHelper.snapToStep(
                    values.start,
                  ).clamp(0.0, _maxAvailablePrice).toDouble();
                  final snappedEnd = PriceRangeFilterHelper.snapToStep(
                    values.end,
                  ).clamp(snappedStart, _maxAvailablePrice).toDouble();
                  setState(() {
                    _selectedRange = RangeValues(snappedStart, snappedEnd);
                    _syncMoneyFieldsToRange();
                  });
                },
              ),
            ),
            const SizedBox(height: 6),
            AppText(
              text: tr('filter.orEnterRange'),
              style: context.appText.bodySmall,
              fontWeight: FontWeight.w600,
              color: context.appColors.textSecondary,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _moneyField(_minField)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: AppText(
                    text: '—',
                    style: context.appText.titleMedium,
                    fontWeight: FontWeight.w600,
                    color: context.appColors.textMuted,
                  ),
                ),
                Expanded(child: _moneyField(_maxField)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _moneyField(TextEditingController c) {
    return TextField(
      controller: c,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      onEditingComplete: _applyParsedFieldsToRange,
      onSubmitted: (_) => _applyParsedFieldsToRange(),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[\d\.\s\u0111]')),
      ],
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: context.appColors.textPrimary,
      ),
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        filled: true,
        fillColor: context.appColors.surface,
        border: OutlineInputBorder(
          borderRadius: AppRadii.mdAll,
          borderSide: BorderSide(color: context.appColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.mdAll,
          borderSide: BorderSide(color: context.appColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.mdAll,
          borderSide: BorderSide(color: context.appColors.accent, width: 1.2),
        ),
      ),
    );
  }

  Widget _stockChip(BuildContext context) {
    final label = context.tr('productList.criteriaReady');
    final selected = _availableOnly;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _selectableChip(
          label: label,
          selected: selected,
          onTap: () => setState(() => _availableOnly = !_availableOnly),
        ),
      ],
    );
  }

  Widget _chipWrap(_AttrSection section) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: section.options
          .map(
            (label) => _selectableChip(
              label: filterOptionLabel(label),
              selected:
                  _selectedByKey[section.queryKey]?.contains(label) ?? false,
              onTap: () {
                setState(() {
                  final set = _selectedByKey.putIfAbsent(
                    section.queryKey,
                    () => {},
                  );
                  if (set.contains(label)) {
                    set.remove(label);
                  } else {
                    set.add(label);
                  }
                });
              },
            ),
          )
          .toList(),
    );
  }

  Widget _selectableChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(100),
          child: AnimatedContainer(
            duration: AppMotion.duration(context, AppMotion.fast),
            curve: AppMotion.curve,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
            decoration: BoxDecoration(
              color: selected
                  ? context.appColors.accent.withValues(alpha: 0.1)
                  : context.appColors.surface,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: selected
                    ? context.appColors.accent
                    : context.appColors.borderStrong,
                width: 1,
              ),
            ),
            child: AppText(
              text: label,
              style: context.appText.bodySmall,
              fontWeight: FontWeight.w600,
              color: selected
                  ? context.appColors.accent
                  : context.appColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

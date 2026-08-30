import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
// ============================================================
// THEME COLORS
// ============================================================

Color get kPrimary => ThemeController.to.accentColor.value;
const Color kDarkBg = Color(0xFF081C2D);
const Color kSecondaryBg = Color(0xFF0F4C5C);

// ============================================================
// EMI PLAN
// ============================================================

class EmiPlan {
  final String duration;
  final double interestRate;
  final double emiAmount;
  final bool noCost;

  const EmiPlan({
    required this.duration,
    required this.interestRate,
    required this.emiAmount,
    this.noCost = false,
  });
}

// ============================================================
// EMI BANK
// ============================================================

class EmiBank {
  final String name;
  final String logoAsset;
  final double? processingFee;
  final List<EmiPlan> plans;

  const EmiBank({
    required this.name,
    required this.logoAsset,
    this.processingFee,
    required this.plans,
  });
}

// ============================================================
// EMI SELECTION
// ============================================================

class EmiSelection {
  final EmiBank bank;
  final EmiPlan plan;

  const EmiSelection({
    required this.bank,
    required this.plan,
  });
}

// ============================================================
// EMI OPTIONS SHEET
// ============================================================

class EmiOptionsSheet extends StatefulWidget {
  final double productPrice;
  final List<EmiBank> banks;

  /// false = show all EMI plans
  /// true  = initially show only No Cost EMI
  final bool noCostOnly;

  const EmiOptionsSheet({
    super.key,
    required this.productPrice,
    required this.banks,
    this.noCostOnly = false,
  });

  // ============================================================
  // SHOW EMI SHEET
  // ============================================================

  static Future<EmiSelection?> show(
      BuildContext context, {
        required double productPrice,
        required List<EmiBank> banks,
        bool noCostOnly = false,
      }) {
    return showModalBottomSheet<EmiSelection>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(.55),
      builder: (_) {
        return EmiOptionsSheet(
          productPrice: productPrice,
          banks: banks,
          noCostOnly: noCostOnly,
        );
      },
    );
  }

  @override
  State<EmiOptionsSheet> createState() =>
      _EmiOptionsSheetState();
}

// ============================================================
// STATE
// ============================================================

class _EmiOptionsSheetState
    extends State<EmiOptionsSheet> {
  late bool _noCostOnly;

  int? _expandedIndex;

  EmiBank? _selectedBank;
  EmiPlan? _selectedPlan;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    _noCostOnly = widget.noCostOnly;
  }

  // ============================================================
  // THEME
  // ============================================================

  bool get _isDark =>
      Theme.of(context).brightness ==
          Brightness.dark;

  Color get _sheetBg =>
      _isDark ? kDarkBg : Colors.white;

  Color get _primaryText =>
      _isDark
          ? Colors.white
          : const Color(0xFF102A30);

  Color get _secondaryText =>
      _isDark
          ? Colors.white.withOpacity(.72)
          : const Color(0xFF557176);

  Color get _mutedText =>
      _isDark
          ? Colors.white.withOpacity(.52)
          : const Color(0xFF718C90);

  Color get _faintText =>
      _isDark
          ? Colors.white.withOpacity(.30)
          : const Color(0xFF9AAFB2);

  Color get _dividerColor =>
      _isDark
          ? Colors.white.withOpacity(.10)
          : const Color(0xFFE1ECEA);

  Color get _cardBg =>
      _isDark
          ? Colors.white.withOpacity(.055)
          : const Color(0xFFF6FAF9);

  Color get _cardBorder =>
      _isDark
          ? Colors.white.withOpacity(.07)
          : const Color(0xFFDCEAE8);

  // ============================================================
  // FILTER BANKS
  // ============================================================

  List<EmiBank> get _filteredBanks {
    if (!_noCostOnly) {
      return widget.banks;
    }

    return widget.banks
        .where(
          (bank) => bank.plans.any(
            (plan) => plan.noCost,
      ),
    )
        .map(
          (bank) {
        final noCostPlans = bank.plans
            .where(
              (plan) => plan.noCost,
        )
            .toList();

        return EmiBank(
          name: bank.name,
          logoAsset: bank.logoAsset,
          processingFee: bank.processingFee,
          plans: noCostPlans,
        );
      },
    )
        .toList();
  }

  // ============================================================
  // SELECT PLAN
  // ============================================================

  void _selectPlan(
      EmiBank bank,
      EmiPlan plan,
      ) {
    setState(() {
      final samePlan =
          _selectedBank?.name == bank.name &&
              _selectedPlan?.duration == plan.duration &&
              _selectedPlan?.emiAmount == plan.emiAmount &&
              _selectedPlan?.interestRate ==
                  plan.interestRate &&
              _selectedPlan?.noCost == plan.noCost;

      if (samePlan) {
        _selectedBank = null;
        _selectedPlan = null;
      } else {
        _selectedBank = bank;
        _selectedPlan = plan;
      }
    });
  }

  // ============================================================
  // CONFIRM
  // ============================================================

  void _confirm() {
    final bank = _selectedBank;
    final plan = _selectedPlan;

    if (bank == null || plan == null) {
      return;
    }

    Navigator.of(context).pop(
      EmiSelection(
        bank: bank,
        plan: plan,
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: .76,
      minChildSize: .42,
      maxChildSize: .94,
      expand: false,
      builder: (
          context,
          scrollController,
          ) {
        return Container(
          decoration: BoxDecoration(
            color: _sheetBg,
            borderRadius:
            const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.25),
                blurRadius: 25,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildDragHandle(),

              _buildHeader(),

              _buildNoCostToggle(),

              Divider(
                height: 1,
                color: _dividerColor,
              ),

              Expanded(
                child: _buildBankList(
                  scrollController,
                ),
              ),

              if (_selectedPlan != null)
                _buildConfirmBar(),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // DRAG HANDLE
  // ============================================================

  Widget _buildDragHandle() {
    return Padding(
      padding: const EdgeInsets.only(
        top: 10,
        bottom: 2,
      ),
      child: Container(
        width: 42,
        height: 4,
        decoration: BoxDecoration(
          color: _faintText,
          borderRadius:
          BorderRadius.circular(10),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        12,
        12,
        8,
      ),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: kPrimary.withOpacity(.12),
              borderRadius:
              BorderRadius.circular(11),
            ),
            child: Icon(
              Icons.credit_card_rounded,
              color: kPrimary,
              size: 21,
            ),
          ),

          const SizedBox(width: 11),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  _noCostOnly
                      ? 'no_cost_emi'.tr
                      : 'emi_options'.tr,
                  style: TextStyle(
                    color: _primaryText,
                    fontSize: 18,
                    fontWeight:
                    FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  'Product price \$${widget.productPrice.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: _mutedText,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: Icon(
              Icons.close_rounded,
              color: _secondaryText,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // NO COST EMI TOGGLE
  // ============================================================

  Widget _buildNoCostToggle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        8,
        20,
        12,
      ),
      child: Container(
        padding:
        const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius:
          BorderRadius.circular(13),
          border: Border.all(
            color: _cardBorder,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 31,
              height: 31,
              decoration: BoxDecoration(
                color:
                kPrimary.withOpacity(.12),
                borderRadius:
                BorderRadius.circular(9),
              ),
              child: Icon(
                Icons.percent_rounded,
                color: kPrimary,
                size: 17,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    'no_cost_emi'.tr,
                    style: TextStyle(
                      color: _primaryText,
                      fontSize: 13,
                      fontWeight:
                      FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    'show_only_zero_interest'.tr,
                    style: TextStyle(
                      color: _mutedText,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),

            Switch.adaptive(
              value: _noCostOnly,
              activeColor: kPrimary,
              activeTrackColor:
              kPrimary.withOpacity(.30),
              onChanged: (value) {
                setState(() {
                  _noCostOnly = value;

                  _expandedIndex = null;

                  // Clear selection because
                  // available plans changed.
                  _selectedBank = null;
                  _selectedPlan = null;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BANK LIST
  // ============================================================

  Widget _buildBankList(
      ScrollController controller,
      ) {
    final banks = _filteredBanks;

    if (banks.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.separated(
      controller: controller,
      physics:
      const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        16,
        8,
        16,
        20,
      ),
      itemCount: banks.length,
      separatorBuilder: (_, __) {
        return Divider(
          height: 1,
          color: _dividerColor,
        );
      },
      itemBuilder: (
          context,
          index,
          ) {
        final bank = banks[index];

        final expanded =
            _expandedIndex == index;

        return Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius:
              BorderRadius.circular(12),
              onTap: () {
                setState(() {
                  _expandedIndex =
                  expanded
                      ? null
                      : index;
                });
              },
              child: Padding(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    _buildBankLogo(bank),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            bank.name,
                            maxLines: 1,
                            overflow:
                            TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _primaryText,
                              fontSize: 14.5,
                              fontWeight:
                              FontWeight.w600,
                            ),
                          ),

                          if (bank.processingFee !=
                              null)
                            Padding(
                              padding:
                              const EdgeInsets.only(
                                top: 3,
                              ),
                              child: Text(
                                'Processing Fee \$${bank.processingFee!.toStringAsFixed(0)}',
                                maxLines: 1,
                                overflow:
                                TextOverflow.ellipsis,
                                style:
                                const TextStyle(
                                  color:
                                  Color(0xFFE05A5A),
                                  fontSize: 11,
                                  fontWeight:
                                  FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    AnimatedRotation(
                      turns:
                      expanded ? .5 : 0,
                      duration:
                      const Duration(
                        milliseconds: 220,
                      ),
                      child: Icon(
                        Icons
                            .keyboard_arrow_down_rounded,
                        color: _mutedText,
                        size: 23,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            AnimatedCrossFade(
              firstChild:
              const SizedBox.shrink(),
              secondChild:
              _buildPlanList(bank),
              crossFadeState: expanded
                  ? CrossFadeState
                  .showSecond
                  : CrossFadeState
                  .showFirst,
              duration:
              const Duration(
                milliseconds: 220,
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // BANK LOGO
  // ============================================================

  Widget _buildBankLogo(
      EmiBank bank,
      ) {
    final logo =
    bank.logoAsset.trim();

    if (logo.isEmpty) {
      return _bankFallbackIcon();
    }

    final isNetwork =
        logo.startsWith('http://') ||
            logo.startsWith('https://');

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: _isDark
            ? Colors.white.withOpacity(.08)
            : Colors.white,
        borderRadius:
        BorderRadius.circular(9),
        border: Border.all(
          color: _cardBorder,
        ),
      ),
      clipBehavior:
      Clip.antiAlias,
      child: isNetwork
          ? Image.network(
        logo,
        fit: BoxFit.contain,
        errorBuilder: (
            context,
            error,
            stackTrace,
            ) {
          return _bankFallbackIcon();
        },
      )
          : Image.asset(
        logo,
        fit: BoxFit.contain,
        errorBuilder: (
            context,
            error,
            stackTrace,
            ) {
          return _bankFallbackIcon();
        },
      ),
    );
  }

  // ============================================================
  // FALLBACK BANK ICON
  // ============================================================

  Widget _bankFallbackIcon() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: _isDark
            ? kSecondaryBg
            : const Color(0xFFEAF5F3),
        borderRadius:
        BorderRadius.circular(9),
      ),
      child: Icon(
        Icons.account_balance_rounded,
        color: _isDark
            ? Colors.white54
            : const Color(0xFF5C777A),
        size: 20,
      ),
    );
  }

  // ============================================================
  // PLAN LIST
  // ============================================================

  Widget _buildPlanList(
      EmiBank bank,
      ) {
    return Container(
      margin: const EdgeInsets.only(
        left: 4,
        right: 4,
        bottom: 13,
      ),
      padding:
      const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius:
        BorderRadius.circular(13),
        border: Border.all(
          color: _cardBorder,
        ),
      ),
      child: Column(
        children: bank.plans.map(
              (plan) {
            final selected =
                _selectedBank?.name ==
                    bank.name &&
                    _selectedPlan?.duration ==
                        plan.duration &&
                    _selectedPlan?.emiAmount ==
                        plan.emiAmount &&
                    _selectedPlan?.interestRate ==
                        plan.interestRate &&
                    _selectedPlan?.noCost ==
                        plan.noCost;

            return InkWell(
              borderRadius:
              BorderRadius.circular(10),
              onTap: () {
                _selectPlan(
                  bank,
                  plan,
                );
              },
              child: AnimatedContainer(
                duration:
                const Duration(
                  milliseconds: 180,
                ),
                margin:
                const EdgeInsets.symmetric(
                  vertical: 3,
                ),
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? kPrimary
                      .withOpacity(.12)
                      : Colors.transparent,
                  borderRadius:
                  BorderRadius.circular(10),
                  border: Border.all(
                    color: selected
                        ? kPrimary
                        : Colors.transparent,
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      selected
                          ? Icons
                          .radio_button_checked_rounded
                          : Icons
                          .radio_button_unchecked_rounded,
                      color: selected
                          ? kPrimary
                          : _faintText,
                      size: 19,
                    ),

                    const SizedBox(width: 9),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            plan.duration,
                            style: TextStyle(
                              color:
                              _primaryText,
                              fontSize: 13,
                              fontWeight:
                              FontWeight.w600,
                            ),
                          ),

                          const SizedBox(
                            height: 3,
                          ),

                          Text(
                            plan.noCost
                                ? 'no_interest'.tr
                                : '${plan.interestRate.toStringAsFixed(1)}% p.a.',
                            style: TextStyle(
                              color: plan.noCost
                                  ? kPrimary
                                  : _mutedText,
                              fontSize: 11.5,
                              fontWeight:
                              plan.noCost
                                  ? FontWeight
                                  .w600
                                  : FontWeight
                                  .normal,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (plan.noCost)
                      Container(
                        margin:
                        const EdgeInsets.only(
                          right: 7,
                        ),
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration:
                        BoxDecoration(
                          color:
                          kPrimary
                              .withOpacity(.13),
                          borderRadius:
                          BorderRadius.circular(5),
                        ),
                        child: Text(
                          'no_cost'.tr,
                          style: TextStyle(
                            color: kPrimary,
                            fontSize: 10,
                            fontWeight:
                            FontWeight.w700,
                          ),
                        ),
                      ),

                    Text(
                      '\$${plan.emiAmount.toStringAsFixed(0)}',
                      style: TextStyle(
                        color: _primaryText,
                        fontSize: 13,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),

                    const SizedBox(width: 2),

                    Text(
                      '/mo',
                      style: TextStyle(
                        color: _mutedText,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ).toList(),
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding:
        const EdgeInsets.all(30),
        child: Column(
          mainAxisSize:
          MainAxisSize.min,
          children: [
            Container(
              width: 62,
              height: 62,
              decoration:
              BoxDecoration(
                color:
                kPrimary.withOpacity(.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons
                    .credit_card_off_outlined,
                color: kPrimary,
                size: 28,
              ),
            ),

            const SizedBox(height: 15),

            Text(
              _noCostOnly
                  ? 'no_cost_emi_available'.tr
                  : 'no_emi_options_available'.tr,
              textAlign:
              TextAlign.center,
              style: TextStyle(
                color: _primaryText,
                fontSize: 15,
                fontWeight:
                FontWeight.w600,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              _noCostOnly
                  ? 'try_turning_off_no_cost_filter'.tr
                  : 'please_try_again_later'.tr,
              textAlign:
              TextAlign.center,
              style: TextStyle(
                color: _mutedText,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // CONFIRM BAR
  // ============================================================

  Widget _buildConfirmBar() {
    final plan = _selectedPlan!;
    final bank = _selectedBank!;

    return SafeArea(
      top: false,
      child: Container(
        padding:
        const EdgeInsets.fromLTRB(
          16,
          10,
          16,
          14,
        ),
        decoration: BoxDecoration(
          color: _sheetBg,
          border: Border(
            top: BorderSide(
              color: _dividerColor,
            ),
          ),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 51,
          child: ElevatedButton(
            onPressed: _confirm,
            style:
            ElevatedButton.styleFrom(
              backgroundColor: kPrimary,
              foregroundColor:
              Colors.black,
              elevation: 0,
              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(13),
              ),
            ),
            child: Row(
              mainAxisAlignment:
              MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons
                      .check_circle_outline_rounded,
                  size: 19,
                  color: Colors.black,
                ),

                const SizedBox(width: 7),

                Flexible(
                  child: Text(
                    'Confirm \$${plan.emiAmount.toStringAsFixed(0)}/mo · ${bank.name}',
                    maxLines: 1,
                    overflow:
                    TextOverflow.ellipsis,
                    style:
                    const TextStyle(
                      color: Colors.black,
                      fontSize: 13.5,
                      fontWeight:
                      FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
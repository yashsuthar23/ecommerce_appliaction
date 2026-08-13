import 'package:flutter/material.dart';

// Theme colors — match existing eMart design system
const Color kPrimary = Color(0xFF19C5B8);
const Color kDarkBg = Color(0xFF081C2D);
const Color kSecondaryBg = Color(0xFF0F4C5C);

class EmiPlan {
  final String duration; // e.g. "3 months"
  final double interestRate;
  final double emiAmount;
  final bool noCost;

  EmiPlan({
    required this.duration,
    required this.interestRate,
    required this.emiAmount,
    this.noCost = false,
  });
}

class EmiBank {
  final String name;
  final String logoAsset; // asset path or network icon url
  final double? processingFee; // null = no processing fee
  final List<EmiPlan> plans;

  EmiBank({
    required this.name,
    required this.logoAsset,
    this.processingFee,
    required this.plans,
  });
}

/// Returned to the caller when the user taps "Confirm Plan", so the
/// payment/checkout flow can actually apply the chosen EMI instead of
/// this sheet being purely informational.
class EmiSelection {
  final EmiBank bank;
  final EmiPlan plan;

  EmiSelection({required this.bank, required this.plan});
}

class EmiOptionsSheet extends StatefulWidget {
  final double productPrice;
  final List<EmiBank> banks;

  const EmiOptionsSheet({
    super.key,
    required this.productPrice,
    required this.banks,
  });

  /// Returns the user's selected [EmiSelection], or null if they closed
  /// the sheet without confirming a plan.
  static Future<EmiSelection?> show(
      BuildContext context, {
        required double productPrice,
        required List<EmiBank> banks,
      }) {
    return showModalBottomSheet<EmiSelection>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EmiOptionsSheet(productPrice: productPrice, banks: banks),
    );
  }

  @override
  State<EmiOptionsSheet> createState() => _EmiOptionsSheetState();
}

class _EmiOptionsSheetState extends State<EmiOptionsSheet> {
  bool _noCostOnly = false;

  // Which bank card is expanded — index into _filteredBanks.
  int? _expandedIndex;

  // Currently chosen plan, so the user can actually confirm an EMI
  // option instead of just browsing them.
  EmiBank? _selectedBank;
  EmiPlan? _selectedPlan;

  List<EmiBank> get _filteredBanks {
    if (!_noCostOnly) return widget.banks;
    return widget.banks.where((b) => b.plans.any((p) => p.noCost)).toList();
  }

  void _selectPlan(EmiBank bank, EmiPlan plan) {
    setState(() {
      final alreadySelected = _selectedBank == bank && _selectedPlan == plan;
      _selectedBank = alreadySelected ? null : bank;
      _selectedPlan = alreadySelected ? null : plan;
    });
  }

  void _confirm() {
    if (_selectedBank == null || _selectedPlan == null) return;
    Navigator.pop(
      context,
      EmiSelection(bank: _selectedBank!, plan: _selectedPlan!),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: kDarkBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              _buildHeader(),
              _buildNoCostToggle(),
              const Divider(color: Colors.white12, height: 1),
              Expanded(child: _buildBankList(scrollController)),
              if (_selectedPlan != null) _buildConfirmBar(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'EMI Options',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white70),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildNoCostToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "View only 'No Cost EMI' options",
            style: TextStyle(color: Colors.white70, fontSize: 13.5),
          ),
          Switch(
            value: _noCostOnly,
            activeColor: kPrimary,
            onChanged: (v) {
              setState(() {
                _noCostOnly = v;
                _expandedIndex = null;
                if (_selectedBank != null &&
                    !_filteredBanks.contains(_selectedBank)) {
                  _selectedBank = null;
                  _selectedPlan = null;
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBankList(ScrollController controller) {
    final banks = _filteredBanks;
    if (banks.isEmpty) {
      return const Center(
        child: Text(
          'No EMI options available',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }
    return ListView.separated(
      controller: controller,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: banks.length,
      separatorBuilder: (_, __) =>
      const Divider(color: Colors.white12, height: 1),
      itemBuilder: (context, index) {
        final bank = banks[index];
        final isExpanded = _expandedIndex == index;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () =>
                  setState(() => _expandedIndex = isExpanded ? null : index),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: bank.logoAsset.isNotEmpty
                          ? Image.asset(
                        bank.logoAsset,
                        width: 36,
                        height: 36,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _bankFallbackIcon(),
                      )
                          : _bankFallbackIcon(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bank.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (bank.processingFee != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                'Processing Fee of ₹${bank.processingFee!.toStringAsFixed(0)} by Bank',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFFE05A5A),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: Colors.white54,
                    ),
                  ],
                ),
              ),
            ),
            if (isExpanded) _buildPlanList(bank),
          ],
        );
      },
    );
  }

  Widget _bankFallbackIcon() {
    return Container(
      width: 36,
      height: 36,
      color: kSecondaryBg,
      child: const Icon(
        Icons.account_balance,
        color: Colors.white54,
        size: 18,
      ),
    );
  }

  Widget _buildPlanList(EmiBank bank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kSecondaryBg.withOpacity(0.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: bank.plans.map((plan) {
          final isSelected = _selectedBank == bank && _selectedPlan == plan;
          return InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _selectPlan(bank, plan),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? kPrimary.withOpacity(0.12) : null,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? kPrimary : Colors.transparent,
                  width: 1.2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: isSelected ? kPrimary : Colors.white38,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${plan.duration} · ${plan.interestRate.toStringAsFixed(1)}% p.a.',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      if (plan.noCost)
                        Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: kPrimary.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'No Cost',
                            style: TextStyle(
                              color: kPrimary,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      Text(
                        '₹${plan.emiAmount.toStringAsFixed(0)}/month',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildConfirmBar() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _confirm,
            child: Text(
              'Confirm ₹${_selectedPlan!.emiAmount.toStringAsFixed(0)}/mo · ${_selectedBank!.name}',
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
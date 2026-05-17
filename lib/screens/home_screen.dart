import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import '../services/storage_service.dart';
import '../theme/colors.dart';
import '../widgets/hero_balance_card.dart';
import '../widgets/entry_card.dart';
import '../widgets/add_entry_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _storage = StorageService();

  List<Entry> _debitori = [];
  List<Entry> _debiti   = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(() => setState(() {}));
    _loadData();
  }

  Future<void> _loadData() async {
    final d1 = await _storage.loadDebitori();
    final d2 = await _storage.loadDebiti();
    if (mounted) {
      setState(() {
        _debitori = d1;
        _debiti   = d2;
        _loading  = false;
      });
    }
  }

  Future<void> _addEntry(Entry e) async {
    if (_tabController.index == 0) {
      setState(() => _debitori.insert(0, e));
      await _storage.saveDebitori(_debitori);
    } else {
      setState(() => _debiti.insert(0, e));
      await _storage.saveDebiti(_debiti);
    }
  }

  Future<void> _deleteEntry(String id) async {
    if (_tabController.index == 0) {
      setState(() => _debitori.removeWhere((e) => e.id == id));
      await _storage.saveDebitori(_debitori);
    } else {
      setState(() => _debiti.removeWhere((e) => e.id == id));
      await _storage.saveDebiti(_debiti);
    }
  }

  void _showAddSheet() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddEntrySheet(
        isDebitor: _tabController.index == 0,
        onAdd: _addEntry,
      ),
    );
  }

  bool get _isDebitori => _tabController.index == 0;
  List<Entry> get _currentList => _isDebitori ? _debitori : _debiti;
  double get _totalDebitori =>
      _debitori.fold(0, (s, e) => s + e.amount);
  double get _totalDebiti =>
      _debiti.fold(0, (s, e) => s + e.amount);
  double get _currentTotal =>
      _currentList.fold(0, (s, e) => s + e.amount);

  String _fmt(double v) =>
      NumberFormat.currency(locale: 'it_IT', symbol: '€').format(v);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.purple))
            : SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Top bar ──
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Row(
                        children: [
                          // Logo pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.purpleDim,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: AppColors.purple.withOpacity(0.25)),
                            ),
                            child: Text(
                              '🤝',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                          const SizedBox(width: 10),
                          RichText(
                            text: TextSpan(
                              style: GoogleFonts.dmSans(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text,
                                letterSpacing: -0.4,
                              ),
                              children: [
                                const TextSpan(text: 'Borrow'),
                                TextSpan(
                                  text: 'Buddy',
                                  style: TextStyle(
                                      color: AppColors.purple),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          // Avatar button
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.s3,
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: AppColors.border2),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'A',
                              style: GoogleFonts.dmSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.purple,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── Hero balance ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: HeroBalanceCard(
                        totalDebitori: _totalDebitori,
                        totalDebiti: _totalDebiti,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── Tabs ──
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          _TabBtn(
                            label: 'Debitori',
                            count: _debitori.length,
                            active: _isDebitori,
                            badgeColor: AppColors.green,
                            badgeBg: AppColors.greenDim,
                            onTap: () => _tabController.animateTo(0),
                          ),
                          const SizedBox(width: 8),
                          _TabBtn(
                            label: 'Debiti',
                            count: _debiti.length,
                            active: !_isDebitori,
                            badgeColor: AppColors.red,
                            badgeBg: AppColors.redDim,
                            onTap: () => _tabController.animateTo(1),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ── List ──
                    Expanded(
                      child: _currentList.isEmpty
                          ? _EmptyState(isDebitori: _isDebitori)
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                  20, 0, 20, 100),
                              itemCount: _currentList.length + 1,
                              itemBuilder: (ctx, i) {
                                if (i == _currentList.length) {
                                  return Padding(
                                    padding:
                                        const EdgeInsets.only(top: 12),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.end,
                                      children: [
                                        Text(
                                          'Totale ',
                                          style: GoogleFonts.dmSans(
                                            fontSize: 12,
                                            color: AppColors.text3,
                                          ),
                                        ),
                                        Text(
                                          '${_isDebitori ? '+' : '-'}${_fmt(_currentTotal)}',
                                          style: GoogleFonts.dmSans(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: _isDebitori
                                                ? AppColors.green
                                                : AppColors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                                final entry = _currentList[i];
                                return Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 8),
                                  child: EntryCard(
                                    entry: entry,
                                    isDebitor: _isDebitori,
                                    onDelete: () =>
                                        _deleteEntry(entry.id),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
        floatingActionButton: FloatingActionButton(
          onPressed: _showAddSheet,
          backgroundColor: AppColors.purple,
          foregroundColor: AppColors.bg,
          elevation: 0,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.add_rounded, size: 28),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

// ── Custom tab button ──
class _TabBtn extends StatelessWidget {
  final String label;
  final int count;
  final bool active;
  final Color badgeColor;
  final Color badgeBg;
  final VoidCallback onTap;

  const _TabBtn({
    required this.label,
    required this.count,
    required this.active,
    required this.badgeColor,
    required this.badgeBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.s3 : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? AppColors.border2 : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: active ? AppColors.text : AppColors.text3,
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 1),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$count',
                    style: GoogleFonts.dmMono(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty state ──
class _EmptyState extends StatelessWidget {
  final bool isDebitori;
  const _EmptyState({required this.isDebitori});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.s2,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border2),
            ),
            alignment: Alignment.center,
            child: Text(
              isDebitori ? '👤' : '💳',
              style: const TextStyle(fontSize: 28),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isDebitori
                ? 'Nessun debitore'
                : 'Nessun debito',
            style: GoogleFonts.dmSans(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.text2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tocca + per aggiungere',
            style: GoogleFonts.dmSans(
                fontSize: 13, color: AppColors.text3),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/godam_repository.dart';
import '../widgets/godam_menu_drawer.dart';
import '../widgets/home_shell_chrome.dart';
import 'dashboard_screen.dart';
import 'empty_state_page.dart';
import 'record_form_screen.dart';
import 'record_tab_page.dart';

/// Main navigation shell for dashboard, inventory, expenses, and sales.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.repository, this.userName, this.shopName});

  final GodamRepository? repository;
  final String? userName;
  final String? shopName;
  static const routeName = '/home';
  static const bottomNavigationKey = ValueKey('home-bottom-navigation');
  static ValueKey<String> tabKey(int index) => ValueKey('home-tab-$index');

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _dataRevision = ValueNotifier<int>(0);
  late final GodamRepository _repository =
      widget.repository ?? GodamRepository();
  int _selectedTab = 0;

  @override
  void dispose() {
    _dataRevision.dispose();
    super.dispose();
  }

  Future<void> _addItem() async {
    await _openRecordForm(RecordFormKind.item);
  }

  Future<void> _addSale() async {
    await _openRecordForm(RecordFormKind.sale);
  }

  Future<void> _openRecordForm(RecordFormKind kind) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RecordFormScreen(kind: kind, repository: _repository),
      ),
    );
    if (!mounted || saved != true) return;
    _dataRevision.value++;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('با موفقیت ذخیره شد.')));
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: godamHomeSystemUiStyle(),
    child: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: const Color(0xFFFBFAF6),
        drawer: const GodamMenuDrawer(),
        drawerScrimColor: const Color(0xB31C1A15),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              HomeShellHeader(
                onMenu: () => _scaffoldKey.currentState?.openDrawer(),
              ),
              Expanded(
                child: IndexedStack(
                  index: _selectedTab,
                  children: [
                    DashboardScreen(
                      repository: _repository,
                      revision: _dataRevision,
                      onAddItem: _addItem,
                      onAddSale: _addSale,
                      onViewActivity: (kind) => setState(
                        () => _selectedTab = kind == 'expense' ? 2 : 3,
                      ),
                      userName: widget.userName,
                    ),
                    RecordTabPage(
                      kind: EmptyStateKind.inventory,
                      repository: _repository,
                      revision: _dataRevision,
                      onChanged: () => _dataRevision.value++,
                    ),
                    RecordTabPage(
                      kind: EmptyStateKind.expenses,
                      repository: _repository,
                      revision: _dataRevision,
                      onChanged: () => _dataRevision.value++,
                    ),
                    RecordTabPage(
                      kind: EmptyStateKind.sales,
                      repository: _repository,
                      revision: _dataRevision,
                      onChanged: () => _dataRevision.value++,
                    ),
                  ],
                ),
              ),
              HomeShellNavigation(
                selectedIndex: _selectedTab,
                onSelected: (index) => setState(() => _selectedTab = index),
                navigationKey: HomeScreen.bottomNavigationKey,
                tabKeyBuilder: HomeScreen.tabKey,
              ),
              const SizedBox(height: 22),
            ],
          ),
        ),
      ),
    ),
  );
}

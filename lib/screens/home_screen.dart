import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/school_model.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../widgets/filter_bar.dart';
import '../widgets/school_card.dart';
import '../widgets/search_bar.dart';
import 'school_detail_screen.dart';

class SchoolProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<School> schools = [];
  bool isLoading = false;
  String? errorMessage;

  String search = '';
  String location = 'All Locations';
  String board = 'All Boards';
  int? minFees;
  int? maxFees;

  Future<void> loadSchools() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      schools = await _apiService.fetchSchools(
        search: search,
        location: location,
        board: board,
        minFees: minFees,
        maxFees: maxFees,
      );
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void updateSearch(String value) {
    search = value;
    loadSchools();
  }

  void updateLocation(String? value) {
    location = value ?? 'All Locations';
    loadSchools();
  }

  void updateBoard(String? value) {
    board = value ?? 'All Boards';
    loadSchools();
  }

  void updateFees({int? selectedMinFees, int? selectedMaxFees}) {
    minFees = selectedMinFees;
    maxFees = selectedMaxFees;
    loadSchools();
  }

  void clearFilters() {
    search = '';
    location = 'All Locations';
    board = 'All Boards';
    minFees = null;
    maxFees = null;
    loadSchools();
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _minFeesController = TextEditingController();
  final _maxFeesController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _minFeesController.dispose();
    _maxFeesController.dispose();
    super.dispose();
  }

  void _debounced(VoidCallback action) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), action);
  }

  int? _parseFees(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : int.tryParse(value);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SchoolProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        centerTitle: false,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Header(),
                  const SizedBox(height: 20),
                  SchoolSearchBar(
                    controller: _searchController,
                    onChanged: (value) => _debounced(() {
                      context.read<SchoolProvider>().updateSearch(value);
                    }),
                  ),
                  const SizedBox(height: 16),
                  FilterBar(
                    selectedLocation: provider.location,
                    selectedBoard: provider.board,
                    minFeesController: _minFeesController,
                    maxFeesController: _maxFeesController,
                    onLocationChanged: (value) {
                      provider.updateLocation(value);
                    },
                    onBoardChanged: (value) {
                      provider.updateBoard(value);
                    },
                    onFeesChanged: () => _debounced(() {
                      provider.updateFees(
                        selectedMinFees: _parseFees(_minFeesController),
                        selectedMaxFees: _parseFees(_maxFeesController),
                      );
                    }),
                    onClear: () {
                      _searchController.clear();
                      _minFeesController.clear();
                      _maxFeesController.clear();
                      provider.clearFilters();
                    },
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: _SchoolContent(
                      provider: provider,
                      onRetry: provider.loadSchools,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Find the right school',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 30,
            fontWeight: FontWeight.w900,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Browse schools by city, board, and yearly fee range.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 16),
        ),
      ],
    );
  }
}

class _SchoolContent extends StatelessWidget {
  const _SchoolContent({required this.provider, required this.onRetry});

  final SchoolProvider provider;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return _MessageState(
        icon: Icons.wifi_off,
        title: 'Could not load schools',
        message: provider.errorMessage!,
        actionLabel: 'Try Again',
        onAction: onRetry,
      );
    }

    if (provider.schools.isEmpty) {
      return const _MessageState(
        icon: Icons.search_off,
        title: 'No schools found',
        message: 'Try changing the search text or filters.',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1000 ? 3 : (width >= 680 ? 2 : 1);

        return GridView.builder(
          itemCount: provider.schools.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 18,
            crossAxisSpacing: 18,
            childAspectRatio: columns == 1 ? 0.82 : 0.78,
          ),
          itemBuilder: (context, index) {
            final school = provider.schools[index];
            return SchoolCard(
              school: school,
              onViewDetails: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SchoolDetailScreen(schoolId: school.id),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 420,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.primary),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../config/theme.dart';
import '../config/routes.dart';
import '../providers/routine_provider.dart';
import '../providers/notification_provider.dart';
import '../widgets/routine_card.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/filter_dropdown.dart';
import '../data/static_data.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverToBoxAdapter(
                child: _buildHeader(context),
              ),
              SliverToBoxAdapter(
                child: _buildSearchAndFilters(context),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverAppBarDelegate(
                  TabBar(
                    controller: _tabController,
                    tabs: const [
                      Tab(text: 'My Routines'),
                      Tab(text: 'Discover'),
                    ],
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildMyRoutinesTab(context),
              _buildDiscoverTab(context),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).pushNamed(AppRoutes.routineBuilder);
        },
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Routine'),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, Beautiful! ✨',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Ready for your skincare routine?',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          Consumer<NotificationProvider>(
            builder: (context, provider, _) {
              return Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.cardShadow,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IconButton(
                      onPressed: () {
                        Navigator.of(context).pushNamed(AppRoutes.notifications);
                      },
                      icon: const Icon(
                        Icons.notifications_rounded,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  if (provider.unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppTheme.errorColor,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          provider.unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(BuildContext context) {
    return Consumer<RoutineProvider>(
      builder: (context, provider, _) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              SearchBarWidget(
                controller: _searchController,
                onChanged: (value) {
                  provider.setSearchQuery(value);
                },
                onClear: () {
                  _searchController.clear();
                  provider.setSearchQuery('');
                },
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterDropdown(
                      hint: 'Skin Type',
                      value: provider.selectedSkinType,
                      items: StaticData.skinTypes,
                      onChanged: (value) {
                        provider.setSkinTypeFilter(value);
                      },
                    ),
                    const SizedBox(width: 12),
                    FilterDropdown(
                      hint: 'Concern',
                      value: provider.selectedConcern,
                      items: StaticData.skinConcerns,
                      onChanged: (value) {
                        provider.setConcernFilter(value);
                      },
                    ),
                    const SizedBox(width: 12),
                    FilterDropdown(
                      hint: 'Type',
                      value: provider.selectedRoutineType,
                      items: StaticData.routineTypes,
                      onChanged: (value) {
                        provider.setRoutineTypeFilter(value);
                      },
                    ),
                    if (provider.selectedSkinType != null ||
                        provider.selectedConcern != null ||
                        provider.selectedRoutineType != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: ActionChip(
                          label: const Text('Clear'),
                          onPressed: () {
                            provider.clearFilters();
                            _searchController.clear();
                          },
                          backgroundColor: AppTheme.secondaryColor.withOpacity(0.3),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMyRoutinesTab(BuildContext context) {
    return Consumer<RoutineProvider>(
      builder: (context, provider, _) {
        final routines = provider.myRoutines;

        if (routines.isEmpty) {
          return _buildEmptyState(
            context,
            'No routines yet!',
            'Create your first skincare routine to get started on your glow journey.',
            Icons.spa_rounded,
          );
        }

        return AnimationLimiter(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            itemCount: routines.length,
            itemBuilder: (context, index) {
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: RoutineCard(
                      routine: routines[index],
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.routineDetail,
                          arguments: routines[index],
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildDiscoverTab(BuildContext context) {
    return Consumer<RoutineProvider>(
      builder: (context, provider, _) {
        final routines = provider.discoverRoutines;

        if (routines.isEmpty) {
          return _buildEmptyState(
            context,
            'No routines found',
            'Try adjusting your filters to discover more routines.',
            Icons.search_off_rounded,
          );
        }

        return AnimationLimiter(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            itemCount: routines.length,
            itemBuilder: (context, index) {
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: RoutineCard(
                      routine: routines[index],
                      isDiscover: true,
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.routineDetail,
                          arguments: routines[index],
                        );
                      },
                      onAddToMine: () {
                        provider.addRoutineFromDiscover(routines[index]);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Routine added to My Routines!'),
                            backgroundColor: AppTheme.primaryColor,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppTheme.accentColor,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Icon(
                icon,
                size: 60,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: AppTheme.backgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
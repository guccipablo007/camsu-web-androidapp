import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camsu_app/features/auth/providers/auth_provider.dart';
import 'package:camsu_app/features/auth/models/user_model.dart';
import 'package:camsu_app/core/constants.dart';
import 'package:camsu_app/features/finance/screens/finance_dashboard_screen.dart';
import 'package:camsu_app/features/projects/screens/projects_list_screen.dart';
import 'package:camsu_app/features/announcements/screens/announcements_screen.dart';
import 'package:camsu_app/features/meetings/screens/meetings_screen.dart';
import 'package:camsu_app/features/attendance/screens/attendance_screen.dart';
import 'package:camsu_app/features/auth/screens/pending_signups_screen.dart';
import 'package:camsu_app/features/auth/screens/login_screen.dart';
import 'package:camsu_app/features/finance/providers/finance_provider.dart';
import 'package:camsu_app/features/finance/models/transaction_model.dart';
import 'package:intl/intl.dart';
import 'package:camsu_app/features/auth/screens/members_screen.dart';
import 'package:image_picker/image_picker.dart';
// import 'dart:io'; // Commented out for Web compatibility

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final financeProvider = context.watch<FinanceProvider>();
    
    // Calculate personal outstanding balance
    double outstandingBalance = 0;
    if (user != null) {
      outstandingBalance = financeProvider.transactions
          .where((Transaction t) =>
              t.userId == user.id &&
              (t.type == TransactionType.fine ||
                  t.type == TransactionType.contribution ||
                  t.type == TransactionType.loanRepayment) &&
              t.status == TransactionStatus.unpaid)
          .fold(0.0, (sum, Transaction t) => sum + t.amount);
    }

    final currencyFormat = NumberFormat.currency(symbol: '\$');

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 800;

        return Scaffold(
          appBar: isDesktop
              ? null // No AppBar on desktop, use Sidebar
              : AppBar(
                  title: const Text(AppStrings.dashboard),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.logout),
                      onPressed: () {
                        context.read<AuthProvider>().logout();
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                          (route) => false,
                        );
                      },
                    ),
                  ],
                ),
          drawer: isDesktop ? null : _buildDrawer(context, user),
          body: Row(
            children: [
              if (isDesktop)
                NavigationRail(
                  extended: constraints.maxWidth >= 1000,
                  backgroundColor: Colors.white,
                  elevation: 5,
                  leading: null,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.dashboard),
                      label: Text('Overview'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.attach_money),
                      label: Text('Finance'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.work),
                      label: Text('Projects'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.campaign),
                      label: Text('Announcements'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.people),
                      label: Text('Meetings'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.check_circle),
                      label: Text('Attendance'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.group),
                      label: Text('Members'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.logout, color: Colors.red),
                      label: Text('Logout', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                  selectedIndex: 0, // Always highlight Overview for now
                  onDestinationSelected: (index) {
                    switch (index) {
                      case 1:
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const FinanceDashboardScreen()));
                        break;
                      case 2:
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const ProjectsListScreen()));
                        break;
                      case 3:
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const AnnouncementsScreen()));
                        break;
                      case 4:
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const MeetingsScreen()));
                        break;
                      case 5:
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendanceScreen()));
                        break;
                      case 6:
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const MembersScreen()));
                        break;
                      case 7:
                        context.read<AuthProvider>().logout();
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                          (route) => false,
                        );
                        break;
                    }
                  },
                ),
              if (isDesktop) const VerticalDivider(thickness: 1, width: 1),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Welcome Section
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundImage: user?.avatarUrl != null
                                ? NetworkImage(user!.avatarUrl!)
                                : null,
                            child: user?.avatarUrl == null
                                ? Text(
                                    user?.name.substring(0, 1) ?? 'G',
                                    style: const TextStyle(fontSize: 24),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 16),

                          Expanded(
                            child: Text(
                              'Dear ${user?.name ?? 'Member'} welcome to Camsu-Cq',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: isDesktop ? 32 : 20),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Personal Financial Status
                      Card(
                        color: outstandingBalance > 0 ? Colors.red.shade50 : Colors.green.shade50,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: Icon(
                            outstandingBalance > 0 ? Icons.warning : Icons.check_circle,
                            color: outstandingBalance > 0 ? Colors.red : Colors.green,
                            size: 32,
                          ),
                          title: const Text('My Financial Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            outstandingBalance > 0
                                ? 'You have outstanding payments.'
                                : 'You are all caught up!',
                            style: const TextStyle(fontSize: 14),
                          ),
                          trailing: Text(
                            currencyFormat.format(outstandingBalance),
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: outstandingBalance > 0 ? Colors.red : Colors.green,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Grid Menu
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: isDesktop ? 4 : 2,
                        crossAxisSpacing: 24,
                        mainAxisSpacing: 24,
                        childAspectRatio: isDesktop ? 1.2 : 1.0,
                        children: [
                          _buildMenuCard(
                            context,
                            'Finance',
                            Icons.attach_money,
                            Colors.green,
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const FinanceDashboardScreen()),
                            ),
                          ),
                          _buildMenuCard(
                            context,
                            'Projects',
                            Icons.work,
                            Colors.blue,
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const ProjectsListScreen()),
                            ),
                          ),
                          _buildMenuCard(
                            context,
                            'Announcements',
                            Icons.campaign,
                            Colors.orange,
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const AnnouncementsScreen()),
                            ),
                          ),
                          _buildMenuCard(
                            context,
                            'Meetings',
                            Icons.people,
                            Colors.purple,
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const MeetingsScreen()),
                            ),
                          ),
                          _buildMenuCard(
                            context,
                            'Attendance',
                            Icons.check_circle,
                            Colors.teal,
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const AttendanceScreen()),
                            ),
                          ),
                          _buildMenuCard(
                            context,
                            'Members',
                            Icons.group,
                            Colors.indigo,
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const MembersScreen()),
                            ),
                          ),
                          if (user?.role == UserRole.admin)
                            _buildMenuCard(
                              context,
                              'Pending Signups',
                              Icons.admin_panel_settings,
                              Colors.red,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const PendingSignupsScreen()),
                              ),
                            ),
            ],
          ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
  }

  Widget _buildDrawer(BuildContext context, User? user) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(user?.name ?? 'Guest'),
            accountEmail: Text(user?.email ?? ''),
            currentAccountPicture: CircleAvatar(
              backgroundImage: user?.avatarUrl != null
                  ? NetworkImage(user!.avatarUrl!)
                  : null,
              child: user?.avatarUrl == null
                  ? Text(
                      user?.name.substring(0, 1) ?? 'G',
                      style: const TextStyle(fontSize: 24),
                    )
                  : null,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Overview'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.attach_money),
            title: const Text('Finance'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const FinanceDashboardScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.work),
            title: const Text('Projects'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ProjectsListScreen(),
                ),
              );
            },
          ),
           ListTile(
            leading: const Icon(Icons.campaign),
            title: const Text('Announcements'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AnnouncementsScreen(),
                ),
              );
            },
          ),
           ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Meetings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const MeetingsScreen(),
                ),
              );
            },
          ),
          if (user?.role == UserRole.admin)
            ListTile(
              leading: const Icon(Icons.admin_panel_settings),
              title: const Text('Pending Signups'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const PendingSignupsScreen(),
                  ),
                );
              },
            ),
            ListTile(
            leading: const Icon(Icons.check_circle),
            title: const Text('Attendance'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AttendanceScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon,
      Color color, VoidCallback onTap) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, size: 30, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

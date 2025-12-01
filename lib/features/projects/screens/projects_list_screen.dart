import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import '../models/project_model.dart';
import 'package:camsu_app/features/auth/providers/auth_provider.dart';
import 'package:camsu_app/features/auth/models/user_model.dart';
import '../../../core/constants.dart';
import 'package:camsu_app/features/projects/screens/add_project_screen.dart';
import 'project_details_screen.dart';

class ProjectsListScreen extends StatelessWidget {
  const ProjectsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final canAdd = user?.role == UserRole.admin || user?.role == UserRole.secretary;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.projects),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Ongoing'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ProjectList(status: ProjectStatus.ongoing),
            _ProjectList(status: ProjectStatus.completed),
          ],
        ),
        floatingActionButton: canAdd
            ? FloatingActionButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AddProjectScreen(),
                    ),
                  );
                },
                child: const Icon(Icons.add),
              )
            : null,
      ),
    );
  }
}

class _ProjectList extends StatelessWidget {
  final ProjectStatus status;

  const _ProjectList({required this.status});

  @override
  Widget build(BuildContext context) {
    final projects = status == ProjectStatus.ongoing
        ? context.watch<ProjectProvider>().ongoingProjects
        : context.watch<ProjectProvider>().completedProjects;

    return ListView.builder(
      itemCount: projects.length,
      itemBuilder: (context, index) {
        final project = projects[index];
        return Card(
          margin: const EdgeInsets.all(8.0),
          child: ListTile(
            title: Text(project.title),
            subtitle: Text(project.description),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ProjectDetailsScreen(project: project),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

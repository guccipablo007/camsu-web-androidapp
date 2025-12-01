import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/project_model.dart';

class ProjectProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Project> _projects = [];

  List<Project> get ongoingProjects =>
      _projects.where((p) => p.status == ProjectStatus.ongoing).toList();

  List<Project> get completedProjects =>
      _projects.where((p) => p.status == ProjectStatus.completed).toList();

  ProjectProvider() {
    _init();
  }

  void _init() {
    _firestore.collection('projects').snapshots().listen((snapshot) {
      _projects = snapshot.docs.map((doc) => Project.fromMap(doc.data())).toList();
      notifyListeners();
    });
  }

  Future<void> addProject(Project project) async {
    await _firestore.collection('projects').doc(project.id).set(project.toMap());
  }

  Future<void> deleteProject(String id) async {
    await _firestore.collection('projects').doc(id).delete();
  }

  Future<void> updateProjectStatus(String id, ProjectStatus status) async {
    await _firestore.collection('projects').doc(id).update({
      'status': status.toString().split('.').last,
    });
  }
}

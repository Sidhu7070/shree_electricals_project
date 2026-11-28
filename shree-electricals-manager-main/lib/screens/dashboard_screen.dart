import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:estimation/models/project_model.dart';
import 'package:estimation/models/area_model.dart';
import 'package:estimation/screens/project_split_screen.dart';
import 'package:estimation/utils/color_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleCreateProject() {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final location = _locationController.text.trim();

    if (name.isEmpty || phone.isEmpty || location.isEmpty) return;

    final projectsBox = Hive.box<Project>('projects');
    final areasBox = Hive.box<Area>('areas');

    final newProject = Project(
      customerName: name,
      phoneNumber: phone,
      location: location,
      createdAt: DateTime.now(),
    );
    projectsBox.add(newProject);
    newProject.materialAreas = HiveList(areasBox);
    newProject.workAreas = HiveList(areasBox);
    newProject.save();

    _nameController.clear();
    _phoneController.clear();
    _locationController.clear();
    Navigator.pop(context);
  }

  void _showCreateProjectDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          "New Customer Folder",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: "Customer Name"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneController,
              textInputAction: TextInputAction.next,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: "Phone Number"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _locationController,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _handleCreateProject(),
              decoration: const InputDecoration(labelText: "Location / Site"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: _handleCreateProject,
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteProject(Project project) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          "Delete Customer?",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Text(
          "Delete '${project.customerName}' and its folder? This cannot be undone.",
          style: const TextStyle(color: appTextSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: appRed),
            onPressed: () {
              project.delete();
              Navigator.pop(ctx);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final projectsBox = Hive.box<Project>('projects');

    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(title: const Text("Customer Manager")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: "Search customers, phone, or site...",
                prefixIcon: const Icon(Icons.search_rounded, color: appTextSecondary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: projectsBox.listenable(),
              builder: (context, Box<Project> box, _) {
                if (box.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.folder_open_rounded, size: 48, color: appTextSecondary),
                        SizedBox(height: 12),
                        Text(
                          "No customer folders yet",
                          style: TextStyle(
                            color: appTextPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Tap + New Customer to get started.",
                          style: TextStyle(color: appTextSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  );
                }

                final projects = box.values.where((p) {
                  if (_searchQuery.isEmpty) return true;
                  return p.customerName.toLowerCase().contains(_searchQuery) ||
                      p.location.toLowerCase().contains(_searchQuery) ||
                      p.phoneNumber.toLowerCase().contains(_searchQuery);
                }).toList().reversed.toList();

                if (projects.isEmpty) {
                  return const Center(
                    child: Text(
                      "No matching customers found.",
                      style: TextStyle(color: appTextSecondary),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 88),
                  itemCount: projects.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final project = projects[index];
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProjectSplitScreen(project: project),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: appPrimary.withOpacity(0.1),
                                child: Text(
                                  _initials(project.customerName),
                                  style: const TextStyle(
                                    color: appPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      project.customerName,
                                      style: const TextStyle(
                                        color: appTextPrimary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      "${project.location}  •  ${project.phoneNumber}",
                                      style: const TextStyle(
                                        color: appTextSecondary,
                                        fontSize: 13,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: "Delete",
                                icon: const Icon(Icons.delete_outline_rounded, color: appRed, size: 21),
                                onPressed: () => _confirmDeleteProject(project),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateProjectDialog,
        backgroundColor: appPrimary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text("New Customer", style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

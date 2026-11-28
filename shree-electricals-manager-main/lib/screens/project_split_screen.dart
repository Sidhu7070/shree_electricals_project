import 'package:flutter/material.dart';
import 'package:estimation/models/project_model.dart';
import 'package:estimation/screens/material_flow.dart';
import 'package:estimation/screens/work_flow.dart';
import 'package:estimation/utils/color_theme.dart';

class ProjectSplitScreen extends StatelessWidget {
  final Project project;
  const ProjectSplitScreen({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(title: Text(project.customerName)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: appPrimary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.person_outline, color: appPrimary, size: 24),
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
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "${project.location}  •  ${project.phoneNumber}",
                            style: const TextStyle(color: appTextSecondary, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildOption(
              context,
              title: "Create Material List",
              subtitle: "Select materials & quantities for inventory",
              icon: Icons.list_alt_rounded,
              color: appTeal,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => MaterialProjectScreen(project: project)),
              ),
            ),
            const SizedBox(height: 16),
            _buildOption(
              context,
              title: "Generate Work Bill",
              subtitle: "Add labor, pricing, and create invoices",
              icon: Icons.receipt_long_rounded,
              color: appPrimary,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => WorkProjectScreen(project: project)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: appSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: appBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 30, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: appTextPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(color: appTextSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: appTextSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

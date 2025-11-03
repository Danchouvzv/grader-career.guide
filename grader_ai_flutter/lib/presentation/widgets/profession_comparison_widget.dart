import 'package:flutter/material.dart';
import '../../core/models/profession.dart';
import '../../shared/themes/app_colors.dart';
import '../../shared/themes/app_typography.dart';

class ProfessionComparisonWidget extends StatelessWidget {
  final List<Profession> professions;

  const ProfessionComparisonWidget({
    super.key,
    required this.professions,
  });

  @override
  Widget build(BuildContext context) {
    if (professions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.compare_arrows_rounded,
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Compare Professions',
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildComparisonTable(),
        ],
      ),
    );
  }

  Widget _buildComparisonTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: MaterialStateProperty.all(
          AppColors.primary.withOpacity(0.1),
        ),
        columns: [
          const DataColumn(
            label: Text(
              'Criteria',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          ...professions.map((p) => DataColumn(
                label: SizedBox(
                  width: 120,
                  child: Text(
                    p.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )),
        ],
        rows: [
          _buildComparisonRow('Match Score', professions.map((p) => '${(p.matchPercentage * 100).toInt()}%').toList()),
          _buildComparisonRow('Salary Range', professions.map((p) => p.salaryRange).toList()),
          _buildComparisonRow('Education', professions.map((p) => p.education).toList()),
          _buildComparisonRow('Category', professions.map((p) => p.category).toList()),
          _buildComparisonRow('Skills Count', professions.map((p) => '${p.skills.length}').toList()),
        ],
      ),
    );
  }

  DataRow _buildComparisonRow(String label, List<String> values) {
    return DataRow(
      cells: [
        DataCell(Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w500),
        )),
        ...values.map((value) => DataCell(
              Center(
                child: Text(
                  value,
                  style: AppTypography.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            )),
      ],
    );
  }
}


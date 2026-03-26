import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../models/routine.dart';
import '../models/step_item.dart';
import '../models/product.dart';
import '../providers/routine_provider.dart';
import '../widgets/product_selection_modal.dart';
import '../widgets/custom_button.dart';
import '../data/static_data.dart';

class RoutineBuilderScreen extends StatefulWidget {
  final Routine? existingRoutine;

  const RoutineBuilderScreen({super.key, this.existingRoutine});

  @override
  State<RoutineBuilderScreen> createState() => _RoutineBuilderScreenState();
}

class _RoutineBuilderScreenState extends State<RoutineBuilderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _selectedSkinType;
  final List<String> _selectedConcerns = [];
  String _selectedRoutineType = 'Morning';
  final List<StepItem> _steps = [];
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingRoutine != null) {
      _isEditing = true;
      _nameController.text = widget.existingRoutine!.name;
      _selectedSkinType = widget.existingRoutine!.skinType;
      _selectedConcerns.addAll(widget.existingRoutine!.concerns);
      _selectedRoutineType = widget.existingRoutine!.routineType;
      _steps.addAll(widget.existingRoutine!.steps);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _addStep(Product product) {
    setState(() {
      _steps.add(
        StepItem(
          id: 's${DateTime.now().millisecondsSinceEpoch}',
          order: _steps.length + 1,
          title: product.category,
          instruction: 'Apply ${product.name} as directed.',
          product: product,
        ),
      );
    });
  }

  void _removeStep(int index) {
    setState(() {
      _steps.removeAt(index);
      for (int i = 0; i < _steps.length; i++) {
        _steps[i] = _steps[i].copyWith(order: i + 1);
      }
    });
  }

  void _reorderSteps(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _steps.removeAt(oldIndex);
      _steps.insert(newIndex, item);
      for (int i = 0; i < _steps.length; i++) {
        _steps[i] = _steps[i].copyWith(order: i + 1);
      }
    });
  }

  void _saveRoutine() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please add at least one step to your routine'),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    final provider = Provider.of<RoutineProvider>(context, listen: false);

    final routine = Routine(
      id: _isEditing ? widget.existingRoutine!.id : 'r${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      skinType: _selectedSkinType ?? 'Normal',
      concerns: _selectedConcerns,
      routineType: _selectedRoutineType,
      duration: '${_steps.length * 2} min',
      steps: _steps,
      imageUrl: 'https://images.unsplash.com/photo-1556228578-0d85b1a4d571?w=400',
      isPublic: false,
    );

    if (_isEditing) {
      provider.updateRoutine(routine);
    } else {
      provider.addRoutine(routine);
    }

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEditing ? 'Routine updated successfully!' : 'Routine created successfully!'),
        backgroundColor: AppTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Routine' : 'Create Routine'),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        actions: [
          TextButton(
            onPressed: _saveRoutine,
            child: const Text(
              'Save',
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildBasicInfoSection(),
            const SizedBox(height: 24),
            _buildSkinTypeSection(),
            const SizedBox(height: 24),
            _buildConcernsSection(),
            const SizedBox(height: 24),
            _buildRoutineTypeSection(),
            const SizedBox(height: 24),
            _buildStepsSection(),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildBasicInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Routine Name',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            hintText: 'e.g., Morning Glow Routine',
            prefixIcon: Icon(Icons.spa_rounded, color: AppTheme.primaryColor),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a routine name';
            }
            if (value.trim().length < 3) {
              return 'Name must be at least 3 characters';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildSkinTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Skin Type',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: StaticData.skinTypes.map((type) {
            final isSelected = _selectedSkinType == type;
            return ChoiceChip(
              label: Text(type),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedSkinType = selected ? type : null;
                });
              },
              selectedColor: AppTheme.getSkinTypeColor(type).withOpacity(0.3),
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.getSkinTypeColor(type) : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              side: BorderSide(
                color: isSelected ? AppTheme.getSkinTypeColor(type) : AppTheme.dividerColor,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildConcernsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Skin Concerns',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Select all that apply',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: StaticData.skinConcerns.map((concern) {
            final isSelected = _selectedConcerns.contains(concern);
            return FilterChip(
              label: Text(concern),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedConcerns.add(concern);
                  } else {
                    _selectedConcerns.remove(concern);
                  }
                });
              },
              selectedColor: AppTheme.secondaryColor.withOpacity(0.3),
              backgroundColor: Colors.white,
              checkmarkColor: AppTheme.primaryColor,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              side: BorderSide(
                color: isSelected ? AppTheme.secondaryColor : AppTheme.dividerColor,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRoutineTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Routine Type',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Row(
          children: StaticData.routineTypes.map((type) {
            final isSelected = _selectedRoutineType == type;
            IconData icon;
            switch (type) {
              case 'Morning':
                icon = Icons.wb_sunny_rounded;
                break;
              case 'Evening':
                icon = Icons.nightlight_round;
                break;
              default:
                icon = Icons.calendar_today_rounded;
            }
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: type != StaticData.routineTypes.last ? 8 : 0,
                ),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedRoutineType = type;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primaryColor : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppTheme.primaryColor : AppTheme.dividerColor,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          icon,
                          color: isSelected ? Colors.white : AppTheme.textSecondary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          type,
                          style: TextStyle(
                            color: isSelected ? Colors.white : AppTheme.textSecondary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildStepsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Steps (${_steps.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            TextButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => ProductSelectionModal(
                    onProductSelected: _addStep,
                  ),
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Step'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_steps.isEmpty)
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: AppTheme.accentColor.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.dividerColor,
                style: BorderStyle.solid,
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.add_circle_outline_rounded,
                  size: 48,
                  color: AppTheme.textLight,
                ),
                const SizedBox(height: 16),
                Text(
                  'No steps added yet',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap "Add Step" to start building your routine',
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _steps.length,
            onReorder: _reorderSteps,
            itemBuilder: (context, index) {
              final step = _steps[index];
              return Card(
                key: ValueKey(step.id),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        '${step.order}',
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    step.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    step.product.name,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => _removeStep(index),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppTheme.errorColor,
                        ),
                      ),
                      const Icon(
                        Icons.drag_handle_rounded,
                        color: AppTheme.textLight,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppTheme.cardShadow,
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: CustomButton(
                text: 'Cancel',
                onPressed: () => Navigator.of(context).pop(),
                isPrimary: false,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: CustomButton(
                text: _isEditing ? 'Update' : 'Create',
                onPressed: _saveRoutine,
                icon: Icons.check_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
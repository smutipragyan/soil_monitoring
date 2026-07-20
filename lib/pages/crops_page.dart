import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';

class CropsPage extends StatelessWidget {
  final AppState state;
  final VoidCallback onUpdate;
  final ValueChanged<Crop> onAddCrop;

  const CropsPage({
    super.key,
    required this.state,
    required this.onUpdate,
    required this.onAddCrop,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Crops',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Track crop fields, water plans and ESP32 assignments.',
            style: TextStyle(color: muted),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Add crop'),
            onPressed: () => _showCropSheet(context),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView.builder(
              itemCount: state.crops.length,
              itemBuilder: (context, index) =>
                  _cropCard(context, state.crops[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cropCard(BuildContext context, Crop crop) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '${crop.name} — ${crop.field}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(
                    crop.status,
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: crop.status == 'Healthy'
                      ? Colors.green
                      : Colors.orange,
                ),
                PopupMenuButton<_CropAction>(
                  tooltip: 'Crop actions',
                  onSelected: (action) {
                    switch (action) {
                      case _CropAction.edit:
                        _showCropSheet(context, crop: crop);
                        break;
                      case _CropAction.delete:
                        _confirmDelete(context, crop);
                        break;
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: _CropAction.edit,
                      child: ListTile(
                        leading: Icon(Icons.edit_outlined),
                        title: Text('Edit'),
                      ),
                    ),
                    PopupMenuItem(
                      value: _CropAction.delete,
                      child: ListTile(
                        leading: Icon(Icons.delete_outline),
                        title: Text('Delete'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text('Stage • ${crop.stage}', style: TextStyle(color: muted)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                _detailChip(context, 'Area', '${crop.area} ha'),
                _detailChip(context, 'Water', '${crop.water} L/m²'),
                _detailChip(context, 'Pesticide', '${crop.pesticide} mL/L'),
                _detailChip(context, 'Device', crop.device),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailChip(BuildContext context, String label, String value) {
    final scheme = Theme.of(context).colorScheme;
    return Chip(
      backgroundColor: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
      label: RichText(
        text: TextSpan(
          text: '$label: ',
          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
          children: [
            TextSpan(
              text: value,
              style: TextStyle(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCropSheet(BuildContext context, {Crop? crop}) {
    final editing = crop != null;
    final nameController = TextEditingController(text: crop?.name);
    final fieldController = TextEditingController(text: crop?.field);
    final areaController = TextEditingController(text: crop?.area.toString());
    final waterController = TextEditingController(text: crop?.water.toString());
    final pesticideController = TextEditingController(
      text: crop?.pesticide.toString(),
    );
    final stageOptions = [
      'Germination',
      'Seedling',
      'Vegetative',
      'Tillering',
      'Flowering',
      'Maturity',
    ];
    var stageValue = crop?.stage ?? stageOptions[2];
    var deviceValue =
        crop?.device ??
        (state.devices.isNotEmpty ? state.devices.first.name : '');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final keyboard = MediaQuery.viewInsetsOf(context).bottom;
        return SafeArea(
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(bottom: keyboard),
            child: FractionallySizedBox(
              heightFactor: keyboard > 0 ? 0.86 : null,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      editing ? 'Edit crop' : 'Add new crop',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Crop name'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: fieldController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Field name',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: areaController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Area (ha)'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: stageValue,
                      items: stageOptions
                          .map(
                            (stage) => DropdownMenuItem(
                              value: stage,
                              child: Text(stage),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) stageValue = value;
                      },
                      decoration: const InputDecoration(
                        labelText: 'Growth stage',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: waterController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Water (L/m²/day)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: pesticideController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Pesticide (mL/L)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: deviceValue.isEmpty ? null : deviceValue,
                      decoration: const InputDecoration(
                        labelText: 'Assign device',
                      ),
                      items: state.devices
                          .map(
                            (device) => DropdownMenuItem(
                              value: device.name,
                              child: Text(device.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) deviceValue = value;
                      },
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              _saveCrop(
                                context,
                                crop: crop,
                                name: nameController.text.trim(),
                                field: fieldController.text.trim(),
                                area: areaController.text.trim(),
                                stage: stageValue,
                                water: waterController.text.trim(),
                                pesticide: pesticideController.text.trim(),
                                device: deviceValue,
                              );
                            },
                            child: Text(editing ? 'Save' : 'Add crop'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ).then((_) async {
      await Future.delayed(const Duration(milliseconds: 300));
      nameController.dispose();
      fieldController.dispose();
      areaController.dispose();
      waterController.dispose();
      pesticideController.dispose();
    });
  }

  void _saveCrop(
    BuildContext context, {
    required Crop? crop,
    required String name,
    required String field,
    required String area,
    required String stage,
    required String water,
    required String pesticide,
    required String device,
  }) {
    final parsedArea = double.tryParse(area) ?? 0;
    if (name.isEmpty || field.isEmpty || parsedArea <= 0) return;

    final saved = Crop(
      id: crop?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      field: field,
      area: parsedArea,
      stage: stage,
      day: crop?.day ?? 1,
      device: device,
      water: double.tryParse(water) ?? 0,
      pesticide: double.tryParse(pesticide) ?? 0,
      moisture: crop?.moisture ?? 0,
      nutrients: crop?.nutrients ?? 0,
      status: crop?.status ?? 'New',
      plantingDate:
          crop?.plantingDate ??
          DateTime.now().toIso8601String().split('T').first,
    );

    if (crop == null) {
      onAddCrop(saved);
    } else {
      state.updateCrop(saved);
    }
    Navigator.of(context).pop();
    onUpdate();
  }

  Future<void> _confirmDelete(BuildContext context, Crop crop) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete crop?'),
        content: Text('Remove ${crop.name} from ${crop.field}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    state.deleteCrop(crop.id);
    onUpdate();
  }
}

enum _CropAction { edit, delete }

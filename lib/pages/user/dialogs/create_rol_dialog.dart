import 'package:cofigril_app/models/security/permission_group_model.dart';
import 'package:cofigril_app/services/security/rol_permission_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:cofigril_app/widgets/security/permission_group_section.dart';
import 'package:flutter/material.dart';

class CreateRolDialog extends StatefulWidget {
  const CreateRolDialog({super.key});

  @override
  State<CreateRolDialog> createState() => _CreateRolDialogState();
}

class _CreateRolDialogState extends State<CreateRolDialog> {
  final RolPermissionService _service = RolPermissionService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  List<PermissionGroupModel> _groups = [];
  final Set<String> _selectedKeys = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    final groups = await _service.getPermissions();
    if (!mounted) return;
    setState(() {
      _groups = groups;
      _loading = false;
    });
  }

  void _toggle(PermissionItemModel item, bool value) {
    setState(() {
      value ? _selectedKeys.add(item.key) : _selectedKeys.remove(item.key);
    });
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      await _service.createRol(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        permissions: _selectedKeys.toList(), // solo los seleccionados
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Nuevo Rol',
      subtitle: 'Define el nombre y los permisos del nuevo rol.',
      showCloseButton: true,
      onCancel: () => Navigator.pop(context, false),
      onConfirm: () {
        _submit();
        Navigator.pop(context, true);
      },
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CofiTextInput(
              labelText: 'Nombre',
              hintText: 'Ej: Administrador',
              prefixIcon: Icons.badge_outlined,
              controller: _nameController,
              textInputAction: TextInputAction.next,
              validator: (v) => CofiValidators.compose(v, [
                (v) => CofiValidators.required(v),
                (v) => CofiValidators.minLength(v, 2),
                (v) => CofiValidators.maxLength(v, 50),
              ]),
            ),
            const SizedBox(height: 16),
            CofiTextInput(
              labelText: 'Descripción',
              hintText: 'Ej: Acceso total al sistema',
              prefixIcon: Icons.description_outlined,
              controller: _descriptionController,
              textInputAction: TextInputAction.done,
              validator: (v) => CofiValidators.compose(v, [
                (v) => CofiValidators.maxLength(v, 150),
              ]),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Permisos',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            const Divider(),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              SizedBox(
                height: 320,
                child: SingleChildScrollView(
                  child: Column(
                    children: _groups.map((group) {
                      return PermissionGroupSection(
                        group: PermissionGroupModel(
                          module: group.module,
                          permissions: group.permissions
                              .map(
                                (p) => p.copyWith(
                                  hasPermission: _selectedKeys.contains(p.key),
                                ),
                              )
                              .toList(),
                        ),
                        onToggle: _toggle,
                      );
                    }).toList(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

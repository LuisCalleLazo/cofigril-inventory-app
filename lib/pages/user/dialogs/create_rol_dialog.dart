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
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadPermissions() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final groups = await _service.getPermissions();
      if (mounted) setState(() => _groups = groups);
    } catch (error) {
      if (mounted) {
        setState(
          () => _loadError = 'No se pudieron cargar los permisos: $error',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toggle(PermissionItemModel item, bool value) {
    setState(() {
      value ? _selectedKeys.add(item.key) : _selectedKeys.remove(item.key);
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      await _service.createRol(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        permissions: _selectedKeys.toList(), // solo los seleccionados
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = 'No se pudo crear el rol: $error');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Nuevo Rol',
      subtitle: 'Define el nombre y los permisos del nuevo rol.',
      onCancel: _isSubmitting ? null : () => Navigator.pop(context, false),
      barrierDismissible: !_isSubmitting,
      showCloseButton: !_isSubmitting,
      onConfirm: _loading || _isSubmitting || _loadError != null
          ? null
          : _submit,
      confirmText: _isSubmitting ? 'Creando...' : 'Crear',
      confirmLoading: _isSubmitting,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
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
            else if (_loadError != null)
              Column(
                children: [
                  Text(
                    _loadError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _isSubmitting ? null : _loadPermissions,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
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
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

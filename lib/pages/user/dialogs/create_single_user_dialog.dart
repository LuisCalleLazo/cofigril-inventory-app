import 'package:cofigril_app/services/business/employee_service.dart';
import 'package:cofigril_app/services/security/rol_permission_service.dart';
import 'package:cofigril_app/services/security/user_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class CreateSingleUserDialog extends StatefulWidget {
  const CreateSingleUserDialog({super.key});

  @override
  State<CreateSingleUserDialog> createState() => _CreateSingleUserDialogState();
}

class _CreateSingleUserDialogState extends State<CreateSingleUserDialog> {
  final UserService _userService = UserService();
  final EmployeeService _employeeService = EmployeeService();
  final RolPermissionService _rolService = RolPermissionService();

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ipController = TextEditingController(text: '127.0.0.1');
  final _passwordController = TextEditingController();

  int? _selectedPersonId;
  List<CofiDropdownItem> _employees = [];
  bool _loadingEmployees = true;

  List<CofiDropdownItem> _roles = [];
  bool _loadingRoles = true;
  final Set<int> _selectedRoleIds = {};
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _employeesLoadError;
  String? _rolesLoadError;

  @override
  void dispose() {
    _nameController.dispose();
    _ipController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadEmployees();
    _loadRoles();
  }

  Future<void> _loadEmployees() async {
    setState(() {
      _loadingEmployees = true;
      _employeesLoadError = null;
    });
    try {
      final employees = await _employeeService.getByPersonList();
      if (!mounted) return;
      setState(() {
        _employees = employees;
        _employeesLoadError = null;
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _employeesLoadError = 'Error al cargar empleados: $error',
        );
      }
    } finally {
      if (mounted) setState(() => _loadingEmployees = false);
    }
  }

  Future<void> _loadRoles() async {
    setState(() {
      _loadingRoles = true;
      _rolesLoadError = null;
    });
    try {
      final roles = await _rolService.getList();
      if (!mounted) return;
      setState(() {
        _roles = roles;
        _rolesLoadError = null;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _rolesLoadError = 'Error al cargar roles: $error');
      }
    } finally {
      if (mounted) setState(() => _loadingRoles = false);
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting || !(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      await _userService.createSingle(
        name: _nameController.text.trim(),
        ip: _ipController.text.trim(),
        password: _passwordController.text,
        personId: _selectedPersonId,
        roles: _selectedRoleIds.toList(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() => _errorMessage = 'No se pudo crear el usuario: $error');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loadErrors = [
      _employeesLoadError,
      _rolesLoadError,
    ].whereType<String>().join('\n');

    return CofiDialog(
      title: 'Nuevo Usuario',
      subtitle: 'Selecciona un empleado existente y asígnale un usuario.',
      onCancel: _isSubmitting ? null : () => Navigator.pop(context, false),
      barrierDismissible: !_isSubmitting,
      showCloseButton: !_isSubmitting,
      onConfirm: _isSubmitting || _loadingEmployees || _loadingRoles
          ? null
          : _submit,
      confirmText: _isSubmitting ? 'Creando...' : 'Crear',
      confirmLoading: _isSubmitting,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          children: [
            CofiDropdownInput(
              items: _employees,
              prefixIcon: Icons.badge_outlined,
              isLoading: _loadingEmployees,
              label: 'Empleado (opcional)',
              onChanged: (id) => setState(() => _selectedPersonId = id),
            ),
            const SizedBox(height: 16),
            CofiTextInput(
              labelText: 'Nombre de usuario',
              hintText: 'Ej: jperez',
              prefixIcon: Icons.person_outline,
              controller: _nameController,
              textInputAction: TextInputAction.next,
              validator: (v) => CofiValidators.compose(v, [
                (v) => CofiValidators.required(v),
                (v) => CofiValidators.minLength(v, 3),
                (v) => CofiValidators.maxLength(v, 30),
              ]),
            ),
            const SizedBox(height: 16),
            CofiTextInput(
              labelText: 'Contraseña',
              hintText: 'Mínimo 6 caracteres',
              prefixIcon: Icons.lock_outline,
              controller: _passwordController,
              obscureText: true,
              textInputAction: TextInputAction.done,
              validator: (v) => CofiValidators.compose(v, [
                (v) => CofiValidators.required(v),
                (v) => CofiValidators.minLength(v, 6),
              ]),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Roles',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            const Divider(),
            if (_loadingRoles)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              Wrap(
                children: _roles.map((rol) {
                  final selected = _selectedRoleIds.contains(rol.id);
                  return SizedBox(
                    width: 220,
                    child: CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: selected,
                      title: Text(rol.label),
                      onChanged: (v) {
                        setState(() {
                          v == true
                              ? _selectedRoleIds.add(rol.id)
                              : _selectedRoleIds.remove(rol.id);
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            if (loadErrors.isNotEmpty) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  loadErrors,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
              TextButton.icon(
                onPressed: _loadingEmployees || _loadingRoles
                    ? null
                    : () {
                        if (_employeesLoadError != null) _loadEmployees();
                        if (_rolesLoadError != null) _loadRoles();
                      },
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar carga'),
              ),
            ],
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

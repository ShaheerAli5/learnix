import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learnix/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_bar_widget.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/feedback_widgets.dart';
import '../../../../core/widgets/primary_button.dart';

import '../../providers/profile_provider.dart';
import '../../repositories/profile_repository.dart';
import '../../../authentication/providers/auth_provider.dart';


/// Edit profile form screen.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _educationController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _nameController = TextEditingController(text: user?.fullName ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _educationController = TextEditingController(text: user?.education ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _educationController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await ref.read(profileRepositoryProvider).updateProfile({
        'name': _nameController.text,
        'email': _emailController.text,
        'education': _educationController.text,
      });
      // Optionally refresh auth state to get updated user
      await ref.read(authProvider.notifier).checkAuthStatus();

      if (mounted) {
        FeedbackManager.showSuccess(
          context,
          title: 'Profile Updated',
          message: 'Your profile changes have been saved.',
          onConfirm: () => context.pop(),
        );
      }
    } catch (e) {
      if (mounted) {
        context.showSnack('Failed to update profile: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: LearnixAppBar(title: l10n.editProfile, showBack: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: AppDimensions.avatarLg / 2,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Text(
                        (user?.fullName.isNotEmpty == true
                                ? user!.fullName[0]
                                : 'L')
                            .toUpperCase(),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 16,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.camera_alt, size: 16),
                          onPressed: () => context.showSnack(l10n.uploadImage),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spacingXxl),
              AppTextField(
                controller: _nameController,
                label: l10n.fullName,
                hint: l10n.fullName,
                prefixIcon: const Icon(Icons.person_outline),
                validator: (v) => Validators.required(v, field: l10n.fullName),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
              AppTextField(
                controller: _emailController,
                label: l10n.email,
                hint: l10n.email,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: const Icon(Icons.email_outlined),
                validator: Validators.email,
              ),
              const SizedBox(height: AppDimensions.spacingLg),
              AppTextField(
                controller: _educationController,
                label: l10n.educationDetails,
                hint: 'e.g. BSc Computer Science, MIT',
                prefixIcon: const Icon(Icons.school_outlined),
                maxLines: 2,
              ),
              const SizedBox(height: AppDimensions.spacingLg),
              DropdownButtonFormField<String>(
                initialValue: user?.language ?? 'en',
                decoration: InputDecoration(
                  labelText: l10n.language,
                  prefixIcon: const Icon(Icons.language_outlined),
                ),
                items: const [
                  DropdownMenuItem(value: 'en', child: Text('English')),
                  DropdownMenuItem(value: 'es', child: Text('Español')),
                  DropdownMenuItem(value: 'fr', child: Text('Français')),
                  DropdownMenuItem(value: 'de', child: Text('Deutsch')),
                ],
                onChanged: (_) {},
              ),
              const SizedBox(height: AppDimensions.spacing3xl),
              PrimaryButton(
                label: l10n.save,
                isLoading: _isSaving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

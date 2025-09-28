import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import '../../../app/routes/app_routes.dart';
import '../auth_cubit.dart';
import '../../common/widgets/validation/email.dart';
import '../../common/widgets/modals/modal_service.dart';

class ForgotPage extends StatefulWidget {
  const ForgotPage({super.key});

  @override
  State<ForgotPage> createState() => _ForgotPageState();
}

class _ForgotPageState extends State<ForgotPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ForgotPasswordCubit(context.read<AuthCubit>()),
      child: BlocListener<ForgotPasswordCubit, ForgotPasswordState>(
        listener: (context, state) {
          if (state is ForgotPasswordSuccess) {
            // Show success modal
            ModalService.showSuccess(
              title: 'Email Sent!',
              message: 'Password reset email sent! Check your inbox.',
              onConfirm: () {
                Get.offAllNamed(AppRoutes.login);
              },
            );
          } else if (state is ForgotPasswordError) {
            // Show error modal
            ModalService.showError(
              title: 'Reset Failed',
              message: state.message,
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Forgot Password'),
            centerTitle: true,
          ),
          body: BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
            builder: (context, state) {
              final forgotCubit = context.read<ForgotPasswordCubit>();
              
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 40),
                      const Icon(
                        Icons.lock_reset,
                        size: 80,
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Forgot Password?',
                        style: Theme.of(context).textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Enter your email address and we\'ll send you a link to reset your password.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),
                      _buildEmailField(forgotCubit),
                      const SizedBox(height: 24),
                      _buildSendButton(forgotCubit, state),
                      const SizedBox(height: 16),
                      _buildBackToLoginButton(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEmailField(ForgotPasswordCubit forgotCubit) {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: const InputDecoration(
        labelText: 'Email',
        prefixIcon: Icon(Icons.email),
        border: OutlineInputBorder(),
        hintText: 'Enter your registered email',
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your email';
        }
        forgotCubit.emailChanged(value);
        if (forgotCubit.email.isNotValid) {
          return 'Please enter a valid email address';
        }
        return null;
      },
    );
  }

  Widget _buildSendButton(ForgotPasswordCubit forgotCubit, ForgotPasswordState state) {
    final isLoading = state is ForgotPasswordLoading;
    
    return ElevatedButton(
      onPressed: isLoading ? null : () async {
        if (_formKey.currentState!.validate()) {
          await forgotCubit.sendResetEmail();
        }
      },
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : const Text(
              'Send Reset Link',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
    );
  }

  Widget _buildBackToLoginButton() {
    return TextButton(
      onPressed: () {
        Get.offAllNamed(AppRoutes.login);
      },
      child: const Text('Back to Login'),
    );
  }
}
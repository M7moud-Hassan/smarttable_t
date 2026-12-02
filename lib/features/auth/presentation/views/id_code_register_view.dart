import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_table_app/core/extensions/extensions.dart';
import 'package:smart_table_app/features/auth/presentation/views/signup_view.dart';
import 'package:smart_table_app/features/auth/providers/auth_provider.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/providers/providers.dart';
import '../../../../core/utils/validation_mixin.dart';
import '../../../../core/widgets/app_text_field.dart';

class IdCodeRegisterView extends HookConsumerWidget with ValidationMixin {
  const IdCodeRegisterView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idCodeController = useTextEditingController();
    final formKey = useMemoized(GlobalKey<FormState>.new, const []);
    final isChecking = ref.watch(
      requestResponseProvider.select((state) => state.isLoading),
    );
    ref.listen(
      requestResponseProvider,
      (_, state) {
        final checkedCode = state.additionalData;
        if (state.state == RequestResponseState.success &&
            state.actionOnDone == ActionOnDone.goRegisterData &&
            checkedCode is String &&
            ModalRoute.of(context)?.isCurrent == true) {
          context.showSnackbarSuccess(context.locale.sucessMessage);
          context.push(SignupView(usercode: checkedCode, phone: null));
        }
      },
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(context.locale.loginWithId),
      ),
      body: Padding(
        padding: pgHorizontalPadding18,
        child: LayoutBuilder(builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(
                        height: 40,
                      ),
                      Text(
                        context.locale.enterIdCodeDesc,
                        style: context.textTheme.bodyMedium!
                            .copyWith(color: AppColors.secondryColor),
                      ),
                      const SizedBox(
                        height: 30,
                      ),
                      AppTextField(
                        controller: idCodeController,
                        hintText: context.locale.idCode,
                        icon: SvgAssets.key02,
                        validator: (code) =>
                            emptyValidation(code?.trim(), context),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: ElevatedButton(
                          onPressed: isChecking
                              ? null
                              : () {
                                  if (formKey.currentState!.validate()) {
                                    ref
                                        .read(authProvider.notifier)
                                        .checkRegistrationCode(
                                          idCodeController.text.trim(),
                                        );
                                  }
                                },
                          child: isChecking
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(context.locale.send),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

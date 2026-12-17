part of 'main.dart';

class SyncStatus extends StatelessWidget {
  const SyncStatus({super.key});
  @override
  Widget build(BuildContext c) {
    final s = c.state;
    final guest = s.owner == null;
    return Paper(
      padding: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Note(
            guest
                ? c.t(
                    'Mod tetamu menyimpan kemajuan dalam pelayar ini. Rekod tetamu berasingan daripada rekod akaun.',
                    'Guest progress is saved in this browser, separately from account records.',
                  )
                : s.failed
                ? c.t(
                    'Penyegerakan gagal. Semak sambungan dan ketersediaan jadual Supabase. Rekod yang belum dihantar akan dicuba semula.',
                    'Sync failed. Check your connection and Supabase table availability. Pending records will be retried.',
                  )
                : s.syncing
                ? c.t('Menyegerakkan kemajuan…', 'Syncing progress…')
                : c.t(
                    'Profil dan kemajuan pembelajaran telah disegerakkan.',
                    'Your profile and learning progress are synced.',
                  ),
            icon: guest
                ? Icons.devices_rounded
                : s.failed
                ? Icons.cloud_off_outlined
                : Icons.cloud_done_outlined,
          ),
          if (!guest)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: s.syncing ? null : s.sync,
                icon: const MotionIcon(Icons.sync),
                label: Text(c.t('Segerakkan', 'Sync now')),
              ),
            )
          else if (GoRouterState.of(c).uri.path != '/account')
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => c.go('/account'),
                child: Text(c.t('Akaun saya', 'My account')),
              ),
            ),
        ],
      ),
    );
  }
}

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});
  @override
  State<AccountPage> createState() => _AccountPageState();
}

enum _FormMode { login, signup, forgot, resend, password }

class _AccountPageState extends State<AccountPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  final passwordFocus = FocusNode();
  final confirmFocus = FocusNode();
  var formKey = GlobalKey<FormState>();
  bool confirmHidden = true, attempted = false;
  var mode = _FormMode.login;
  bool busy = false, hidden = true, initialized = false;
  Copy? error, notice;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    initialized = true;
    final link = GoRouterState.of(context).extra;
    if (link == AuthReturn.recovery.name && context.state.owner != null) {
      mode = _FormMode.password;
    } else if (link == AuthReturn.invalid.name) {
      error = (
        'Pautan tidak sah atau telah tamat tempoh. Minta pautan baharu dan buka dalam pelayar yang sama.',
        'This link is invalid or expired. Request a new link and open it in the same browser.',
      );
    } else if (link == AuthReturn.verified.name &&
        context.state.owner != null) {
      notice = ('E-mel telah disahkan.', 'Email verified.');
    }
  }

  @override
  void dispose() {
    passwordFocus.dispose();
    confirmFocus.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  void change(_FormMode next, {Copy? message}) {
    if (!mounted) return;
    setState(() {
      mode = next;
      formKey = GlobalKey<FormState>();
      hidden = confirmHidden = true;
      attempted = false;
      error = null;
      notice = message;
      password.clear();
      confirm.clear();
    });
  }

  Future<void> submit() async {
    final store = context.state;
    final auth = store.client?.auth;
    if (busy || auth == null) return;
    final signed = store.owner != null;
    if (!signed || mode == _FormMode.password) {
      setState(() {
        attempted = true;
        error = notice = null;
      });
      if (formKey.currentState?.validate() != true) return;
    }
    final address = email.text.trim();
    final redirect = kIsWeb ? Uri.base.resolve('./').toString() : null;
    setState(() {
      busy = true;
      error = notice = null;
    });
    try {
      if (signed && mode != _FormMode.password) {
        await auth.signOut(scope: SignOutScope.local);
        if (mounted) {
          email.clear();
          change(_FormMode.login);
        }
        return;
      }
      if (mode == _FormMode.forgot || mode == _FormMode.resend) {
        final reset = mode == _FormMode.forgot;
        if (reset) {
          await auth.resetPasswordForEmail(address, redirectTo: redirect);
        } else {
          await auth.resend(
            type: OtpType.signup,
            email: address,
            emailRedirectTo: redirect,
          );
        }
        change(
          _FormMode.login,
          message: reset
              ? (
                  'Jika akaun wujud, semak e-mel anda. Buka pautan untuk menetapkan kata laluan baharu dalam pelayar ini.',
                  'If the account exists, check your email. Open the password reset link in this browser.',
                )
              : (
                  'Jika pengesahan diperlukan, semak e-mel dan buka pautan terkini dalam pelayar ini.',
                  'If verification is needed, check your email and open the latest link in this browser.',
                ),
        );
        return;
      }
      if (mode == _FormMode.login) {
        await auth.signInWithPassword(email: address, password: password.text);
        change(_FormMode.login);
        return;
      }
      if (mode == _FormMode.password) {
        if (!signed || auth.currentUser?.id != store.owner) {
          error = (
            'Sesi tamat. Minta pautan baharu.',
            'Session expired. Request a new link.',
          );
          return;
        }
        await auth.updateUser(UserAttributes(password: password.text));
        change(
          _FormMode.login,
          message: (
            'Kata laluan berjaya dikemas kini.',
            'Password updated successfully.',
          ),
        );
      } else {
        final result = await auth.signUp(
          email: address,
          password: password.text,
          emailRedirectTo: redirect,
        );
        change(
          _FormMode.login,
          message: result.session == null
              ? (
                  'Semak e-mel anda. Buka pautan pengesahan dalam pelayar ini.',
                  'Check your email. Open the confirmation link in this browser.',
                )
              : null,
        );
      }
    } on AuthException catch (e) {
      error = switch (e.code) {
        'email_not_confirmed' => (
          'Sahkan e-mel anda dahulu. Anda boleh meminta pautan pengesahan baharu.',
          'Confirm your email first. You can request a new confirmation link.',
        ),
        'invalid_credentials' => (
          'E-mel atau kata laluan tidak tepat.',
          'Incorrect email or password.',
        ),
        'weak_password' || 'same_password' => (
          'Pilih kata laluan yang lebih kukuh dan berbeza daripada yang lama.',
          'Choose a stronger password that differs from the old one.',
        ),
        'over_email_send_rate_limit' || 'over_request_rate_limit' => (
          'Terlalu banyak cubaan. Cuba sebentar lagi.',
          'Too many attempts. Please try again later.',
        ),
        _ => (
          'Permintaan gagal. Semak maklumat dan cuba lagi.',
          'Request failed. Check your details and retry.',
        ),
      };
    } catch (_) {
      error = (
        'Sambungan gagal. Cuba lagi.',
        'Connection failed. Please retry.',
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _fields(BuildContext c) {
    final login = mode == _FormMode.login;
    final changing = mode == _FormMode.password;
    final emailOnly = mode == _FormMode.forgot || mode == _FormMode.resend;
    final emailLabel = c.t('E-mel', 'Email');
    final passLabel = changing
        ? c.t('Kata laluan baharu', 'New password')
        : c.t('Kata laluan', 'Password');
    final confirmLabel = c.t('Sahkan kata laluan', 'Confirm password');

    Widget label(String text) =>
        ExcludeSemantics(child: Text(text, style: style(14, weight: 640)));
    InputDecoration decoration(
      IconData icon,
      String hint, {
      Widget? trailing,
    }) => InputDecoration(
      hintText: hint,
      hintStyle: style(14, color: c.p.onSurfaceVariant),
      hintMaxLines: 1,
      errorMaxLines: 4,
      prefixIcon: MotionIcon(icon, size: 20),
      suffixIcon: trailing,
      contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
    );

    Widget secret({bool repeat = false}) {
      final obscure = repeat ? confirmHidden : hidden;
      return Semantics(
        label: repeat ? confirmLabel : passLabel,
        child: TextFormField(
          key: Key(repeat ? 'auth-confirm' : 'auth-password'),
          focusNode: repeat ? confirmFocus : passwordFocus,
          controller: repeat ? confirm : password,
          enabled: !busy,
          obscureText: obscure,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: [
            login ? AutofillHints.password : AutofillHints.newPassword,
          ],
          textInputAction: login || repeat
              ? TextInputAction.done
              : TextInputAction.next,
          onEditingComplete: login || repeat
              ? null
              : () => confirmFocus.requestFocus(),
          onFieldSubmitted: login || repeat ? (_) => submit() : null,
          validator: (text) {
            if (repeat) {
              return text != password.text
                  ? c.t('Kata laluan tidak sepadan.', 'Passwords do not match.')
                  : null;
            }
            if (login) {
              return (text ?? '').isEmpty
                  ? c.t('Masukkan kata laluan.', 'Enter your password.')
                  : null;
            }
            return (text ?? '').length < 8
                ? c.t(
                    'Gunakan sekurang-kurangnya 8 aksara.',
                    'Use at least 8 characters.',
                  )
                : null;
          },
          decoration: decoration(
            Icons.lock_outline_rounded,
            repeat
                ? c.t('Ulang kata laluan', 'Repeat your password')
                : login
                ? c.t('Masukkan kata laluan', 'Enter your password')
                : c.t('Minimum 8 aksara', 'At least 8 characters'),
            trailing: IconButton(
              tooltip: obscure
                  ? c.t('Tunjukkan kata laluan', 'Show password')
                  : c.t('Sembunyikan kata laluan', 'Hide password'),
              onPressed: busy
                  ? null
                  : () => setState(() {
                      if (repeat) {
                        confirmHidden = !confirmHidden;
                      } else {
                        hidden = !hidden;
                      }
                    }),
              icon: MotionIcon(
                obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
              ),
            ).withIconMotion(),
          ),
        ).withIconMotion(),
      );
    }

    return AutofillGroup(
      key: ValueKey(mode),
      onDisposeAction: AutofillContextAction.cancel,
      child: Form(
        key: formKey,
        autovalidateMode: attempted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!changing) ...[
              label(emailLabel),
              gap8,
              Semantics(
                label: emailLabel,
                child: TextFormField(
                  key: const Key('auth-email'),
                  controller: email,
                  enabled: !busy,
                  autocorrect: false,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: emailOnly
                      ? TextInputAction.done
                      : TextInputAction.next,
                  onEditingComplete: emailOnly
                      ? null
                      : () => passwordFocus.requestFocus(),
                  onFieldSubmitted: emailOnly ? (_) => submit() : null,
                  validator: (text) =>
                      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(text?.trim() ?? '')
                      ? null
                      : c.t(
                          'Masukkan alamat e-mel yang sah.',
                          'Enter a valid email address.',
                        ),
                  decoration: decoration(
                    Icons.mail_outline_rounded,
                    c.t('nama@contoh.com', 'name@example.com'),
                  ),
                ).withIconMotion(),
              ),
            ],
            if (!emailOnly) ...[
              if (login)
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    label(passLabel),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        textStyle: style(13, weight: 620),
                      ),
                      onPressed: busy ? null : () => change(_FormMode.forgot),
                      child: Text(c.t('Lupa kata laluan?', 'Forgot password?')),
                    ),
                  ],
                )
              else ...[
                if (!changing) gap16,
                label(passLabel),
                gap8,
              ],
              secret(),
              if (!login) ...[
                gap16,
                label(confirmLabel),
                gap8,
                secret(repeat: true),
              ],
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _messages(BuildContext c) => [
    if (error != null) ...[gap12, Note(c.tr(error!), good: false)],
    if (notice != null) ...[gap12, Note(c.tr(notice!), good: true)],
    if (c.state.client == null) ...[
      gap12,
      Note(
        c.t(
          'Sambungan akaun tidak tersedia. Muat semula untuk mencuba lagi.',
          'Account connection unavailable. Reload to try again.',
        ),
      ),
    ],
  ];

  Widget _account(BuildContext c) => PageBody(
    width: 560,
    scrollKey: 'signed-in',
    children: [
      Heading(c.t('Akaun MathHUB', 'MathHUB account')),
      const _StudentCard(),
      gap16,
      Paper(
        padding: 18,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                MotionIcon(Icons.mail_outline_rounded, color: c.p.primary),
                space12,
                Expanded(
                  child: Text(
                    c.state.client?.auth.currentUser?.email ?? '',
                    style: style(15, weight: 600),
                  ),
                ),
              ],
            ),
            ..._messages(c),
            gap12,
            const Divider(),
            gap8,
            TextButton.icon(
              onPressed: busy ? null : () => change(_FormMode.password),
              icon: const MotionIcon(Icons.lock_outline_rounded, size: 19),
              label: Text(c.t('Tukar kata laluan', 'Change password')),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: c.p.error),
              onPressed: busy ? null : submit,
              icon: const MotionIcon(Icons.logout_rounded, size: 19),
              label: Text(
                busy
                    ? c.t('Sila tunggu…', 'Please wait…')
                    : c.t('Log keluar', 'Sign out'),
              ),
            ),
          ],
        ),
      ),
      gap16,
      const SyncStatus(),
      gap16,
      nextButton(c.t('Kembali belajar', 'Back to learning'), () => c.go('/')),
    ],
  );

  Widget _form(BuildContext c, {required bool wide}) {
    final login = mode == _FormMode.login;
    final signup = mode == _FormMode.signup;
    final changing = mode == _FormMode.password;
    final forgot = mode == _FormMode.forgot;
    final action = switch (mode) {
      _FormMode.login => c.t('Log masuk', 'Sign in'),
      _FormMode.signup => c.t('Daftar akaun', 'Create account'),
      _FormMode.password => c.t('Simpan kata laluan', 'Save password'),
      _ => c.t('Hantar pautan', 'Send link'),
    };
    final pad = wide
        ? 36.0
        : MediaQuery.sizeOf(c).width < 370
        ? 16.0
        : 22.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(pad, wide ? 28 : 10, pad, wide ? 30 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (login || signup)
            _AccountTabs(signup: signup, onChange: busy ? null : change)
          else ...[
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: busy ? null : () => change(_FormMode.login),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                icon: const MotionIcon(Icons.arrow_back_rounded, size: 18),
                label: Text(
                  changing
                      ? c.t('Batal', 'Cancel')
                      : c.t('Kembali ke log masuk', 'Back to sign in'),
                ),
              ),
            ),
            gap8,
            Text(
              changing
                  ? c.t('Tukar kata laluan', 'Change password')
                  : forgot
                  ? c.t('Lupa kata laluan?', 'Forgot password?')
                  : c.t('Pengesahan e-mel', 'Email confirmation'),
              style: style(23, weight: 720, height: 1.2),
            ),
            gap8,
            Text(
              changing
                  ? c.state.client?.auth.currentUser?.email ?? ''
                  : forgot
                  ? c.t(
                      'Masukkan e-mel akaun anda untuk menerima pautan tetapan semula kata laluan.',
                      'Enter your account email to receive a password reset link.',
                    )
                  : c.t(
                      'Gunakan e-mel pendaftaran untuk meminta pautan pengesahan baharu.',
                      'Use the email you registered with to request a new confirmation link.',
                    ),
              style: style(14, height: 1.5, color: c.p.onSurfaceVariant),
            ),
          ],
          if (!login && !changing && !publicSignup) ...[
            gap12,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MotionIcon(Icons.info_outline_rounded, size: 18, color: c.p.primary),
                space8,
                Expanded(
                  child: Text(
                    forgot
                        ? c.t(
                            'Buat masa ini, hanya pasukan MathHUB boleh menerima pautan pemulihan.',
                            'Only the MathHUB team can receive reset links for now.',
                          )
                        : c.t(
                            'Buat masa ini, hanya pasukan MathHUB boleh menerima e-mel pengesahan.',
                            'Only the MathHUB team can receive confirmation emails for now.',
                          ),
                    style: style(13, height: 1.45, color: c.p.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: wide ? 24 : 18),
          _fields(c),
          ..._messages(c),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const Key('auth-submit'),
            onPressed: busy || c.state.client == null ? null : submit,
            iconAlignment: IconAlignment.end,
            icon: busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : MotionIcon(
                    changing
                        ? Icons.check_rounded
                        : Icons.arrow_forward_rounded,
                    size: 19,
                  ),
            label: Text(busy ? c.t('Sila tunggu…', 'Please wait…') : action),
          ),
          if (!changing) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  const Expanded(child: Divider()),
                  space12,
                  Text(
                    c.t('atau', 'or'),
                    style: style(13, color: c.p.onSurfaceVariant),
                  ),
                  space12,
                  const Expanded(child: Divider()),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed: busy ? null : () => c.go('/'),
              icon: const MotionIcon(Icons.person_outline_rounded, size: 20),
              label: Text(
                c.t('Teruskan sebagai tetamu', 'Continue as guest'),
                textAlign: TextAlign.center,
              ),
            ),
            gap12,
            Text(
              c.state.localError
                  ? c.t(
                      'Kemajuan tetamu hanya tersedia untuk sesi ini.',
                      'Guest progress is only available for this session.',
                    )
                  : c.t(
                      'Rekod tetamu kekal berasingan dalam pelayar ini.',
                      'Guest progress stays separate in this browser.',
                    ),
              textAlign: TextAlign.center,
              style: style(
                13,
                weight: 450,
                color: c.p.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _links(BuildContext c) {
    final student = c.state.profile;
    final login = mode == _FormMode.login;
    final muted = TextButton.styleFrom(
      foregroundColor: c.p.onSurfaceVariant,
      textStyle: style(13, weight: 580),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        if (login)
          TextButton.icon(
            key: const Key('edit-profile'),
            style: muted,
            onPressed: busy ? null : () => _editStudentProfile(c),
            icon: student == null
                ? const MotionIcon(Icons.manage_accounts_outlined, size: 19)
                : StudentAvatar(avatar: student.avatar, size: 22),
            label: Text(
              student?.displayName ?? c.t('Profil tetamu', 'Guest profile'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        TextButton.icon(
          key: const Key('auth-resend'),
          style: muted,
          onPressed: busy ? null : () => change(_FormMode.resend),
          icon: const MotionIcon(Icons.mark_email_read_outlined, size: 18),
          label: Text(
            login
                ? c.t('Pengesahan e-mel', 'Email confirmation')
                : c.t(
                    'Hantar semula e-mel pengesahan',
                    'Resend confirmation email',
                  ),
          ),
        ),
      ],
    );
  }

  Widget _panel(BuildContext c, double width, double height) {
    final wide = width >= 830 * math.max(1, c.scale);
    final form = _form(c, wide: wide);
    final banner = _AccountBanner(wide: wide);
    final split = width * .44;
    // The form determines the height, including multi-line validation errors.
    final content = wide
        ? Stack(
            children: [
              Positioned(
                left: 0,
                width: split,
                top: 0,
                bottom: 0,
                child: banner,
              ),
              Padding(
                padding: EdgeInsets.only(left: split),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 450),
                  child: form,
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [banner, form],
          );
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: wide ? 940 : 504,
          minHeight: math.max(0, height - 90),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Paper(
              padding: 0,
              child: Material(
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                color: c.p.surface,
                child: content,
              ),
            ),
            if (mode == _FormMode.login || mode == _FormMode.signup) ...[
              gap8,
              _links(c),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext c) {
    if (c.state.owner != null && mode != _FormMode.password) return _account(c);
    return LayoutBuilder(
      builder: (c, viewport) => PageBody(
        width: 940,
        scrollKey: mode,
        children: [
          LayoutBuilder(
            builder: (c, box) => _panel(c, box.maxWidth, viewport.maxHeight),
          ),
        ],
      ),
    );
  }
}

class _AccountTabs extends StatelessWidget {
  const _AccountTabs({required this.signup, required this.onChange});
  final bool signup;
  final ValueChanged<_FormMode>? onChange;

  @override
  Widget build(BuildContext c) {
    Widget tab(_FormMode mode, String title, int flex) {
      final selected = signup == (mode == _FormMode.signup);
      return Expanded(
        flex: flex,
        child: Semantics(
          button: true,
          selected: selected,
          child: InkWell(
            onTap: onChange == null
                ? null
                : () {
                    if (!selected) onChange!(mode);
                  },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              constraints: const BoxConstraints(minHeight: 50),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: style(
                  MediaQuery.sizeOf(c).width < 350 ? 14 : 15,
                  weight: selected ? 710 : 550,
                  color: selected ? c.p.primary : c.p.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        const Divider(),
        Row(
          children: [
            tab(_FormMode.login, c.t('Log masuk', 'Sign in'), 2),
            tab(
              _FormMode.signup,
              c.t('Daftar akaun baharu', 'Create an account'),
              3,
            ),
          ],
        ),
        AnimatedAlign(
          alignment: signup ? Alignment.bottomRight : Alignment.bottomLeft,
          duration: AppMotion.duration(c, const Duration(milliseconds: 200)),
          child: FractionallySizedBox(
            widthFactor: signup ? .6 : .4,
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: c.p.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountBanner extends StatelessWidget {
  const _AccountBanner({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext c) => ClipRect(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: c.state.palette.banner,
        ),
      ),
      child: CustomPaint(
        painter: _OrbitField(false, c.state.palette),
        child: LayoutBuilder(
          builder: (c, box) {
            final small = box.maxWidth < 324 * c.scale;
            final width = wide
                ? math.min(290.0, box.maxHeight * .58)
                : small
                ? 78.0
                : math.min(134.0, box.maxWidth * .36);
            final art = RepaintBoundary(
              child: CustomPaint(
                size: Size(width, width * .75),
                painter: const _StudyIllustration(),
              ),
            );
            final title = Semantics(
              header: true,
              child: Text(
                c.t('Akaun MathHUB', 'MathHUB account'),
                style: style(
                  wide
                      ? 32
                      : small
                      ? 20
                      : 24,
                  weight: 755,
                  height: 1.16,
                  color: Colors.white,
                ),
                textAlign: wide ? TextAlign.center : TextAlign.start,
              ),
            );
            final subtitle = Text(
              c.t(
                'Sambung belajar pada mana-mana peranti.',
                'Pick up where you left off on any device.',
              ),
              textAlign: wide ? TextAlign.center : TextAlign.start,
              style: style(
                wide ? 16 : 14,
                color: const Color(0xffdeebff),
                height: 1.4,
              ),
            );
            if (wide) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [art, gap24, title, gap12, subtitle],
                ),
              );
            }
            return Padding(
              padding: EdgeInsets.fromLTRB(small ? 16 : 22, 13, 12, 13),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        title,
                        if (!small) ...[gap8, subtitle],
                      ],
                    ),
                  ),
                  space8,
                  art,
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}

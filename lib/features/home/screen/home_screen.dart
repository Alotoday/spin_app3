import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spin_mate/features/activity/screen/activity_spin_screen.dart';
import 'package:spin_mate/features/yesno/screen/yes_no_spin_screen.dart';
import 'package:spin_mate/food/screen/food_spin_screen.dart';
import 'package:spin_mate/services/shared_preferences/user_storage.dart';
import 'package:spin_mate/widgets/custom_container_widget.dart';
import 'package:spin_mate/widgets/header_widget.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _langCode = UserStorage.instance.getUserLanguage();
  String _themeCode = UserStorage.instance.getUserTheme();
  String? _menuShown; // 'lang', 'theme', or null

  @override
  void initState() {
    super.initState();
    _initLogic();
  }

  Future<void> _initLogic() async {
    await Future.delayed(Duration(seconds: 2));

    // Xong thì remove splash
    FlutterNativeSplash.remove();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = MediaQuery.of(context).platformBrightness;
    SystemChrome.setSystemUIOverlayStyle(
      brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
    );

    final backgroundImage =
        _themeCode == 'light'
            ? 'assets/images/bg-light.png'
            : _themeCode == 'dark'
            ? 'assets/images/bg-dark.png'
            : (brightness == Brightness.dark
                ? 'assets/images/bg-dark.png'
                : 'assets/images/bg-light.png');

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: GestureDetector(
        onTap: () => setState(() => _menuShown = null),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(backgroundImage),
              fit: BoxFit.cover,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const HeaderWidget(style: HeaderStyle.style1),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 60,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          // color: Colors.white.withOpacity(0.15),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 20),
                            _buildGlassButton(
                              context: context,
                              text: 'food_and_drink'.tr(),
                              imageAsset: 'assets/images/ic-food.png',
                              onTap:
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => const FoodSpinWheelScreen(),
                                    ),
                                  ),
                            ),
                            const SizedBox(height: 20),
                            _buildGlassButton(
                              context: context,
                              text: 'daily_activity'.tr(),
                              imageAsset: 'assets/images/ic-activity.png',
                              onTap:
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) =>
                                              const ActivitySpinWheelScreen(),
                                    ),
                                  ),
                            ),
                            const SizedBox(height: 20),
                            _buildGlassButton(
                              context: context,
                              text: 'yes_or_no'.tr(),
                              imageAsset: 'assets/images/ic-yesno.png',
                              onTap:
                                  () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => const YesNoSpinWheelScreen(),
                                    ),
                                  ),
                            ),

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 180, child: _buildBottomMenu()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomMenu() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, left: 20),
      child: Align(
        alignment: Alignment.bottomLeft,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          width: (_menuShown == null) ? 180 : 140,
          height:
              (_menuShown == null)
                  ? 60
                  : (_menuShown == 'lang')
                  ? 100
                  : 140,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(50)),
          child: CustomContainerWidget(
            width: 220,
            height: double.infinity,
            borderRadius: _menuShown == null ? 50 : 24,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              switchInCurve: Curves.easeInOut,
              switchOutCurve: Curves.easeInOut,
              transitionBuilder:
                  (child, animation) => SizeTransition(
                    sizeFactor: animation,
                    axis: Axis.vertical,
                    child: child,
                  ),
              child:
                  _menuShown == 'lang'
                      ? _buildLangMenu()
                      : _menuShown == 'theme'
                      ? _buildThemeMenu()
                      : _buildCollapsedMenu(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCollapsedMenu() {
    return Row(
      key: const ValueKey('collapsedMenu'),
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: InkWell(
            onTap: () => setState(() => _menuShown = 'theme'),
            child: _buildIconWithArrow(
              iconPath:
                  _themeCode == 'auto'
                      ? 'assets/images/bg-auto.png'
                      : _themeCode == 'light'
                      ? 'assets/images/bg-light.png'
                      : 'assets/images/bg-dark.png',
            ),
          ),
        ),
        Container(width: 1, height: 40, color: Colors.white24),
        Expanded(
          child: InkWell(
            onTap: () => setState(() => _menuShown = 'lang'),
            child: _buildIconWithArrow(
              iconPath:
                  _langCode == 'vi'
                      ? 'assets/images/VN.png'
                      : 'assets/images/ENG.png',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLangMenu() {
    return Column(
      key: const ValueKey('langMenu'),
      mainAxisSize: MainAxisSize.min,
      children:
          ['vi', 'en'].map((code) {
            return InkWell(
              onTap: () {
                context.setLocale(Locale(code));
                setState(() {
                  _langCode = code;
                  _menuShown = null;
                });
                UserStorage.instance.updateUserLanguage(code);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 10,
                ),
                child: Row(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        code == 'vi'
                            ? 'assets/images/VN.png'
                            : 'assets/images/ENG.png',
                        width: 24,
                        height: 24,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      code == 'vi' ? 'vietnamese'.tr() : 'english'.tr(),
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildThemeMenu() {
    final themes = {
      'auto': 'assets/images/bg-auto.png',
      'light': 'assets/images/bg-light.png',
      'dark': 'assets/images/bg-dark.png',
    };

    return Column(
      key: const ValueKey('themeMenu'),
      mainAxisSize: MainAxisSize.min,
      children:
          themes.entries.map((entry) {
            return InkWell(
              onTap: () {
                setState(() {
                  _themeCode = entry.key;
                  _menuShown = null;
                });
                UserStorage.instance.updateUserTheme(entry.key);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 10,
                ),
                child: Row(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        entry.value,
                        width: 24,
                        height: 24,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      entry.key == 'auto'
                          ? 'auto'.tr()
                          : entry.key == 'light'
                          ? 'light'.tr()
                          : 'dark'.tr(),
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildIconWithArrow({required String iconPath}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipOval(
            child: Image.asset(
              iconPath,
              width: 24,
              height: 24,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.arrow_drop_down_rounded,
            color: Colors.white,
            size: 22,
          ),
        ],
      ),
    );
  }

  Widget _buildGlassButton({
    required BuildContext context,
    required String text,
    required String imageAsset,
    required VoidCallback onTap,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: CustomContainerWidget(
        borderRadius: 28,
        width: MediaQuery.of(context).size.width,
        height: null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              Image.asset(imageAsset, height: 100, fit: BoxFit.contain),
              const Spacer(),
              Text(
                text,
                style: TextStyle(
                  fontSize: 20,
                  color: color ?? Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 20),
            ],
          ),
        ),
      ),
    );
  }
}

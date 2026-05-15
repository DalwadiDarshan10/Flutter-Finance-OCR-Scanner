import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'core/constants/app_colors.dart';
import 'core/utils/image_preprocessor.dart';
import 'features/scanner/data/repositories/scanner_repository_impl.dart';
import 'features/scanner/data/services/mlkit_ocr_service.dart';
import 'features/scanner/presentation/bloc/scanner_bloc.dart';
import 'features/scanner/presentation/bloc/scanner_state.dart';
import 'features/scanner/presentation/screens/home_screen.dart';
import 'features/scanner/presentation/screens/scanner_screen.dart';
import 'features/scanner/presentation/screens/result_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ImagePreprocessor>(
          create: (context) => ImagePreprocessor(),
        ),
        RepositoryProvider<MLKitOcrService>(
          create: (context) => MLKitOcrService(),
        ),
        RepositoryProvider<ScannerRepositoryImpl>(
          create: (context) => ScannerRepositoryImpl(
            preprocessor: context.read<ImagePreprocessor>(),
            ocrService: context.read<MLKitOcrService>(),
          ),
        ),
      ],
      child: BlocProvider(
        create: (context) => ScannerBloc(
          repository: context.read<ScannerRepositoryImpl>(),
        ),
        child: MaterialApp.router(
          title: 'OCR Scanner',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
            useMaterial3: true,
          ),
          routerConfig: _router,
        ),
      ),
    );
  }
}

final GoRouter _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/scan',
      builder: (context, state) {
        final documentType = state.extra as DocumentType;
        return ScannerScreen(documentType: documentType);
      },
    ),
    GoRoute(
      path: '/result',
      builder: (context, state) {
        final resultState = state.extra as ScannerState;
        return ResultScreen(resultState: resultState);
      },
    ),
  ],
);

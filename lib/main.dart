import 'package:bonds/data/datasources/company_remote_datasource.dart';
import 'package:bonds/data/repositories/company_repository_impl.dart';
import 'package:bonds/domain/repositories/company_repository.dart';
import 'package:bonds/domain/usecases/get_companies_usecase.dart';
import 'package:bonds/presentation/pages/homepage/bloc/company_bloc.dart';
import 'package:bonds/presentation/pages/homepage/bloc/company_event.dart';
import 'package:bonds/presentation/pages/homepage/homepage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<CompanyRepository>(
      create: (_) => CompanyRepositoryImpl(CompanyRemoteDatasourceImpl()),
      child: Builder(
        builder: (context) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Bonds',
          theme: ThemeData(
            fontFamily: 'Inter',
          ),
          home: BlocProvider(
            create: (context) => CompanyBloc(
              GetCompaniesUseCase(context.read<CompanyRepository>()),
            )..add(const FetchCompaniesEvent()),
            child: const Homepage(),
          ),
        ),
      ),
    );
  }
}

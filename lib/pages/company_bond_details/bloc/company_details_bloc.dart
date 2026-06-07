import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:bonds/models/company_detail_model.dart';
import 'package:bonds/pages/company_bond_details/bloc/company_details_event.dart';
import 'package:bonds/pages/company_bond_details/bloc/company_details_state.dart';
import 'package:http/http.dart' as http;

class CompanyDetailsBloc extends Bloc<CompanyDetailsEvent, CompanyDetailsState> {
  final String _apiUrl = 'https://eo61q3zd4heiwke.m.pipedream.net/';

  CompanyDetailsBloc() : super(const CompanyDetailsInitial()) {
    on<FetchCompanyDetailsEvent>(_onFetch);
  }

  Future<void> _onFetch(
    FetchCompanyDetailsEvent event,
    Emitter<CompanyDetailsState> emit,
  ) async {
    emit(const CompanyDetailsLoading());
    try {
      final response = await http.get(Uri.parse(_apiUrl));
      if (response.statusCode == 200) {
        final company = CompanyDetailModel.fromJson(json.decode(response.body));
        emit(CompanyDetailsLoaded(company));
      } else {
        emit(const CompanyDetailsError('Failed to load company details'));
      }
    } catch (e) {
      emit(CompanyDetailsError('Error: $e'));
    }
  }
}

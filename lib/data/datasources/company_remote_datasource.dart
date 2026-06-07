import 'dart:convert';

import 'package:bonds/core/constants/api_constants.dart';
import 'package:bonds/data/models/company_detail_model.dart';
import 'package:bonds/data/models/company_model.dart';
import 'package:http/http.dart' as http;

abstract class CompanyRemoteDatasource {
  Future<List<CompanyBond>> getCompanies();
  Future<CompanyDetailModel> getCompanyDetails();
}

class CompanyRemoteDatasourceImpl implements CompanyRemoteDatasource {
  final http.Client _client;

  CompanyRemoteDatasourceImpl({http.Client? client})
      : _client = client ?? http.Client();

  @override
  Future<List<CompanyBond>> getCompanies() async {
    final response = await _client.get(Uri.parse(ApiConstants.companiesUrl));
    if (response.statusCode == 200) {
      return CompanyModel.fromJson(json.decode(response.body)).data;
    }
    throw Exception('Failed to load companies: ${response.statusCode}');
  }

  @override
  Future<CompanyDetailModel> getCompanyDetails() async {
    final response =
        await _client.get(Uri.parse(ApiConstants.companyDetailsUrl));
    if (response.statusCode == 200) {
      return CompanyDetailModel.fromJson(json.decode(response.body));
    }
    throw Exception('Failed to load company details: ${response.statusCode}');
  }
}

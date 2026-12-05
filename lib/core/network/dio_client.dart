import 'package:dio/dio.dart';

const recipesApiBaseUrl = 'https://dummyjson.com';

Dio createDio() => Dio(
      BaseOptions(
        baseUrl: recipesApiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Accept': 'application/json'},
        // Let Dio throw only for network errors and 4xx/5xx (the default),
        // so data sources can map status codes in one place.
      ),
    );

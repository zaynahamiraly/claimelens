// File purpose: Reads the API server address supplied when the app is built.

// Defines the api config used in this part of the app.
class ApiConfig {
  const ApiConfig._();

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );
}

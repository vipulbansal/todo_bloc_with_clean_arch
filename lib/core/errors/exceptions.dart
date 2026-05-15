class LocalStorageException implements Exception {
  const LocalStorageException([this.message = 'Local storage operation failed.']);

  final String message;
}

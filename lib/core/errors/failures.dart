abstract class Failure {
  const Failure(this.message);

  final String message;
}

class LocalStorageFailure extends Failure {
  const LocalStorageFailure([super.message = 'Local storage failure.']);
}

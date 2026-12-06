/// What a screen (or part of one) is showing. Sealed, so a `switch` over it
/// must handle every case, and the compiler checks that.
sealed class UiState<T> {
  const UiState();
}

/// Nothing to show yet; a request is running.
final class UiLoading<T> extends UiState<T> {
  const UiLoading();
}

/// The request failed and there is nothing cached to fall back on.
final class UiError<T> extends UiState<T> {
  const UiError(this.message);

  /// User-facing text, usually `AppException.message`.
  final String message;
}

/// The request worked but returned nothing.
final class UiEmpty<T> extends UiState<T> {
  const UiEmpty();
}

/// Data to render.
final class UiData<T> extends UiState<T> {
  const UiData(this.value);

  final T value;
}

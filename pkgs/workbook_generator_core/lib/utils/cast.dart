extension CastExtension on Object {
  T? tryCast<T extends Object>() {
    if (this is T) {
      return this as T;
    }

    return null;
  }
}

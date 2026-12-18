/// Cache the first result of [fn].
ReturnType Function() onceFn<ReturnType>(ReturnType Function() fn) {
  dynamic result;
  bool isFirstTimeRun = true;

  return () {
    if (!isFirstTimeRun) {
      return result as ReturnType;
    }
    result = fn();
    isFirstTimeRun = false;
    return result as ReturnType;
  };
}

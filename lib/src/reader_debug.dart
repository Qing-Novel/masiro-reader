/// Lightweight logging sink for the reader.
///
/// The package does not depend on any logging framework. Hosts can replace
/// [readerLog] with their own implementation if they want diagnostics.
class ReaderLog {
  void i(Object? message, {Object? error, StackTrace? stackTrace}) {}
  void w(Object? message, {Object? error, StackTrace? stackTrace}) {}
  void e(Object? message, {Object? error, StackTrace? stackTrace}) {}
}

ReaderLog readerLog = ReaderLog();

const bool showReaderDebug = false;

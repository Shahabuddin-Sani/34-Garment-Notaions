import 'package:logger/logger.dart';
import 'package:flutter/foundation.dart';

/// Custom log printer with detailed formatting
class AppLogPrinter extends LogPrinter {
  final String className;
  final bool printTime;
  
  AppLogPrinter({
    required this.className,
    this.printTime = true,
  });

  String _getEmoji(Level level) {
    switch (level) {
      case Level.trace: return '🔍';
      case Level.debug: return '🐛';
      case Level.info: return '💡';
      case Level.warning: return '⚠️';
      case Level.error: return '🚨';
      case Level.fatal: return '💥';
      default: return '📝';
    }
  }

  @override
  List<String> log(LogEvent event) {
    final emoji = _getEmoji(event.level);
    final time = printTime ? '[${DateTime.now().toString().split('.')[0]}]' : '';
    
    return [
      '$time $emoji [$className] ${event.message}',
      if (event.error != null) '   ERROR: ${event.error}',
      if (event.stackTrace != null) '   ${event.stackTrace}',
    ];
  }
}

/// Application-wide logging service
class AppLogger {
  static final Map<String, Logger> _loggers = {};
  static Level _globalLogLevel = kDebugMode ? Level.debug : Level.warning;
  
  /// Get logger instance for a specific class
  static Logger getLogger(String className) {
    if (!_loggers.containsKey(className)) {
      _loggers[className] = Logger(
        printer: AppLogPrinter(className: className),
        level: _globalLogLevel,
      );
    }
    return _loggers[className]!;
  }
  
  /// Set global log level
  static void setLogLevel(Level level) {
    _globalLogLevel = level;
    // We cannot change log level of existing loggers directly in newer 'logger' package, 
    // unless we create new ones. We will clear cache.
    _loggers.clear();
  }
  
  /// Enable verbose logging (debug mode)
  static void enableVerbose() {
    setLogLevel(Level.trace);
  }
  
  /// Disable all logging except errors
  static void enableProductionMode() {
    setLogLevel(Level.error);
  }
  
  /// Log pattern generation event
  static void logPatternGeneration(String patternType, Map<String, dynamic> params) {
    final logger = getLogger('PatternGenerator');
    logger.i('Generating pattern: $patternType\nParams: $params');
  }
  
  /// Log SVG export event
  static void logSvgExport(String patternName, int svgSize) {
    final logger = getLogger('SvgExporter');
    logger.i('Exported SVG: $patternName (${svgSize}bytes)');
  }
  
  /// Log error with context
  static void logError(String context, dynamic error, [StackTrace? stackTrace]) {
    final logger = getLogger(context);
    logger.e('Error occurred', error: error, stackTrace: stackTrace);
  }
  
  /// Log performance metric
  static void logPerformance(String operation, Duration duration) {
    final logger = getLogger('Performance');
    logger.d('$operation took ${duration.inMilliseconds}ms');
  }
  
  /// Clear all loggers
  static void dispose() {
    _loggers.clear();
  }
}

/// Mixin for classes that need logging
mixin LoggableMixin {
  Logger? _loggerCache;
  
  Logger get logger {
    _loggerCache ??= AppLogger.getLogger(runtimeType.toString());
    return _loggerCache!;
  }
  
  void logDebug(String message, [dynamic data]) => logger.d(data != null ? '$message: $data' : message);
  void logInfo(String message, [dynamic data]) => logger.i(data != null ? '$message: $data' : message);
  void logWarning(String message, [dynamic data]) => logger.w(data != null ? '$message: $data' : message);
  void logError(String message, dynamic error, [StackTrace? stackTrace]) => 
      logger.e(message, error: error, stackTrace: stackTrace);
  void logTrace(String message, [dynamic data]) => logger.t(data != null ? '$message: $data' : message);
}

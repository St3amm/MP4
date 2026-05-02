package util;

import java.io.File;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.logging.*;

public class AppLogger {

    private static Logger logger;
    private static FileHandler fileHandler;

    public static synchronized Logger getLogger(String appRealPath) {
        if (logger != null) {
            return logger;
        }

        try {
            // Create /log directory inside app if it doesn't exist
            String logDir = appRealPath + File.separator + "log";
            File dir = new File(logDir);
            if (!dir.exists()) {
                dir.mkdirs();
            }

            // File name: Log_YYYYMMDD.log
            String dateStr = new SimpleDateFormat("yyyyMMdd").format(new Date());
            String logPath = logDir + File.separator + "Log_" + dateStr + ".log";

            logger = Logger.getLogger("LoginLogger");
            logger.setUseParentHandlers(false); // suppress console output

            fileHandler = new FileHandler(logPath, true); // append mode
            fileHandler.setFormatter(new SimpleFormatter());
            logger.addHandler(fileHandler);
            logger.setLevel(Level.ALL);

        } catch (IOException e) {
            // Console Fallback
            logger = Logger.getLogger("LoginLogger");
            logger.warning("Failed to initialize file logger: " + e.getMessage());
        }

        return logger;
    }

    public static void info(Logger log, String checkpoint, String description) {
        log.info("[" + checkpoint + "] " + description);
    }
    
    public static void warn(Logger log, String checkpoint, String description) {
        log.warning("[" + checkpoint + "] " + description);
    }

    public static void severe(Logger log, String checkpoint, String description) {
        log.severe("[" + checkpoint + "] " + description);
    }
}
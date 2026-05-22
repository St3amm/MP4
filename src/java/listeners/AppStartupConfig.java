/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package listeners;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;
import utils.DatabaseMigrator;
/**
 *
 * @author bryan flores
 */
@WebListener
public class AppStartupConfig implements ServletContextListener {
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("[System Launch]: Running standard database synchronization sync...");
        DatabaseMigrator.migrateUsers();
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        // App cleanup code if needed
    }
}

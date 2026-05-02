package controller;

import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;
import util.AppLogger;
import util.EncryptionUtil;

import java.io.IOException;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.logging.Logger;
import javax.servlet.ServletContext;
import javax.servlet.ServletException;
import javax.servlet.http.*;

public class ReportServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect(request.getContextPath() + "/error/error_session.jsp");
            return;
        }

        String username = (String) session.getAttribute("username");
        String role = (String) session.getAttribute("role");
        
        ServletContext ctx = getServletContext();
        Logger log = AppLogger.getLogger(ctx.getRealPath("/"));

        // Set Response Headers for PDF Download
        String timestamp = new SimpleDateFormat("yyyyMMdd_HHmmss").format(new java.util.Date());
        String filename = role.equalsIgnoreCase("admin") ? 
                          "Admin_Report_" + timestamp + ".pdf" : 
                          "Guest_Report_" + username + "_" + timestamp + ".pdf";

        response.setContentType("application/pdf");
        response.setHeader("Content-Disposition", "attachment; filename=\"" + filename + "\"");

        AppLogger.info(log, "REPORT_GENERATE", "User '" + username + "' generating " + role + " report.");

        try {
            // Configure Document Size Based on Role
            Document document;
            if (role.equalsIgnoreCase("admin")) {
                document = new Document(PageSize.LETTER); // Admin: LETTER size
            } else {
                document = new Document(new Rectangle(400, 600)); // Guest: Custom narrower size
            }

            PdfWriter writer = PdfWriter.getInstance(document, response.getOutputStream());
            writer.setPageEvent(new ReportFooterEvent(username)); 
            document.open();

            // Report Header
            String reportTitle = role.equalsIgnoreCase("admin") ? "ADMIN REPORT" : "GUEST REPORT";
            Font titleFont = new Font(Font.FontFamily.HELVETICA, 14, Font.BOLD | Font.ITALIC);
            Paragraph title = new Paragraph(reportTitle, titleFont);
            title.setAlignment(Element.ALIGN_CENTER);
            title.setSpacingAfter(15f);
            document.add(title);

            // Timestamp
            String formattedDate = new SimpleDateFormat("yyyy-MM-dd hh:mm a").format(new java.util.Date());
            Paragraph timePara = new Paragraph("Generated on: " + formattedDate, new Font(Font.FontFamily.HELVETICA, 10));
            timePara.setSpacingAfter(15f);
            document.add(timePara);

            // Setup Data Table
            PdfPTable table = new PdfPTable(2);
            table.setWidthPercentage(100);
            
            // Connect to DB and Fetch Data
            String dbURL = (String) ctx.getAttribute("dbURL");
            String dbUser = (String) ctx.getAttribute("dbUser");
            String dbPassword = (String) ctx.getAttribute("dbPassword");

            try (Connection con = DriverManager.getConnection(dbURL, dbUser, dbPassword)) {
                if (role.equalsIgnoreCase("admin")) {
                    table.addCell(new PdfPCell(new Phrase("Username", new Font(Font.FontFamily.HELVETICA, 12, Font.BOLD))));
                    table.addCell(new PdfPCell(new Phrase("Role", new Font(Font.FontFamily.HELVETICA, 12, Font.BOLD))));

                    try (Statement stmt = con.createStatement();
                         ResultSet rs = stmt.executeQuery("SELECT username, role FROM USER_INFO ORDER BY username")) {
                        while (rs.next()) {
                            table.addCell(rs.getString("username"));
                            table.addCell(rs.getString("role"));
                        }
                    }
                } else if (role.equalsIgnoreCase("guest")) {
                    table.addCell(new PdfPCell(new Phrase("Username", new Font(Font.FontFamily.HELVETICA, 12, Font.BOLD))));
                    table.addCell(new PdfPCell(new Phrase("Decrypted Password", new Font(Font.FontFamily.HELVETICA, 12, Font.BOLD))));

                    String query = "SELECT password FROM USER_INFO WHERE username = ?";
                    try (PreparedStatement ps = con.prepareStatement(query)) {
                        ps.setString(1, username);
                        try (ResultSet rs = ps.executeQuery()) {
                            if (rs.next()) {
                                String encryptedDbPass = rs.getString("password");
                                String secretKey = ctx.getInitParameter("secretKey");
                                String cipherAlgorithm = ctx.getInitParameter("cipherAlgorithm");
                                String decryptedPass = EncryptionUtil.decrypt(encryptedDbPass, secretKey, cipherAlgorithm);

                                table.addCell(username);
                                table.addCell(decryptedPass);
                            }
                        }
                    }
                }
            }   
            
            document.add(table);
            document.close();
            
        } catch (Exception e) {
            AppLogger.severe(log, "DB_ERROR", "SQLException during login: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("error/error_4.jsp");
        }
    }

    /**
     * Inner class to handle Page Footer (Owner and Pagination)
     */
    class ReportFooterEvent extends PdfPageEventHelper {
        private final String owner;
        private PdfTemplate totalPages;
        private BaseFont italicFont;

        public ReportFooterEvent(String owner) {
            this.owner = owner;
        }

        @Override
        public void onOpenDocument(PdfWriter writer, Document document) {
            totalPages = writer.getDirectContent().createTemplate(30, 16);
            try {
                italicFont = BaseFont.createFont(BaseFont.HELVETICA_OBLIQUE, BaseFont.WINANSI, BaseFont.NOT_EMBEDDED);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        @Override
        public void onEndPage(PdfWriter writer, Document document) {
            PdfContentByte cb = writer.getDirectContent();
            cb.beginText();
            cb.setFontAndSize(italicFont, 10);
            
            // Left Footer: Owner
            cb.setTextMatrix(document.left(), document.bottom() - 20);
            cb.showText("Owner: " + owner);
            
            // Right Footer: Page X of Y (Writes "Page X of ")
            String text = "Page " + writer.getPageNumber() + " of ";
            float textSize = italicFont.getWidthPoint(text, 10);
            cb.setTextMatrix(document.right() - textSize - 15, document.bottom() - 20);
            cb.showText(text);
            cb.endText();
            
            // Adds template for "Y"
            cb.addTemplate(totalPages, document.right() - 15, document.bottom() - 20);
        }

        @Override
        public void onCloseDocument(PdfWriter writer, Document document) {
            // Fills in the "Y" template on close
            totalPages.beginText();
            totalPages.setFontAndSize(italicFont, 10);
            totalPages.setTextMatrix(0, 0);
            totalPages.showText(String.valueOf(writer.getPageNumber()));
            totalPages.endText();
        }
    }
}
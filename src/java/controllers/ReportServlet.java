package controllers;

import dao.UserDAO;
import dao.AuditLogDAO;
import models.User;
import utils.LoggerUtil;
import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;

import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class ReportServlet extends HttpServlet {

    class HeaderFooterPageEvent extends PdfPageEventHelper {

        private String header;
        private String footer;
        private PdfTemplate totalPageCount;

        public HeaderFooterPageEvent(String header, String footer) {
            this.header = header;
            this.footer = footer;
        }

        @Override
        public void onOpenDocument(PdfWriter writer, Document document) {
            totalPageCount = writer.getDirectContent().createTemplate(30, 16);
        }

        @Override
        public void onEndPage(PdfWriter writer, Document document) {
            PdfContentByte cb = writer.getDirectContent();

            ColumnText.showTextAligned(cb, Element.ALIGN_CENTER, new Phrase(header, FontFactory.getFont(FontFactory.HELVETICA, 10)),
                    (document.right() - document.left()) / 2 + document.leftMargin(), document.top() + 10, 0);

            String pageInfo = footer + "  |  Page " + writer.getPageNumber() + " of ";
            ColumnText.showTextAligned(cb, Element.ALIGN_CENTER, new Phrase(pageInfo, FontFactory.getFont(FontFactory.HELVETICA, 10)),
                    (document.right() - document.left()) / 2 + document.leftMargin(), document.bottom() - 10, 0);

            cb.addTemplate(totalPageCount, (document.right() - document.left()) / 2 + document.leftMargin() + 65, document.bottom() - 10);
        }

        @Override
        public void onCloseDocument(PdfWriter writer, Document document) {
            ColumnText.showTextAligned(totalPageCount, Element.ALIGN_LEFT,
                    new Phrase(String.valueOf(writer.getPageNumber()), FontFactory.getFont(FontFactory.HELVETICA, 10)), 2, 0, 0);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("role") == null) {
            response.sendRedirect(request.getContextPath() + "/views/index.jsp");
            return;
        }

        String currentRole = (String) session.getAttribute("role");
        String currentUsername = (String) session.getAttribute("user");

        // Retrieve the requested report type from the URL
        String reportType = request.getParameter("type");
        if (reportType == null || reportType.isEmpty()) {
            reportType = "personal"; // Default to personal
        }

        // Strict Access Control: Block Guest/Student/Prof from accessing Admin-only reports
        if (!currentRole.equalsIgnoreCase("ADMIN") && !reportType.equals("personal")) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Unauthorized Access: You are only permitted to view your personal records.");
            return;
        }

        // Generate dynamic filename
        String timeStamp = new SimpleDateFormat("yyyyMMddHHmmss").format(new Date());
        String fileName = reportType.toUpperCase() + "_REPORT_" + timeStamp + ".pdf";

        response.setContentType("application/pdf");
        response.setHeader("Content-Disposition", "attachment; filename=\"" + fileName + "\"");

        String headerText = getServletContext().getInitParameter("pdfHeader");
        String footerText = getServletContext().getInitParameter("pdfFooter");
        if (headerText == null) {
            headerText = "System Report";
        }
        if (footerText == null) {
            footerText = "Confidential";
        }

        Document document = new Document(PageSize.A4.rotate());

        // Variable to hold the actual report name for our database logger
        String reportNameForLog = "";

        try {
            PdfWriter writer = PdfWriter.getInstance(document, response.getOutputStream());
            writer.setPageEvent(new HeaderFooterPageEvent(headerText, footerText));
            document.open();

            Font titleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 18);
            Font headerFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12);
            Font dataFont = FontFactory.getFont(FontFactory.HELVETICA, 11);

            // Different report types
            if (reportType.equals("all")) {
                reportNameForLog = "All Records Report";
                Paragraph title = new Paragraph(reportNameForLog, titleFont);
                title.setAlignment(Element.ALIGN_CENTER);
                title.setSpacingAfter(20f);
                document.add(title);

                UserDAO userDAO = new UserDAO(getServletContext());
                List<User> allUsers = userDAO.getAllUsersForReport();

                PdfPTable table = new PdfPTable(2);
                table.setWidthPercentage(100);

                PdfPCell h1 = new PdfPCell(new Phrase("Username", headerFont));
                h1.setBackgroundColor(BaseColor.LIGHT_GRAY);
                h1.setPadding(8f);
                table.addCell(h1);

                PdfPCell h2 = new PdfPCell(new Phrase("User Role", headerFont));
                h2.setBackgroundColor(BaseColor.LIGHT_GRAY);
                h2.setPadding(8f);
                table.addCell(h2);

                if (allUsers != null) {
                    for (User u : allUsers) {
                        String displayUsername = u.getUsername();
                        if (displayUsername != null && displayUsername.equalsIgnoreCase(currentUsername)) {
                            displayUsername += " (*)";
                        }

                        PdfPCell cell1 = new PdfPCell(new Phrase(displayUsername, dataFont));
                        cell1.setPadding(6f);
                        table.addCell(cell1);

                        PdfPCell cell2 = new PdfPCell(new Phrase(u.getUserRole(), dataFont));
                        cell2.setPadding(6f);
                        table.addCell(cell2);
                    }
                }
                document.add(table);

            } else if (reportType.equals("personal")) {
                reportNameForLog = "Personal Records Report";
                Paragraph title = new Paragraph(reportNameForLog, titleFont);
                title.setAlignment(Element.ALIGN_CENTER);
                title.setSpacingAfter(20f);
                document.add(title);

                PdfPTable table = new PdfPTable(2);
                table.setWidthPercentage(100);

                PdfPCell h1 = new PdfPCell(new Phrase("Username", headerFont));
                h1.setBackgroundColor(BaseColor.LIGHT_GRAY);
                h1.setPadding(8f);
                table.addCell(h1);

                PdfPCell h2 = new PdfPCell(new Phrase("User Role", headerFont));
                h2.setBackgroundColor(BaseColor.LIGHT_GRAY);
                h2.setPadding(8f);
                table.addCell(h2);

                PdfPCell cell1 = new PdfPCell(new Phrase(currentUsername, dataFont));
                cell1.setPadding(6f);
                table.addCell(cell1);

                PdfPCell cell2 = new PdfPCell(new Phrase(currentRole, dataFont));
                cell2.setPadding(6f);
                table.addCell(cell2);

                document.add(table);

            } else if (reportType.equals("timebound")) {
                reportNameForLog = "Time-Bound Activity Log";
                String startDate = request.getParameter("startDate");
                String endDate = request.getParameter("endDate");

                String dateRangeText = (startDate != null && endDate != null)
                        ? "(" + startDate + " to " + endDate + ")" : "";

                Paragraph title = new Paragraph(reportNameForLog + " " + dateRangeText, titleFont);
                title.setAlignment(Element.ALIGN_CENTER);
                title.setSpacingAfter(20f);
                document.add(title);

                PdfPTable table = new PdfPTable(4);
                table.setWidthPercentage(100);

                // Adjust column widths so the timestamp and activity get more space than the ID
                table.setWidths(new float[]{1.5f, 2.5f, 4f, 3f});

                String[] headers = {"Log ID", "Username", "Activity", "Timestamp"};
                for (String h : headers) {
                    PdfPCell cell = new PdfPCell(new Phrase(h, headerFont));
                    cell.setBackgroundColor(BaseColor.LIGHT_GRAY);
                    cell.setPadding(8f);
                    table.addCell(cell);
                }

                AuditLogDAO auditDAO = new AuditLogDAO();
                List<String[]> timeBoundLogs = auditDAO.getLogsByDateRange(startDate, endDate);

                // Populate the PDF table rows dynamically
                if (timeBoundLogs != null && !timeBoundLogs.isEmpty()) {
                    for (String[] logRow : timeBoundLogs) {
                        for (String columnData : logRow) {
                            PdfPCell cell = new PdfPCell(new Phrase(columnData != null ? columnData : "N/A", dataFont));
                            cell.setPadding(6f);
                            table.addCell(cell);
                        }
                    }
                } else {
                    // Provide a fallback message if no records exist in that date range
                    PdfPCell emptyCell = new PdfPCell(new Phrase("No logs found for this date range.", dataFont));
                    emptyCell.setColspan(4);
                    emptyCell.setHorizontalAlignment(Element.ALIGN_CENTER);
                    emptyCell.setPadding(10f);
                    table.addCell(emptyCell);
                }

                document.add(table);
            }

            // Close document to finish file writing
            document.close();

            // Log the specific report generation to PostgreSQL via the shared LoggerUtil
            String appPath = request.getServletContext().getRealPath("/");
            LoggerUtil.logReportGeneration(currentUsername, reportNameForLog, fileName, appPath);

        } catch (DocumentException e) {
            throw new IOException("Error generating PDF", e);
        }
    }
}

package controllers;

import java.io.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

public class DownloadFileServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 1. Get the file path from the URL parameter (e.g., "modules/CS101/file.pdf")
        String filePath = request.getParameter("file");

        if (filePath == null || filePath.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing file path.");
            return;
        }

        // 2. Resolve the Project Root
        // getRealPath("") usually returns .../build/web/. 
        // We get the parent twice to reach the root of "fap-grp3/"
        File webRoot = new File(getServletContext().getRealPath(""));
        File projectRoot = webRoot.getParentFile().getParentFile(); 
        
        // 3. Construct the full path based on your specified structure:
        // C:/.../fap-grp3/fap_data/uploads/modules/...
        // OR C:/.../fap-grp3/fap_data/uploads/submissions/...
        File downloadFile = new File(projectRoot.getAbsolutePath() + File.separator 
                                     + "fap_data" + File.separator + "uploads" + File.separator + filePath);

        // 4. Validate existence
        if (!downloadFile.exists()) {
            System.err.println("DEBUG: File not found at: " + downloadFile.getAbsolutePath());
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "File does not exist on server.");
            return;
        }

        // 5. Set MIME type
        String mimeType = getServletContext().getMimeType(downloadFile.getAbsolutePath());
        if (mimeType == null) mimeType = "application/octet-stream";
        
        response.setContentType(mimeType);
        response.setContentLength((int) downloadFile.length());

        // 6. Force download
        String headerKey = "Content-Disposition";
        String headerValue = String.format("attachment; filename=\"%s\"", downloadFile.getName());
        response.setHeader(headerKey, headerValue);

        // 7. Stream file
        try (InputStream in = new FileInputStream(downloadFile);
             OutputStream out = response.getOutputStream()) {
            byte[] buffer = new byte[4096];
            int bytesRead;
            while ((bytesRead = in.read(buffer)) != -1) {
                out.write(buffer, 0, bytesRead);
            }
        }
    }
}
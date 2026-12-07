package com.karaoke.controller;

import com.karaoke.util.DBConnection;
import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/admin")
public class AdminServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        if (!"admin".equals(session.getAttribute("role"))) {
            response.sendRedirect("index.jsp");
            return;
        }

        int adminId = (int) session.getAttribute("userId");
        String action = request.getParameter("action");

        try (Connection conn = DBConnection.getConnection()) {
            if ("update_room".equals(action)) {
                PreparedStatement ps = conn.prepareStatement("UPDATE ROOMS SET status = ? WHERE roomID = ?");
                ps.setString(1, request.getParameter("status"));
                ps.setInt(2, Integer.parseInt(request.getParameter("roomID")));
                ps.executeUpdate();

            } else if ("add_bridge".equals(action)) {
                PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO PACKAGE_FEATURES (packageID, featureID) VALUES (?, ?)");
                ps.setInt(1, Integer.parseInt(request.getParameter("packageID")));
                ps.setInt(2, Integer.parseInt(request.getParameter("featureID")));
                ps.executeUpdate();

            } else if ("remove_bridge".equals(action)) {
                PreparedStatement ps = conn.prepareStatement(
                    "DELETE FROM PACKAGE_FEATURES WHERE packageID = ? AND featureID = ?");
                ps.setInt(1, Integer.parseInt(request.getParameter("packageID")));
                ps.setInt(2, Integer.parseInt(request.getParameter("featureID")));
                ps.executeUpdate();

            } else if ("approve_res".equals(action)) {
                PreparedStatement ps = conn.prepareStatement(
                    "UPDATE RESERVATIONS SET status = ?, adminID = ? WHERE reservationID = ?");
                ps.setString(1, request.getParameter("status"));
                ps.setInt(2, adminId);
                ps.setInt(3, Integer.parseInt(request.getParameter("reservationID")));
                ps.executeUpdate();
            } else if ("create_vip_code".equals(action)) {
                String newCode = request.getParameter("codeString").trim().toUpperCase();
                PreparedStatement ps = conn.prepareStatement(
                    "INSERT INTO VIP_CODES (codeString, createdByAdminID) VALUES (?, ?)");
                ps.setString(1, newCode);
                ps.setInt(2, adminId);
                ps.executeUpdate();
            }
            response.sendRedirect("admin-dashboard.jsp?msg=Updated+successfully");
        } catch (Exception e) {
            response.sendRedirect("admin-dashboard.jsp?error=" + e.getMessage());
        }
    }
}
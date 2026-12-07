package com.karaoke.controller;

import com.karaoke.util.DBConnection;
import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/auth")
public class AuthServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("login".equals(action)) {
            handleLogin(request, response);
        } else if ("register".equals(action)) {
            handleRegister(request, response);
        } else if ("redeem_vip".equals(action)) {
            handleRedeemVip(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if ("logout".equals(request.getParameter("action"))) {
            request.getSession().invalidate();
            response.sendRedirect("index.jsp");
        }
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String role = request.getParameter("role");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        try (Connection conn = DBConnection.getConnection()) {
            if ("admin".equals(role)) {
                PreparedStatement ps = conn.prepareStatement(
                    "SELECT adminID, fullname FROM ADMIN WHERE email = ? AND password = ?");
                ps.setString(1, email);
                ps.setString(2, password);
                ResultSet rs = ps.executeQuery();
                if (rs.next()) {
                    HttpSession session = request.getSession();
                    session.setAttribute("userId", rs.getInt("adminID"));
                    session.setAttribute("userName", rs.getString("fullname"));
                    session.setAttribute("role", "admin");
                    response.sendRedirect("admin-dashboard.jsp");
                    return;
                }
            } else {
                PreparedStatement ps = conn.prepareStatement(
                    "SELECT customerID, fullName FROM CUSTOMERS WHERE email = ? AND password = ?");
                ps.setString(1, email);
                ps.setString(2, password);
                ResultSet rs = ps.executeQuery();
                if (rs.next()) {
                    int custId = rs.getInt("customerID");
                    HttpSession session = request.getSession();
                    session.setAttribute("userId", custId);
                    session.setAttribute("userName", rs.getString("fullName"));
                    session.setAttribute("role", "customer");

                    PreparedStatement memPs = conn.prepareStatement(
                        "SELECT membershipStatus FROM MEMBER WHERE customerID = ?");
                    memPs.setInt(1, custId);
                    ResultSet memRs = memPs.executeQuery();
                    session.setAttribute("isMember", memRs.next());

                    response.sendRedirect("rooms.jsp");
                    return;
                }
            }
            response.sendRedirect("index.jsp?error=Invalid+credentials");
        } catch (Exception e) {
            response.sendRedirect("index.jsp?error=" + e.getMessage());
        }
    }

    private void handleRegister(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);

            PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO CUSTOMERS (fullName, email, phone, password) VALUES (?, ?, ?, ?)");
            ps.setString(1, fullName);
            ps.setString(2, email);
            ps.setString(3, phone);
            ps.setString(4, password);
            ps.executeUpdate();

            PreparedStatement idPs = conn.prepareStatement("SELECT customerID FROM CUSTOMERS WHERE email = ?");
            idPs.setString(1, email);
            ResultSet rs = idPs.executeQuery();
            rs.next();
            int newId = rs.getInt(1);

            // All new accounts start as Standard Guest (NON_MEMBER) until they redeem a VIP code
            PreparedStatement subPs = conn.prepareStatement(
                "INSERT INTO NON_MEMBER (customerID, guestDiscount) VALUES (?, 0.00)");
            subPs.setInt(1, newId);
            subPs.executeUpdate();

            conn.commit();
            response.sendRedirect("index.jsp?msg=Account+created!+Sign+in+and+enter+a+VIP+code+to+upgrade.");
        } catch (Exception e) {
            response.sendRedirect("register.jsp?error=" + e.getMessage());
        }
    }

    private void handleRedeemVip(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession();
        if (!"customer".equals(session.getAttribute("role"))) {
            response.sendRedirect("index.jsp");
            return;
        }

        int custId = (int) session.getAttribute("userId");
        String rawCode = request.getParameter("vipCode");
        if (rawCode == null || rawCode.trim().isEmpty()) {
            response.sendRedirect("profile.jsp?error=" + java.net.URLEncoder.encode("Please enter a VIP code.", "UTF-8"));
            return;
        }
        String code = rawCode.trim().toUpperCase();

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);

            // Note: Change VIP_CODES to CODES if your Oracle table is named CODES
            PreparedStatement chk = conn.prepareStatement(
                "SELECT codeID, customerID FROM VIP_CODES WHERE UPPER(codeString) = ?");
            chk.setString(1, code);
            ResultSet rs = chk.executeQuery();

            if (!rs.next()) {
                response.sendRedirect("profile.jsp?error=" + java.net.URLEncoder.encode("Invalid VIP code. Please check and try again.", "UTF-8"));
                return;
            }
            if (rs.getObject("customerID") != null) {
                response.sendRedirect("profile.jsp?error=" + java.net.URLEncoder.encode("This VIP code has already been claimed.", "UTF-8"));
                return;
            }

            PreparedStatement updCode = conn.prepareStatement(
                "UPDATE VIP_CODES SET customerID = ?, claimedDate = SYSDATE WHERE codeID = ?");
            updCode.setInt(1, custId);
            updCode.setInt(2, rs.getInt("codeID"));
            updCode.executeUpdate();

            PreparedStatement delNon = conn.prepareStatement("DELETE FROM NON_MEMBER WHERE customerID = ?");
            delNon.setInt(1, custId);
            delNon.executeUpdate();

            PreparedStatement chkMem = conn.prepareStatement("SELECT customerID FROM MEMBER WHERE customerID = ?");
            chkMem.setInt(1, custId);
            if (!chkMem.executeQuery().next()) {
                PreparedStatement insMem = conn.prepareStatement(
                    "INSERT INTO MEMBER (customerID, membershipDate, membershipExpiry, membershipStatus) " +
                    "VALUES (?, SYSDATE, ADD_MONTHS(SYSDATE, 12), 'Active')");
                insMem.setInt(1, custId);
                insMem.executeUpdate();
            }

            conn.commit();
            session.setAttribute("isMember", true);
            response.sendRedirect("profile.jsp?msg=" + java.net.URLEncoder.encode("VIP Membership Activated! You now get 10% off all bookings.", "UTF-8"));
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("profile.jsp?error=" + java.net.URLEncoder.encode("Error: " + e.getMessage(), "UTF-8"));
        }
    }
}
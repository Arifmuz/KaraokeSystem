package com.karaoke.controller;

import com.karaoke.util.DBConnection;
import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/payment")
public class PaymentServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int resId = Integer.parseInt(request.getParameter("reservationID"));
        String method = request.getParameter("paymentMethod");
        double amount = Double.parseDouble(request.getParameter("amountPaid"));

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);

            PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO PAYMENTS (reservationID, paymentMethod, amountPaid, paymentStatus) VALUES (?, ?, ?, 'Paid')");
            ps.setInt(1, resId);
            ps.setString(2, method);
            ps.setDouble(3, amount);
            ps.executeUpdate();

            PreparedStatement upd = conn.prepareStatement(
                "UPDATE RESERVATIONS SET status = 'Confirmed' WHERE reservationID = ?");
            upd.setInt(1, resId);
            upd.executeUpdate();

            conn.commit();
            response.sendRedirect("payment.jsp?resId=" + resId + "&msg=Payment+confirmed!");
        } catch (Exception e) {
            response.sendRedirect("payment.jsp?resId=" + resId + "&error=" + e.getMessage());
        }
    }
}
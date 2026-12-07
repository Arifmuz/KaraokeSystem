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

        // Append non-sensitive payment detail for the receipt
        String recordedMethod = method;
        if ("Online Banking (FPX)".equals(method)) {
            String bank = request.getParameter("fpxBank");
            if (bank != null && !bank.isEmpty()) {
                recordedMethod = "FPX (" + bank + ")";
            }
        } else if ("Credit / Debit Card".equals(method)) {
            String cardNum = request.getParameter("cardNumber");
            if (cardNum != null) {
                String digitsOnly = cardNum.replaceAll("\\D", "");
                if (digitsOnly.length() >= 4) {
                    String last4 = digitsOnly.substring(digitsOnly.length() - 4);
                    recordedMethod = "Card (•••• " + last4 + ")";
                }
            }
        } else if ("Touch 'n Go eWallet".equals(method)) {
            String phone = request.getParameter("ewalletPhone");
            if (phone != null && !phone.isEmpty()) {
                recordedMethod = "TNG eWallet (" + phone + ")";
            }
        }

        try (Connection conn = DBConnection.getConnection()) {
            conn.setAutoCommit(false);

            PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO PAYMENTS (reservationID, paymentMethod, amountPaid, paymentStatus) VALUES (?, ?, ?, 'Paid')");
            ps.setInt(1, resId);
            ps.setString(2, recordedMethod);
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
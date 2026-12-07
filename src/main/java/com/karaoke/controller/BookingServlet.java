package com.karaoke.controller;

import com.karaoke.util.DBConnection;
import java.io.IOException;
import java.sql.*;
import java.time.Duration;
import java.time.LocalDateTime;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/booking")
public class BookingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        if (!"customer".equals(session.getAttribute("role"))) {
            response.sendRedirect("index.jsp");
            return;
        }

        int customerId = (int) session.getAttribute("userId");
        String action = request.getParameter("action");

        try (Connection conn = DBConnection.getConnection()) {
            if ("create".equals(action)) {
                int roomId = Integer.parseInt(request.getParameter("roomID"));
                String resDate = request.getParameter("reservationDate");
                String startStr = resDate + "T" + request.getParameter("startTime") + ":00";
                String endStr = resDate + "T" + request.getParameter("endTime") + ":00";
                String addInfo = request.getParameter("addInfo");

                LocalDateTime startDt = LocalDateTime.parse(startStr);
                LocalDateTime endDt = LocalDateTime.parse(endStr);
                double hours = Math.max(Duration.between(startDt, endDt).toMinutes() / 60.0, 1.0);

                PreparedStatement chk = conn.prepareStatement(
                    "SELECT COUNT(*) FROM RESERVATIONS WHERE roomID = ? " +
                    "AND reservationDate = TO_DATE(?, 'YYYY-MM-DD') " +
                    "AND status IN ('Pending', 'Confirmed') AND (? < endTime AND ? > startTime)");
                chk.setInt(1, roomId);
                chk.setString(2, resDate);
                chk.setTimestamp(3, Timestamp.valueOf(startDt));
                chk.setTimestamp(4, Timestamp.valueOf(endDt));
                ResultSet chkRs = chk.executeQuery();
                chkRs.next();

                if (chkRs.getInt(1) > 0) {
                    response.sendRedirect("rooms.jsp?error=Room+is+already+booked+for+that+time+slot");
                    return;
                }

                PreparedStatement ratePs = conn.prepareStatement(
                    "SELECT p.pricePerHour FROM ROOMS r JOIN PACKAGES p ON r.packageID = p.packageID WHERE r.roomID = ?");
                ratePs.setInt(1, roomId);
                ResultSet rateRs = ratePs.executeQuery();
                rateRs.next();
                double rate = rateRs.getDouble(1);

                PreparedStatement nmPs = conn.prepareStatement("SELECT guestDiscount FROM NON_MEMBER WHERE customerID = ?");
                nmPs.setInt(1, customerId);
                ResultSet nmRs = nmPs.executeQuery();
                double discount = nmRs.next() ? nmRs.getDouble(1) : (rate * hours * 0.10);
                double totalPrice = Math.max((rate * hours) - discount, 0.0);

                PreparedStatement ins = conn.prepareStatement(
                    "INSERT INTO RESERVATIONS (customerID, roomID, reservationDate, startTime, endTime, totalPrice, status, addInfo) " +
                    "VALUES (?, ?, TO_DATE(?, 'YYYY-MM-DD'), ?, ?, ?, 'Pending', ?)");
                ins.setInt(1, customerId);
                ins.setInt(2, roomId);
                ins.setString(3, resDate);
                ins.setTimestamp(4, Timestamp.valueOf(startDt));
                ins.setTimestamp(5, Timestamp.valueOf(endDt));
                ins.setDouble(6, totalPrice);
                ins.setString(7, addInfo);
                ins.executeUpdate();

                response.sendRedirect("my-reservations.jsp?msg=Room+reserved!+Please+complete+payment.");

            } else if ("reschedule".equals(action)) {
                int origId = Integer.parseInt(request.getParameter("reservationID"));
                String newDate = request.getParameter("newDate");
                Timestamp newStart = Timestamp.valueOf(newDate + " " + request.getParameter("newStart") + ":00");
                Timestamp newEnd = Timestamp.valueOf(newDate + " " + request.getParameter("newEnd") + ":00");

                PreparedStatement oldPs = conn.prepareStatement(
                    "SELECT roomID, totalPrice, addInfo FROM RESERVATIONS WHERE reservationID = ?");
                oldPs.setInt(1, origId);
                ResultSet oldRs = oldPs.executeQuery();
                oldRs.next();

                PreparedStatement upd = conn.prepareStatement(
                    "UPDATE RESERVATIONS SET status = 'Rescheduled' WHERE reservationID = ?");
                upd.setInt(1, origId);
                upd.executeUpdate();

                PreparedStatement ins = conn.prepareStatement(
                    "INSERT INTO RESERVATIONS (customerID, roomID, reservationDate, startTime, endTime, totalPrice, status, addInfo, originalReservationID) " +
                    "VALUES (?, ?, TO_DATE(?, 'YYYY-MM-DD'), ?, ?, ?, 'Pending', ?, ?)");
                ins.setInt(1, customerId);
                ins.setInt(2, oldRs.getInt("roomID"));
                ins.setString(3, newDate);
                ins.setTimestamp(4, newStart);
                ins.setTimestamp(5, newEnd);
                ins.setDouble(6, oldRs.getDouble("totalPrice"));
                ins.setString(7, oldRs.getString("addInfo"));
                ins.setInt(8, origId);
                ins.executeUpdate();

                response.sendRedirect("my-reservations.jsp?msg=Reservation+rescheduled!");

            } else if ("delete".equals(action)) {
                int resId = Integer.parseInt(request.getParameter("reservationID"));
                PreparedStatement del = conn.prepareStatement(
                    "DELETE FROM RESERVATIONS WHERE reservationID = ? AND status = 'Pending'");
                del.setInt(1, resId);
                del.executeUpdate();
                response.sendRedirect("my-reservations.jsp?msg=Pending+reservation+deleted.");
            }
        } catch (Exception e) {
            response.sendRedirect("my-reservations.jsp?error=" + e.getMessage());
        }
    }
}
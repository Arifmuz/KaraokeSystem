<%@ page import="java.sql.*, com.karaoke.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (!"customer".equals(session.getAttribute("role"))) { response.sendRedirect("index.jsp"); return; }
    int userId = (int) session.getAttribute("userId");
%>
<!DOCTYPE html>
<html>
<head>
    <title>My Reservations - P10 Family Karaoke</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<nav class="navbar navbar-expand-lg navbar-dark bg-dark mb-4">
  <div class="container">
    <a class="navbar-brand fw-bold" href="rooms.jsp">P10 Family Karaoke</a>
    <div class="navbar-nav ms-auto">
      <a class="nav-link" href="rooms.jsp">Book Room</a>
      <a class="nav-link active" href="my-reservations.jsp">My Reservations</a>
      <a class="nav-link text-warning" href="auth?action=logout">Logout</a>
    </div>
  </div>
</nav>
<div class="container pb-5">
  <h3 class="mb-3">My Reservations</h3>
  <% if (request.getParameter("msg") != null) { %><div class="alert alert-success"><%= request.getParameter("msg") %></div><% } %>
  <% if (request.getParameter("error") != null) { %><div class="alert alert-danger"><%= request.getParameter("error") %></div><% } %>
  <table class="table table-bordered bg-white shadow-sm">
    <thead class="table-dark">
      <tr><th>ID</th><th>Room</th><th>Date & Time</th><th>Total (RM)</th><th>Status</th><th>Rescheduled From</th><th>Actions</th></tr>
    </thead>
    <tbody>
    <%
      try (Connection conn = DBConnection.getConnection();
           PreparedStatement ps = conn.prepareStatement(
              "SELECT res.reservationID, r.roomName, TO_CHAR(res.reservationDate, 'YYYY-MM-DD') rdate, " +
              "TO_CHAR(res.startTime, 'HH24:MI') stime, TO_CHAR(res.endTime, 'HH24:MI') etime, " +
              "res.totalPrice, res.status, res.originalReservationID " +
              "FROM RESERVATIONS res JOIN ROOMS r ON res.roomID = r.roomID " +
              "WHERE res.customerID = ? ORDER BY res.reservationID DESC")) {
        ps.setInt(1, userId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
          int resId = rs.getInt("reservationID");
          String status = rs.getString("status");
          int origId = rs.getInt("originalReservationID");
    %>
      <tr>
        <td>#<%= resId %></td>
        <td><%= rs.getString("roomName") %></td>
        <td><%= rs.getString("rdate") %> (<%= rs.getString("stime") %> - <%= rs.getString("etime") %>)</td>
        <td><%= String.format("%.2f", rs.getDouble("totalPrice")) %></td>
        <td><span class="badge bg-secondary"><%= status %></span></td>
        <td><%= origId > 0 ? "#" + origId : "-" %></td>
        <td>
          <% if ("Pending".equals(status)) { %>
            <a href="payment.jsp?resId=<%= resId %>" class="btn btn-success btn-sm">Pay Now</a>
            <form action="booking" method="POST" class="d-inline">
              <input type="hidden" name="action" value="delete">
              <input type="hidden" name="reservationID" value="<%= resId %>">
              <button class="btn btn-danger btn-sm">Delete</button>
            </form>
          <% } else if ("Confirmed".equals(status)) { %>
            <a href="payment.jsp?resId=<%= resId %>" class="btn btn-outline-primary btn-sm">Receipt</a>
            <form action="booking" method="POST" class="d-flex gap-1 mt-1">
              <input type="hidden" name="action" value="reschedule">
              <input type="hidden" name="reservationID" value="<%= resId %>">
              <input type="date" name="newDate" class="form-control form-control-sm" required>
              <input type="time" name="newStart" class="form-control form-control-sm" required>
              <input type="time" name="newEnd" class="form-control form-control-sm" required>
              <button class="btn btn-warning btn-sm">Reschedule</button>
            </form>
          <% } %>
        </td>
      </tr>
    <% } } %>
    </tbody>
  </table>
</div>
</body>
</html>
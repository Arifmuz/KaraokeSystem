<%@ page import="java.sql.*, com.karaoke.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (!"customer".equals(session.getAttribute("role"))) { response.sendRedirect("index.jsp"); return; }
    int resId = Integer.parseInt(request.getParameter("resId"));
%>
<!DOCTYPE html>
<html>
<head>
    <title>Payment & Receipt - P10 Family Karaoke</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<div class="container py-5">
  <div class="card shadow-sm col-md-6 mx-auto p-4">
  <%
    try (Connection conn = DBConnection.getConnection()) {
      PreparedStatement ps = conn.prepareStatement(
          "SELECT res.reservationID, r.roomName, p.packageName, TO_CHAR(res.reservationDate, 'YYYY-MM-DD') rdate, res.totalPrice " +
          "FROM RESERVATIONS res JOIN ROOMS r ON res.roomID = r.roomID JOIN PACKAGES p ON r.packageID = p.packageID " +
          "WHERE res.reservationID = ?");
      ps.setInt(1, resId);
      ResultSet rs = ps.executeQuery();
      rs.next();
      double total = rs.getDouble("totalPrice");

      PreparedStatement payPs = conn.prepareStatement(
          "SELECT paymentID, paymentMethod, amountPaid, TO_CHAR(paymentDate, 'YYYY-MM-DD HH24:MI') pdate FROM PAYMENTS WHERE reservationID = ?");
      payPs.setInt(1, resId);
      ResultSet payRs = payPs.executeQuery();
  %>
    <h4>Booking Payment & Receipt — #<%= resId %></h4>
    <p><strong>Room:</strong> <%= rs.getString("roomName") %> (<%= rs.getString("packageName") %>)<br>
       <strong>Date:</strong> <%= rs.getString("rdate") %><br>
       <strong>Total Amount:</strong> RM <%= String.format("%.2f", total) %></p>
    <% if (payRs.next()) { %>
      <div class="alert alert-success">
        <strong>PAID RECEIPT #<%= payRs.getInt("paymentID") %></strong><br>
        Method: <%= payRs.getString("paymentMethod") %><br>
        Paid: RM <%= String.format("%.2f", payRs.getDouble("amountPaid")) %><br>
        Date: <%= payRs.getString("pdate") %>
      </div>
      <a href="my-reservations.jsp" class="btn btn-dark">Back to My Reservations</a>
    <% } else { %>
      <form action="payment" method="POST">
        <input type="hidden" name="reservationID" value="<%= resId %>">
        <input type="hidden" name="amountPaid" value="<%= total %>">
        <div class="mb-3">
          <label>Payment Method</label>
          <select name="paymentMethod" class="form-select">
            <option>Online Banking (FPX)</option>
            <option>Credit/Debit Card</option>
            <option>Touch 'n Go eWallet</option>
          </select>
        </div>
        <button class="btn btn-success w-100">Confirm & Pay RM <%= String.format("%.2f", total) %></button>
      </form>
    <% } } %>
  </div>
</div>
</body>
</html>
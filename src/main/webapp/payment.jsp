<%@ page import="java.sql.*, com.karaoke.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (!"customer".equals(session.getAttribute("role"))) { response.sendRedirect("index.jsp"); return; }
    int resId = Integer.parseInt(request.getParameter("resId"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Checkout &amp; Receipt — P10 Family Karaoke</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body class="py-5">
<div class="container">
  <div class="card auth-card col-md-6 col-lg-5 mx-auto p-4 p-md-5">
  <%
    try (Connection conn = DBConnection.getConnection()) {
      PreparedStatement ps = conn.prepareStatement(
          "SELECT res.reservationID, r.roomName, p.packageName, TO_CHAR(res.reservationDate, 'YYYY-MM-DD') rdate, " +
          "TO_CHAR(res.startTime, 'HH24:MI') stime, TO_CHAR(res.endTime, 'HH24:MI') etime, res.totalPrice " +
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
    <div class="d-flex justify-content-between align-items-center mb-3">
      <span class="fw-bold text-primary"><i class="bi bi-mic-fill me-1"></i> P10 Family Karaoke</span>
      <span class="badge bg-light text-dark border">Booking #<%= resId %></span>
    </div>

    <div class="bg-light rounded-3 p-3 mb-4">
      <div class="d-flex justify-content-between mb-1">
        <span class="text-muted small">Suite</span>
        <span class="fw-semibold"><%= rs.getString("roomName") %> (<%= rs.getString("packageName") %>)</span>
      </div>
      <div class="d-flex justify-content-between mb-1">
        <span class="text-muted small">Date &amp; Time</span>
        <span class="fw-semibold"><%= rs.getString("rdate") %> | <%= rs.getString("stime") %>–<%= rs.getString("etime") %></span>
      </div>
      <hr class="my-2">
      <div class="d-flex justify-content-between align-items-center">
        <span class="fw-bold">Total Amount</span>
        <span class="h4 fw-bold text-success mb-0">RM <%= String.format("%.2f", total) %></span>
      </div>
    </div>

    <% if (payRs.next()) { %>
      <div class="border border-success-subtle bg-success-subtle rounded-3 p-3 mb-4 text-success-emphasis">
        <div class="fw-bold mb-1"><i class="bi bi-patch-check-fill me-1"></i> Payment Confirmed (Receipt #<%= payRs.getInt("paymentID") %>)</div>
        <div class="small">Method: <%= payRs.getString("paymentMethod") %></div>
        <div class="small">Paid on: <%= payRs.getString("pdate") %></div>
      </div>
      <div class="d-flex gap-2">
        <button onclick="window.print()" class="btn btn-outline-dark w-50"><i class="bi bi-printer me-1"></i> Print</button>
        <a href="my-reservations.jsp" class="btn btn-brand w-50">Done</a>
      </div>
    <% } else { %>
      <form action="payment" method="POST">
        <input type="hidden" name="reservationID" value="<%= resId %>">
        <input type="hidden" name="amountPaid" value="<%= total %>">
        <div class="mb-4">
          <label class="form-label fw-semibold small">Select Payment Method</label>
          <select name="paymentMethod" class="form-select">
            <option>Online Banking (FPX)</option>
            <option>Credit / Debit Card</option>
            <option>Touch 'n Go eWallet</option>
          </select>
        </div>
        <button class="btn btn-success w-100 py-2 fw-semibold">
          <i class="bi bi-lock-fill me-1"></i> Pay RM <%= String.format("%.2f", total) %> Now
        </button>
      </form>
      <a href="my-reservations.jsp" class="btn btn-link text-muted btn-sm w-100 mt-2">Pay Later</a>
    <% } } %>
  </div>
</div>
</body>
</html>
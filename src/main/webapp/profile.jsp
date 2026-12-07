<%@ page import="java.sql.*, com.karaoke.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (!"customer".equals(session.getAttribute("role"))) { response.sendRedirect("index.jsp"); return; }
    int userId = (int) session.getAttribute("userId");
    boolean isMember = Boolean.TRUE.equals(session.getAttribute("isMember"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>My Profile — P10 Family Karaoke</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body>
<nav class="navbar navbar-expand-lg navbar-dark navbar-lounge mb-4">
  <div class="container">
    <a class="navbar-brand" href="rooms.jsp"><i class="bi bi-mic-fill text-info me-2"></i>P10 Family Karaoke</a>
    <div class="navbar-nav ms-auto align-items-center gap-2">
      <a class="nav-link active fw-semibold" href="rooms.jsp">Suites</a>
      <a class="nav-link" href="my-reservations.jsp">My Reservations</a>
      <a class="nav-link" href="profile.jsp">Profile</a>
      <span class="badge bg-light text-dark ms-2"><%= session.getAttribute("userName") %></span>
      <a class="btn btn-outline-light btn-sm ms-2" href="auth?action=logout">Logout</a>
    </div>
  </div>
</nav>
</nav>

<div class="container pb-5">
  <div class="row justify-content-center">
    <div class="col-md-7 col-lg-6">
      <% if (request.getParameter("msg") != null) { %><div class="alert alert-success"><%= request.getParameter("msg") %></div><% } %>
      <% if (request.getParameter("error") != null) { %><div class="alert alert-danger"><%= request.getParameter("error") %></div><% } %>

      <%
        try (Connection conn = DBConnection.getConnection()) {
          PreparedStatement ps = conn.prepareStatement("SELECT fullName, email, phone FROM CUSTOMERS WHERE customerID = ?");
          ps.setInt(1, userId);
          ResultSet rs = ps.executeQuery();
          rs.next();

          String expiryDate = null;
          if (isMember) {
            PreparedStatement mPs = conn.prepareStatement("SELECT TO_CHAR(membershipExpiry, 'YYYY-MM-DD') FROM MEMBER WHERE customerID = ?");
            mPs.setInt(1, userId);
            ResultSet mRs = mPs.executeQuery();
            if (mRs.next()) expiryDate = mRs.getString(1);
          }
      %>
      <div class="card card-modern p-4 mb-4">
        <div class="d-flex justify-content-between align-items-center mb-3">
          <h4 class="fw-bold mb-0">Account Profile</h4>
          <% if (isMember) { %>
            <span class="badge bg-success-subtle text-success border border-success-subtle px-3 py-2 rounded-pill">
              <i class="bi bi-stars me-1"></i> VIP Member
            </span>
          <% } else { %>
            <span class="badge bg-secondary-subtle text-secondary px-3 py-2 rounded-pill">Standard Guest</span>
          <% } %>
        </div>

        <div class="mb-2"><span class="text-muted small">Full Name:</span> <strong><%= rs.getString("fullName") %></strong></div>
        <div class="mb-2"><span class="text-muted small">Email:</span> <strong><%= rs.getString("email") %></strong></div>
        <div class="mb-2"><span class="text-muted small">Phone:</span> <strong><%= rs.getString("phone") %></strong></div>
        <% if (isMember && expiryDate != null) { %>
          <div class="mt-3 p-3 bg-success-subtle rounded-3 text-success-emphasis small">
            <i class="bi bi-check-circle-fill me-1"></i> Your VIP Membership is active until <strong><%= expiryDate %></strong> (10% automatic discount on all bookings).
          </div>
        <% } %>
      </div>

      <% if (!isMember) { %>
      <div class="card card-modern p-4">
        <h5 class="fw-bold mb-1"><i class="bi bi-ticket-perforated text-primary me-2"></i>Activate VIP Membership</h5>
        <p class="text-muted small mb-3">Received a VIP promo code via email or in-store? Enter it below to unlock your VIP badge and 10% discount.</p>
        <form action="auth" method="POST" class="d-flex gap-2">
          <input type="hidden" name="action" value="redeem_vip">
          <input type="text" name="vipCode" class="form-control text-uppercase" placeholder="e.g. P10VIP2026" required>
          <button type="submit" class="btn btn-brand">Activate</button>
        </form>
      </div>
      <% } } %>
    </div>
  </div>
</div>
</body>
</html>
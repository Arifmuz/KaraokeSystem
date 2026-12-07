<%@ page import="java.sql.*, com.karaoke.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (!"customer".equals(session.getAttribute("role"))) { response.sendRedirect("index.jsp"); return; }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Rooms - P10 Family Karaoke</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<nav class="navbar navbar-expand-lg navbar-dark bg-dark mb-4">
  <div class="container">
    <a class="navbar-brand fw-bold" href="rooms.jsp">P10 Family Karaoke</a>
    <div class="navbar-nav ms-auto">
      <a class="nav-link active" href="rooms.jsp">Book Room</a>
      <a class="nav-link" href="my-reservations.jsp">My Reservations</a>
      <a class="nav-link text-warning" href="auth?action=logout">Logout (<%= session.getAttribute("userName") %>)</a>
    </div>
  </div>
</nav>
<div class="container pb-5">
  <h3 class="mb-3">Available Karaoke Rooms & Packages</h3>
  <% if (request.getParameter("error") != null) { %><div class="alert alert-danger"><%= request.getParameter("error") %></div><% } %>
  <div class="row">
  <%
    try (Connection conn = DBConnection.getConnection();
         Statement st = conn.createStatement();
         ResultSet rs = st.executeQuery(
            "SELECT r.roomID, r.roomName, r.capacity, r.status, p.packageName, p.pricePerHour, " +
            "LISTAGG(f.featureName, ', ') WITHIN GROUP (ORDER BY f.featureName) AS features " +
            "FROM ROOMS r JOIN PACKAGES p ON r.packageID = p.packageID " +
            "LEFT JOIN PACKAGE_FEATURES pf ON p.packageID = pf.packageID " +
            "LEFT JOIN FEATURES f ON pf.featureID = f.featureID " +
            "GROUP BY r.roomID, r.roomName, r.capacity, r.status, p.packageName, p.pricePerHour ORDER BY r.roomID")) {
      while (rs.next()) {
  %>
    <div class="col-md-4 mb-4">
      <div class="card h-100 shadow-sm p-3">
        <span class="badge bg-primary mb-2 w-50"><%= rs.getString("packageName") %> Package</span>
        <h5><%= rs.getString("roomName") %></h5>
        <p class="text-muted mb-1">Capacity: <%= rs.getInt("capacity") %> pax | Status: <strong><%= rs.getString("status") %></strong></p>
        <p class="mb-2"><strong>Features:</strong> <%= rs.getString("features") != null ? rs.getString("features") : "Standard" %></p>
        <h5 class="text-success">RM <%= String.format("%.2f", rs.getDouble("pricePerHour")) %> / hr</h5>
        <% if ("Available".equals(rs.getString("status"))) { %>
        <hr>
        <form action="booking" method="POST">
          <input type="hidden" name="action" value="create">
          <input type="hidden" name="roomID" value="<%= rs.getInt("roomID") %>">
          <div class="mb-2"><label class="small">Date</label><input type="date" name="reservationDate" class="form-control form-control-sm" required></div>
          <div class="row mb-2">
            <div class="col"><label class="small">Start</label><input type="time" name="startTime" class="form-control form-control-sm" required></div>
            <div class="col"><label class="small">End</label><input type="time" name="endTime" class="form-control form-control-sm" required></div>
          </div>
          <div class="mb-2"><input type="text" name="addInfo" placeholder="Notes (e.g. Birthday)" class="form-control form-control-sm"></div>
          <button class="btn btn-dark btn-sm w-100">Reserve Room</button>
        </form>
        <% } %>
      </div>
    </div>
  <% } } %>
  </div>
</div>
</body>
</html>
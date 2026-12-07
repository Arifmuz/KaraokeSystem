<%@ page import="java.sql.*, java.util.*, com.karaoke.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (!"admin".equals(session.getAttribute("role"))) { response.sendRedirect("index.jsp"); return; }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard - P10 Family Karaoke</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<nav class="navbar navbar-expand-lg navbar-dark bg-dark mb-4">
  <div class="container">
    <a class="navbar-brand fw-bold" href="admin-dashboard.jsp">P10 Karaoke — Admin</a>
    <div class="navbar-nav ms-auto">
      <a class="nav-link text-warning" href="auth?action=logout">Logout (<%= session.getAttribute("userName") %>)</a>
    </div>
  </div>
</nav>
<div class="container pb-5">
  <% if (request.getParameter("msg") != null) { %><div class="alert alert-success"><%= request.getParameter("msg") %></div><% } %>
  <% if (request.getParameter("error") != null) { %><div class="alert alert-danger"><%= request.getParameter("error") %></div><% } %>

  <%
    List<String> pkgLabels = new ArrayList<>();
    List<Double> pkgRevs = new ArrayList<>();
    try (Connection conn = DBConnection.getConnection()) {
      ResultSet chartRs = conn.createStatement().executeQuery(
          "SELECT p.packageName, NVL(SUM(pay.amountPaid), 0) rev FROM PACKAGES p " +
          "LEFT JOIN ROOMS r ON p.packageID = r.packageID " +
          "LEFT JOIN RESERVATIONS res ON r.roomID = res.roomID " +
          "LEFT JOIN PAYMENTS pay ON res.reservationID = pay.reservationID AND pay.paymentStatus = 'Paid' " +
          "GROUP BY p.packageName");
      while (chartRs.next()) {
        pkgLabels.add("\"" + chartRs.getString("packageName") + "\"");
        pkgRevs.add(chartRs.getDouble("rev"));
      }
  %>
  <div class="row mb-4">
    <div class="col-md-6">
      <div class="card shadow-sm p-3">
        <h5>Revenue by Package (RM)</h5>
        <canvas id="revChart"></canvas>
      </div>
    </div>
    <div class="col-md-6">
      <div class="card shadow-sm p-3">
        <h5>Manage Package Features (Bridge Table)</h5>
        <form action="admin" method="POST" class="row g-2 mb-3">
          <input type="hidden" name="action" value="add_bridge">
          <div class="col">
            <select name="packageID" class="form-select form-select-sm">
              <% ResultSet pRs = conn.createStatement().executeQuery("SELECT packageID, packageName FROM PACKAGES");
                 while (pRs.next()) { %><option value="<%= pRs.getInt(1) %>"><%= pRs.getString(2) %></option><% } %>
            </select>
          </div>
          <div class="col">
            <select name="featureID" class="form-select form-select-sm">
              <% ResultSet fRs = conn.createStatement().executeQuery("SELECT featureID, featureName FROM FEATURES");
                 while (fRs.next()) { %><option value="<%= fRs.getInt(1) %>"><%= fRs.getString(2) %></option><% } %>
            </select>
          </div>
          <div class="col-auto"><button class="btn btn-primary btn-sm">Assign</button></div>
        </form>
        <table class="table table-sm">
          <tr><th>Package</th><th>Feature</th><th>Action</th></tr>
          <% ResultSet bRs = conn.createStatement().executeQuery(
               "SELECT pf.packageID, p.packageName, pf.featureID, f.featureName FROM PACKAGE_FEATURES pf " +
               "JOIN PACKAGES p ON pf.packageID = p.packageID JOIN FEATURES f ON pf.featureID = f.featureID ORDER BY pf.packageID");
             while (bRs.next()) { %>
          <tr>
            <td><%= bRs.getString(2) %></td><td><%= bRs.getString(4) %></td>
            <td>
              <form action="admin" method="POST">
                <input type="hidden" name="action" value="remove_bridge">
                <input type="hidden" name="packageID" value="<%= bRs.getInt(1) %>">
                <input type="hidden" name="featureID" value="<%= bRs.getInt(3) %>">
                <button class="btn btn-danger btn-sm py-0">Remove</button>
              </form>
            </td>
          </tr>
          <% } %>
        </table>
      </div>
    </div>
  </div>

  <h5>Manage Rooms</h5>
  <table class="table table-bordered bg-white mb-4">
    <tr><th>ID</th><th>Room</th><th>Package</th><th>Capacity</th><th>Status</th><th>Update</th></tr>
    <% ResultSet rRs = conn.createStatement().executeQuery(
         "SELECT r.roomID, r.roomName, p.packageName, r.capacity, r.status FROM ROOMS r JOIN PACKAGES p ON r.packageID = p.packageID ORDER BY r.roomID");
       while (rRs.next()) { %>
    <tr>
      <td><%= rRs.getInt(1) %></td><td><%= rRs.getString(2) %></td><td><%= rRs.getString(3) %></td>
      <td><%= rRs.getInt(4) %></td><td><%= rRs.getString(5) %></td>
      <td>
        <form action="admin" method="POST" class="d-flex gap-1">
          <input type="hidden" name="action" value="update_room">
          <input type="hidden" name="roomID" value="<%= rRs.getInt(1) %>">
          <select name="status" class="form-select form-select-sm w-auto">
            <option>Available</option><option>Occupied</option><option>Maintenance</option>
          </select>
          <button class="btn btn-dark btn-sm">Save</button>
        </form>
      </td>
    </tr>
    <% } %>
  </table>

  <h5>All Reservations</h5>
  <table class="table table-bordered bg-white">
    <tr><th>ID</th><th>Customer</th><th>Room</th><th>Date</th><th>Total</th><th>Status</th><th>Orig ID</th><th>Action</th></tr>
    <% ResultSet resRs = conn.createStatement().executeQuery(
         "SELECT res.reservationID, c.fullName, r.roomName, TO_CHAR(res.reservationDate, 'YYYY-MM-DD'), res.totalPrice, res.status, res.originalReservationID " +
         "FROM RESERVATIONS res JOIN CUSTOMERS c ON res.customerID = c.customerID JOIN ROOMS r ON res.roomID = r.roomID ORDER BY res.reservationID DESC");
       while (resRs.next()) { %>
    <tr>
      <td>#<%= resRs.getInt(1) %></td><td><%= resRs.getString(2) %></td><td><%= resRs.getString(3) %></td>
      <td><%= resRs.getString(4) %></td><td>RM <%= String.format("%.2f", resRs.getDouble(5)) %></td>
      <td><%= resRs.getString(6) %></td><td><%= resRs.getInt(7) > 0 ? "#" + resRs.getInt(7) : "-" %></td>
      <td>
        <form action="admin" method="POST" class="d-flex gap-1">
          <input type="hidden" name="action" value="approve_res">
          <input type="hidden" name="reservationID" value="<%= resRs.getInt(1) %>">
          <select name="status" class="form-select form-select-sm w-auto">
            <option>Confirmed</option><option>Completed</option><option>Cancelled</option>
          </select>
          <button class="btn btn-primary btn-sm">Update</button>
        </form>
      </td>
    </tr>
    <% } } %>
  </table>
</div>
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
new Chart(document.getElementById('revChart'), {
  type: 'bar',
  data: {
    labels: [<%= String.join(",", pkgLabels) %>],
    datasets: [{ label: 'Total Revenue (RM)', data: <%= pkgRevs.toString() %>, backgroundColor: ['#0d6efd', '#198754', '#ffc107'] }]
  }
});
</script>
</body>
</html>
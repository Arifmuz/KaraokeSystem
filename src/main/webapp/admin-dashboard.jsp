<%@ page import="java.sql.*, java.util.*, com.karaoke.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (!"admin".equals(session.getAttribute("role"))) { response.sendRedirect("index.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Admin Console — P10 Family Karaoke</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body>
<nav class="navbar navbar-expand-lg navbar-dark navbar-lounge mb-4">
  <div class="container">
    <a class="navbar-brand" href="admin-dashboard.jsp"><i class="bi bi-speedometer2 text-info me-2"></i>P10 Admin Console</a>
    <div class="navbar-nav ms-auto align-items-center gap-2">
      <span class="badge bg-light text-dark"><%= session.getAttribute("userName") %></span>
      <a class="btn btn-outline-light btn-sm ms-2" href="auth?action=logout">Logout</a>
    </div>
  </div>
</nav>

<div class="container pb-5">
  <% if (request.getParameter("msg") != null) { %><div class="alert alert-success"><%= request.getParameter("msg") %></div><% } %>
  <% if (request.getParameter("error") != null) { %><div class="alert alert-danger"><%= request.getParameter("error") %></div><% } %>

  <%
    List<String> pkgLabels = new ArrayList<>();
    List<Double> pkgRevs = new ArrayList<>();
    double totalRevenue = 0;
    int totalBookings = 0;
    int availRooms = 0;

    try (Connection conn = DBConnection.getConnection()) {
      ResultSet kpi1 = conn.createStatement().executeQuery("SELECT NVL(SUM(amountPaid),0) FROM PAYMENTS WHERE paymentStatus='Paid'");
      if (kpi1.next()) totalRevenue = kpi1.getDouble(1);

      ResultSet kpi2 = conn.createStatement().executeQuery("SELECT COUNT(*) FROM RESERVATIONS");
      if (kpi2.next()) totalBookings = kpi2.getInt(1);

      ResultSet kpi3 = conn.createStatement().executeQuery("SELECT COUNT(*) FROM ROOMS WHERE status='Available'");
      if (kpi3.next()) availRooms = kpi3.getInt(1);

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

  <!-- KPI Summary Row -->
  <div class="row g-3 mb-4">
    <div class="col-md-4">
      <div class="card card-modern p-3">
        <div class="text-muted small fw-semibold">Total Confirmed Revenue</div>
        <div class="h3 fw-bold text-success mb-0 mt-1">RM <%= String.format("%.2f", totalRevenue) %></div>
      </div>
    </div>
    <div class="col-md-4">
      <div class="card card-modern p-3">
        <div class="text-muted small fw-semibold">Total Reservations</div>
        <div class="h3 fw-bold text-primary mb-0 mt-1"><%= totalBookings %> Bookings</div>
      </div>
    </div>
    <div class="col-md-4">
      <div class="card card-modern p-3">
        <div class="text-muted small fw-semibold">Suites Available Now</div>
        <div class="h3 fw-bold text-dark mb-0 mt-1"><%= availRooms %> Rooms</div>
      </div>
    </div>
  </div>

  <!-- Analytics + Bridge Table -->
  <div class="row g-4 mb-4">
    <div class="col-lg-6">
      <div class="card card-modern p-4 h-100">
        <h5 class="fw-bold mb-3">Revenue by Package (RM)</h5>
        <canvas id="revChart"
        data-labels='[<%= String.join(",", pkgLabels) %>]'
        data-values='<%= pkgRevs.toString() %>'></canvas>
      </div>
    </div>
    <div class="col-lg-6">
      <div class="card card-modern p-4 h-100">
        <h5 class="fw-bold mb-1">Package Amenities (M:N Bridge)</h5>
        <p class="text-muted small mb-3">Assign or remove features included in each package</p>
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
          <div class="col-auto"><button class="btn btn-brand btn-sm">Assign</button></div>
        </form>
        <div class="table-responsive" style="max-height: 220px;">
          <table class="table table-sm table-hover mb-0">
            <thead><tr><th>Package</th><th>Feature</th><th class="text-end">Action</th></tr></thead>
            <tbody>
            <% ResultSet bRs = conn.createStatement().executeQuery(
                 "SELECT pf.packageID, p.packageName, pf.featureID, f.featureName FROM PACKAGE_FEATURES pf " +
                 "JOIN PACKAGES p ON pf.packageID = p.packageID JOIN FEATURES f ON pf.featureID = f.featureID ORDER BY pf.packageID");
               while (bRs.next()) { %>
            <tr>
              <td class="fw-semibold"><%= bRs.getString(2) %></td>
              <td><%= bRs.getString(4) %></td>
              <td class="text-end">
                <form action="admin" method="POST" class="d-inline">
                  <input type="hidden" name="action" value="remove_bridge">
                  <input type="hidden" name="packageID" value="<%= bRs.getInt(1) %>">
                  <input type="hidden" name="featureID" value="<%= bRs.getInt(3) %>">
                  <button class="btn btn-outline-danger btn-sm py-0">Remove</button>
                </form>
              </td>
            </tr>
            <% } %>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  </div>

  <!-- Room Management -->
  <div class="card card-modern overflow-hidden mb-4">
    <div class="p-3 border-bottom"><h5 class="fw-bold mb-0">Suite Status Management</h5></div>
    <div class="table-responsive">
      <table class="table table-modern mb-0">
        <thead><tr><th>ID</th><th>Suite Name</th><th>Package</th><th>Capacity</th><th>Current Status</th></tr></thead>
        <tbody>
        <% ResultSet rRs = conn.createStatement().executeQuery(
             "SELECT r.roomID, r.roomName, p.packageName, r.capacity, r.status FROM ROOMS r JOIN PACKAGES p ON r.packageID = p.packageID ORDER BY r.roomID");
           while (rRs.next()) { %>
        <tr>
          <td>#<%= rRs.getInt(1) %></td>
          <td class="fw-semibold"><%= rRs.getString(2) %></td>
          <td><%= rRs.getString(3) %></td>
          <td><%= rRs.getInt(4) %> pax</td>
          <td><span class="badge bg-secondary-subtle text-secondary badge-pill"><%= rRs.getString(5) %></span></td>
        </tr>
        <% } %>
        </tbody>
      </table>
    </div>
  </div>

  <!-- VIP Promo Codes Management (Matches full container width) -->
  <div class="card card-modern overflow-hidden mb-4">
    <div class="p-3 border-bottom d-flex flex-wrap justify-content-between align-items-center gap-2">
      <div>
        <h5 class="fw-bold mb-0">VIP Membership Codes</h5>
        <p class="text-muted small mb-0">Generate promo codes for customers and track redemption status</p>
      </div>
      <form action="admin" method="POST" class="d-flex gap-2">
        <input type="hidden" name="action" value="create_vip_code">
        <input type="text" name="codeString" class="form-control form-control-sm text-uppercase" placeholder="New Code (e.g. VIP888)" required>
        <button class="btn btn-brand btn-sm text-nowrap"><i class="bi bi-plus-lg me-1"></i> Add Code</button>
      </form>
    </div>
    <div class="table-responsive">
      <table class="table table-modern table-hover mb-0">
        <thead>
          <tr>
            <th>Code</th>
            <th>Created By</th>
            <th>Status</th>
            <th>Assigned Customer</th>
            <th>Claimed Date</th>
          </tr>
        </thead>
        <tbody>
        <%
          try (Connection vcConn = DBConnection.getConnection();
               ResultSet vcRs = vcConn.createStatement().executeQuery(
                 "SELECT v.codeString, a.fullname AS adminName, c.fullName AS custName, c.email, TO_CHAR(v.claimedDate, 'YYYY-MM-DD') cdate " +
                 "FROM VIP_CODES v " +
                 "JOIN ADMIN a ON v.createdByAdminID = a.adminID " +
                 "LEFT JOIN CUSTOMERS c ON v.customerID = c.customerID " +
                 "ORDER BY v.codeID DESC")) {
            while (vcRs.next()) {
              String assignedName = vcRs.getString("custName");
        %>
          <tr>
            <td class="fw-bold font-monospace"><%= vcRs.getString("codeString") %></td>
            <td class="small text-muted"><%= vcRs.getString("adminName") %></td>
            <td>
              <% if (assignedName == null) { %>
                <span class="badge bg-warning-subtle text-warning-emphasis badge-pill">Not Occupied</span>
              <% } else { %>
                <span class="badge bg-success-subtle text-success badge-pill">Claimed</span>
              <% } %>
            </td>
            <td><%= assignedName != null ? assignedName + " (" + vcRs.getString("email") + ")" : "—" %></td>
            <td class="small text-muted"><%= vcRs.getString("cdate") != null ? vcRs.getString("cdate") : "—" %></td>
          </tr>
        <% } } %>
        </tbody>
      </table>
    </div>
  </div>

  <!-- All Reservations -->
  <div class="card card-modern overflow-hidden">
    <div class="p-3 border-bottom"><h5 class="fw-bold mb-0">All Customer Reservations</h5></div>
    <div class="table-responsive">
      <table class="table table-modern mb-0">
        <thead><tr><th>ID</th><th>Customer</th><th>Suite</th><th>Date</th><th>Total</th><th>Status</th></tr></thead>
        <tbody>
        <% ResultSet resRs = conn.createStatement().executeQuery(
             "SELECT res.reservationID, c.fullName, r.roomName, TO_CHAR(res.reservationDate, 'YYYY-MM-DD'), res.totalPrice, res.status, res.originalReservationID " +
             "FROM RESERVATIONS res JOIN CUSTOMERS c ON res.customerID = c.customerID JOIN ROOMS r ON res.roomID = r.roomID ORDER BY res.reservationID DESC");
           while (resRs.next()) { %>
        <tr>
          <td class="fw-bold">#<%= resRs.getInt(1) %></td>
          <td><%= resRs.getString(2) %></td>
          <td><%= resRs.getString(3) %></td>
          <td><%= resRs.getString(4) %></td>
          <td class="fw-semibold">RM <%= String.format("%.2f", resRs.getDouble(5)) %></td>
          <td><span class="badge bg-primary-subtle text-primary badge-pill"><%= resRs.getString(6) %></span></td>
          </td>
        </tr>
        <% } } %>
        </tbody>
      </table>
    </div>
  </div>
  
</div>


<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
const revCanvas = document.getElementById('revChart');
new Chart(revCanvas, {
  type: 'bar',
  data: {
    labels: JSON.parse(revCanvas.dataset.labels || '[]'),
    datasets: [{
      label: 'Total Revenue (RM)',
      data: JSON.parse(revCanvas.dataset.values || '[]'),
      backgroundColor: ['#6366f1', '#10b981', '#f59e0b'],
      borderRadius: 8
    }]
  },
  options: { plugins: { legend: { display: false } } }
});
</script>
</body>
</html>
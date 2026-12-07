<%@ page import="java.sql.*, com.karaoke.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (!"customer".equals(session.getAttribute("role"))) { response.sendRedirect("index.jsp"); return; }
    int userId = (int) session.getAttribute("userId");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>My Reservations — P10 Family Karaoke</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body>
<nav class="navbar navbar-expand-lg navbar-dark navbar-lounge mb-4">
  <div class="container">
    <a class="navbar-brand" href="rooms.jsp"><i class="bi bi-mic-fill text-info me-2"></i>P10 Family Karaoke</a>
    <div class="navbar-nav ms-auto align-items-center gap-2">
      <a class="nav-link" href="rooms.jsp">Suites</a>
      <a class="nav-link active fw-semibold" href="my-reservations.jsp">My Reservations</a>
      <span class="badge bg-light text-dark ms-2"><%= session.getAttribute("userName") %></span>
      <a class="btn btn-outline-light btn-sm ms-2" href="auth?action=logout">Logout</a>
    </div>
  </div>
</nav>

<div class="container pb-5">
  <div class="d-flex justify-content-between align-items-center mb-4">
    <div>
      <h2 class="fw-bold mb-1">My Reservations</h2>
      <p class="text-muted mb-0">Pay pending bookings, download receipts, or reschedule sessions</p>
    </div>
    <a href="rooms.jsp" class="btn btn-brand"><i class="bi bi-plus-lg me-1"></i> New Booking</a>
  </div>

  <% if (request.getParameter("msg") != null) { %><div class="alert alert-success"><%= request.getParameter("msg") %></div><% } %>
  <% if (request.getParameter("error") != null) { %><div class="alert alert-danger"><%= request.getParameter("error") %></div><% } %>

  <div class="card card-modern overflow-hidden">
    <div class="table-responsive">
      <table class="table table-modern table-hover mb-0">
        <thead>
          <tr>
            <th>Booking ID</th>
            <th>Suite</th>
            <th>Date &amp; Time</th>
            <th>Total</th>
            <th>Status</th>
            <th>Notes</th>
            <th class="text-end">Actions</th>
          </tr>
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
              String badgeClass = "bg-secondary-subtle text-secondary";
              if ("Confirmed".equals(status)) badgeClass = "bg-success-subtle text-success";
              else if ("Pending".equals(status)) badgeClass = "bg-warning-subtle text-warning-emphasis";
              else if ("Rescheduled".equals(status)) badgeClass = "bg-info-subtle text-info-emphasis";
        %>
          <tr>
            <td class="fw-bold">#<%= resId %></td>
            <td><%= rs.getString("roomName") %></td>
            <td>
              <div class="fw-semibold"><%= rs.getString("rdate") %></div>
              <div class="small text-muted"><%= rs.getString("stime") %> – <%= rs.getString("etime") %></div>
            </td>
            <td class="fw-bold">RM <%= String.format("%.2f", rs.getDouble("totalPrice")) %></td>
            <td><span class="badge <%= badgeClass %> badge-pill"><%= status %></span></td>
            <td class="small text-muted"><%= origId > 0 ? "Rescheduled from #" + origId : "—" %></td>
            <td class="text-end">
              <% if ("Pending".equals(status)) { %>
                <a href="payment.jsp?resId=<%= resId %>" class="btn btn-success btn-sm">Pay Now</a>
                <form action="booking" method="POST" class="d-inline">
                  <input type="hidden" name="action" value="delete">
                  <input type="hidden" name="reservationID" value="<%= resId %>">
                  <button class="btn btn-outline-danger btn-sm">Cancel</button>
                </form>
              <% } else if ("Confirmed".equals(status)) { %>
                <a href="payment.jsp?resId=<%= resId %>" class="btn btn-outline-primary btn-sm">Receipt</a>
                <button class="btn btn-outline-dark btn-sm"
                        data-id="<%= resId %>"
                        data-room="<%= rs.getString("roomName") %>"
                        onclick="openRescheduleModal(this)">
                  Reschedule
                </button>
              <% } %>
            </td>
          </tr>
        <% } } %>
        </tbody>
      </table>
    </div>
  </div>
</div>

<!-- Reschedule Modal -->
<div class="modal fade" id="rescheduleModal" tabindex="-1">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content border-0 rounded-4 shadow">
      <div class="modal-header border-0 pb-0">
        <h5 class="modal-title fw-bold" id="reschedTitle">Reschedule Session</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
      </div>
      <form action="booking" method="POST">
        <div class="modal-body">
          <input type="hidden" name="action" value="reschedule">
          <input type="hidden" name="reservationID" id="reschedId">
          <div class="mb-3">
            <label class="form-label fw-semibold small">New Date</label>
            <input type="date" name="newDate" class="form-control" required>
          </div>
          <div class="row g-2">
            <div class="col-6">
              <label class="form-label fw-semibold small">New Start Time</label>
              <input type="time" name="newStart" class="form-control" required>
            </div>
            <div class="col-6">
              <label class="form-label fw-semibold small">New End Time</label>
              <input type="time" name="newEnd" class="form-control" required>
            </div>
          </div>
        </div>
        <div class="modal-footer border-0 pt-0">
          <button type="button" class="btn btn-light" data-bs-dismiss="modal">Close</button>
          <button type="submit" class="btn btn-brand">Confirm New Time</button>
        </div>
      </form>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
function openRescheduleModal(btn) {
  document.getElementById('reschedId').value = btn.dataset.id;
  document.getElementById('reschedTitle').innerText = 'Reschedule #' + btn.dataset.id + ' (' + btn.dataset.room + ')';
  new bootstrap.Modal(document.getElementById('rescheduleModal')).show();
}
</script>
</body>
</html>
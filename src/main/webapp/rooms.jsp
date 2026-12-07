<%@ page import="java.sql.*, com.karaoke.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (!"customer".equals(session.getAttribute("role"))) { response.sendRedirect("index.jsp"); return; }
    boolean isMember = Boolean.TRUE.equals(session.getAttribute("isMember"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Suites &amp; Packages — P10 Family Karaoke</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body data-vip="<%= isMember %>">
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

<div class="container pb-5">
  <div class="d-flex flex-wrap justify-content-between align-items-center mb-4">
    <div>
      <h2 class="fw-bold mb-1">Karaoke Suites &amp; Packages</h2>
      <p class="text-muted mb-0">Select a room to view included amenities and reserve your time slot</p>
    </div>
    <% if (isMember) { %>
      <span class="badge bg-success-subtle text-success border border-success-subtle px-3 py-2 rounded-pill">
        <i class="bi bi-stars me-1"></i> VIP Member Active: 10% Discount Applied Automatically
      </span>
    <% } %>
  </div>

  <% if (request.getParameter("error") != null) { %>
    <div class="alert alert-danger"><i class="bi bi-exclamation-triangle me-2"></i><%= request.getParameter("error") %></div>
  <% } %>

  <div class="row g-4">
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
        int rId = rs.getInt("roomID");
        String rName = rs.getString("roomName");
        String pkg = rs.getString("packageName");
        String status = rs.getString("status");
        double price = rs.getDouble("pricePerHour");
        int cap = rs.getInt("capacity");
        String feats = rs.getString("features") != null ? rs.getString("features") : "Standard Audio";
        boolean avail = "Available".equals(status);
  %>
    <div class="col-md-6 col-lg-4">
      <div class="card card-modern h-100 p-4 d-flex flex-column justify-content-between">
        <div>
          <div class="d-flex justify-content-between align-items-center mb-3">
            <span class="badge bg-primary-subtle text-primary badge-pill"><%= pkg %> Package</span>
            <span class="badge <%= avail ? "bg-success-subtle text-success" : "bg-secondary-subtle text-secondary" %> badge-pill">
              <%= status %>
            </span>
          </div>
          <h4 class="fw-bold mb-1"><%= rName %></h4>
          <p class="text-muted small mb-3"><i class="bi bi-people-fill me-1"></i> Up to <%= cap %> guests</p>

          <div class="mb-3">
            <div class="small fw-semibold text-muted mb-1">Included Features:</div>
            <div class="d-flex flex-wrap gap-1">
              <% for (String f : feats.split(", ")) { %>
                <span class="badge bg-light text-dark border fw-normal"><%= f %></span>
              <% } %>
            </div>
          </div>
        </div>

        <div class="pt-3 border-top d-flex justify-content-between align-items-center">
          <div>
            <span class="h4 fw-bold text-dark mb-0">RM <%= String.format("%.2f", price) %></span>
            <span class="text-muted small">/ hr</span>
          </div>
          <% if (avail) { %>
            <button class="btn btn-brand btn-sm"
                    data-id="<%= rId %>"
                    data-name="<%= rName %>"
                    data-pkg="<%= pkg %>"
                    data-rate="<%= price %>"
                    onclick="openBookingModal(this)">
              Book Suite
            </button>
          <% } else { %>
            <button class="btn btn-secondary btn-sm" disabled>Unavailable</button>
          <% } %>
        </div>
      </div>
    </div>
  <% } } %>
  </div>
</div>

<!-- Clean Booking Modal -->
<div class="modal fade" id="bookingModal" tabindex="-1">
  <div class="modal-dialog modal-dialog-centered">
    <div class="modal-content border-0 rounded-4 shadow">
      <div class="modal-header border-0 pb-0">
        <div>
          <h5 class="modal-title fw-bold" id="modalRoomTitle">Reserve Suite</h5>
          <p class="text-muted small mb-0" id="modalRoomSub"></p>
        </div>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
      </div>
      <form action="booking" method="POST">
        <div class="modal-body">
          <input type="hidden" name="action" value="create">
          <input type="hidden" name="roomID" id="modalRoomId">
          <input type="hidden" name="endTime" id="hiddenEndTime">

          <div class="mb-3">
            <label class="form-label fw-semibold small">Session Date</label>
            <input type="date" name="reservationDate" id="sessionDate" class="form-control" required>
          </div>

          <div class="row g-2 mb-3">
            <div class="col-6">
              <label class="form-label fw-semibold small">Start Time</label>
              <select name="startTime" id="startTimeSelect" class="form-select" onchange="updateEndTimeAndTotal()" required>
                <option value="11:00">11:00 AM</option>
                <option value="12:00">12:00 PM</option>
                <option value="13:00">1:00 PM</option>
                <option value="14:00">2:00 PM</option>
                <option value="15:00">3:00 PM</option>
                <option value="16:00">4:00 PM</option>
                <option value="17:00">5:00 PM</option>
                <option value="18:00">6:00 PM</option>
                <option value="19:00">7:00 PM</option>
                <option value="20:00" selected>8:00 PM</option>
                <option value="21:00">9:00 PM</option>
                <option value="22:00">10:00 PM</option>
              </select>
            </div>
            <div class="col-6">
              <label class="form-label fw-semibold small">Duration</label>
              <select id="durationSelect" class="form-select" onchange="updateEndTimeAndTotal()">
                <option value="1">1 Hour</option>
                <option value="2" selected>2 Hours</option>
                <option value="3">3 Hours</option>
                <option value="4">4 Hours</option>
                <option value="5">5 Hours</option>
              </select>
            </div>
          </div>

          <!-- Live Time & Price Summary -->
          <div class="bg-light rounded-3 p-3 mb-3 small">
            <div class="d-flex justify-content-between mb-1">
              <span class="text-muted">Session Slot:</span>
              <span class="fw-semibold" id="summarySlot">8:00 PM – 10:00 PM</span>
            </div>
            <div class="d-flex justify-content-between align-items-center">
              <span class="text-muted">Estimated Total:</span>
              <span class="fw-bold text-success fs-6" id="summaryPrice">RM 0.00</span>
            </div>
          </div>

          <div class="mb-2">
            <label class="form-label fw-semibold small">Special Requests (Optional)</label>
            <input type="text" name="addInfo" class="form-control" placeholder="e.g., Extra wireless mic, Birthday setup">
          </div>
        </div>
        <div class="modal-footer border-0 pt-0">
          <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button>
          <button type="submit" class="btn btn-brand">Confirm Reservation</button>
        </div>
      </form>
    </div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
let currentHourlyRate = 0;
const isVipMember = document.body.dataset.vip === 'true';

function openBookingModal(btn) {
  currentHourlyRate = Number(btn.dataset.rate);
  document.getElementById('modalRoomId').value = btn.dataset.id;
  document.getElementById('modalRoomTitle').innerText = 'Reserve ' + btn.dataset.name;
  document.getElementById('modalRoomSub').innerText = btn.dataset.pkg + ' Package • RM ' + currentHourlyRate.toFixed(2) + '/hour';

  const today = new Date().toISOString().split('T')[0];
  const dateInput = document.getElementById('sessionDate');
  dateInput.min = today;
  if (!dateInput.value) dateInput.value = today;

  updateEndTimeAndTotal();
  new bootstrap.Modal(document.getElementById('bookingModal')).show();
}

function format12Hour(hour24) {
  const h = hour24 % 24;
  const suffix = h >= 12 ? 'PM' : 'AM';
  const displayH = h % 12 === 0 ? 12 : h % 12;
  return displayH + ':00 ' + suffix;
}

function updateEndTimeAndTotal() {
  const startVal = document.getElementById('startTimeSelect').value;
  const startHour = parseInt(startVal.split(':')[0], 10);
  const hours = parseInt(document.getElementById('durationSelect').value, 10);
  const endHour = startHour + hours;

  const endTimeStr = endHour >= 24 ? '23:59' : String(endHour).padStart(2, '0') + ':00';
  document.getElementById('hiddenEndTime').value = endTimeStr;

  document.getElementById('summarySlot').innerText = format12Hour(startHour) + ' – ' + format12Hour(endHour);

  let total = currentHourlyRate * hours;
  if (isVipMember) {
    total = total * 0.90;
    document.getElementById('summaryPrice').innerText = 'RM ' + total.toFixed(2) + ' (10% VIP Off)';
  } else {
    document.getElementById('summaryPrice').innerText = 'RM ' + total.toFixed(2);
  }
}
</script>
</body>
</html>
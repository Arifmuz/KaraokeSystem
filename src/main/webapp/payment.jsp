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
  <div class="card auth-card col-md-7 col-lg-5 mx-auto p-4 p-md-5">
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

    <% if (request.getParameter("error") != null) { %>
      <div class="alert alert-danger py-2 small"><%= request.getParameter("error") %></div>
    <% } %>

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
        <div class="small">Method: <strong><%= payRs.getString("paymentMethod") %></strong></div>
        <div class="small">Paid on: <%= payRs.getString("pdate") %></div>
      </div>
      <div class="d-flex gap-2">
        <button onclick="window.print()" class="btn btn-outline-dark w-50"><i class="bi bi-printer me-1"></i> Print</button>
        <a href="my-reservations.jsp" class="btn btn-brand w-50">Done</a>
      </div>
    <% } else { %>
      <form action="payment" method="POST" id="paymentForm">
        <input type="hidden" name="reservationID" value="<%= resId %>">
        <input type="hidden" name="amountPaid" value="<%= total %>">

        <!-- Payment Method Selector -->
        <div class="mb-3">
          <label class="form-label fw-semibold small">Select Payment Method</label>
          <select name="paymentMethod" id="paymentMethod" class="form-select" onchange="togglePaymentFields()">
            <option value="Online Banking (FPX)">Online Banking (FPX)</option>
            <option value="Credit / Debit Card">Credit / Debit Card</option>
            <option value="Touch 'n Go eWallet">Touch 'n Go eWallet</option>
          </select>
        </div>

        <!-- FPX Bank Selection -->
        <div id="fpxSection" class="bg-light border rounded-3 p-3 mb-4">
          <label class="form-label fw-semibold small"><i class="bi bi-bank me-1"></i> Choose Your Bank</label>
          <select name="fpxBank" id="fpxBank" class="form-select" required>
            <option value="Maybank2u">Maybank2u</option>
            <option value="CIMB Clicks">CIMB Clicks</option>
            <option value="Public Bank (PBe)">Public Bank (PBe)</option>
            <option value="RHB Now">RHB Now</option>
            <option value="Hong Leong Connect">Hong Leong Connect</option>
            <option value="Bank Islam">Bank Islam</option>
            <option value="AmOnline">AmOnline</option>
          </select>
          <div class="form-text small">You will be redirected to your bank's FPX gateway.</div>
        </div>

        <!-- Card Details Section -->
        <div id="cardSection" class="bg-light border rounded-3 p-3 mb-4 d-none">
          <div class="mb-2">
            <label class="form-label fw-semibold small">Cardholder Name</label>
            <input type="text" name="cardName" id="cardName" class="form-control form-control-sm" placeholder="e.g. AHMAD AFIQ">
          </div>
          <div class="mb-2">
            <label class="form-label fw-semibold small">Card Number</label>
            <input type="text" name="cardNumber" id="cardNumber" class="form-control form-control-sm"
                   maxlength="19" placeholder="1234 5678 9012 3456" oninput="formatCardNumber(this)">
          </div>
          <div class="row g-2">
            <div class="col-6">
              <label class="form-label fw-semibold small">Expiry (MM/YY)</label>
              <input type="text" name="cardExpiry" id="cardExpiry" class="form-control form-control-sm"
                     maxlength="5" placeholder="08/28" oninput="formatExpiry(this)">
            </div>
            <div class="col-6">
              <label class="form-label fw-semibold small">CVV</label>
              <input type="password" name="cardCvv" id="cardCvv" class="form-control form-control-sm"
                     maxlength="3" placeholder="•••">
            </div>
          </div>
        </div>

        <!-- Touch 'n Go eWallet Section -->
        <div id="ewalletSection" class="bg-light border rounded-3 p-3 mb-4 d-none">
          <label class="form-label fw-semibold small"><i class="bi bi-phone me-1"></i> Registered Mobile Number</label>
          <input type="tel" name="ewalletPhone" id="ewalletPhone" class="form-control form-control-sm" placeholder="012-3456789">
          <div class="form-text small">An approval prompt will be sent to your TNG eWallet app.</div>
        </div>

        <button type="submit" class="btn btn-success w-100 py-2 fw-semibold">
          <i class="bi bi-lock-fill me-1"></i> Pay RM <%= String.format("%.2f", total) %> Now
        </button>
      </form>
      <a href="my-reservations.jsp" class="btn btn-link text-muted btn-sm w-100 mt-2">Pay Later</a>
    <% } } %>
  </div>
</div>

<script>
function togglePaymentFields() {
  const method = document.getElementById('paymentMethod').value;
  const fpxSec = document.getElementById('fpxSection');
  const cardSec = document.getElementById('cardSection');
  const ewalletSec = document.getElementById('ewalletSection');

  const cardInputs = ['cardName', 'cardNumber', 'cardExpiry', 'cardCvv'].map(id => document.getElementById(id));
  const ewalletInput = document.getElementById('ewalletPhone');

  fpxSec.classList.add('d-none');
  cardSec.classList.add('d-none');
  ewalletSec.classList.add('d-none');
  cardInputs.forEach(el => el.required = false);
  ewalletInput.required = false;

  if (method === 'Online Banking (FPX)') {
    fpxSec.classList.remove('d-none');
  } else if (method === 'Credit / Debit Card') {
    cardSec.classList.remove('d-none');
    cardInputs.forEach(el => el.required = true);
  } else if (method === "Touch 'n Go eWallet") {
    ewalletSec.classList.remove('d-none');
    ewalletInput.required = true;
  }
}

function formatCardNumber(input) {
  let digits = input.value.replace(/\D/g, '').substring(0, 16);
  input.value = digits.replace(/(.{4})/g, '$1 ').trim();
}

function formatExpiry(input) {
  let digits = input.value.replace(/\D/g, '').substring(0, 4);
  if (digits.length >= 3) {
    input.value = digits.substring(0, 2) + '/' + digits.substring(2);
  } else {
    input.value = digits;
  }
}
</script>
</body>
</html>
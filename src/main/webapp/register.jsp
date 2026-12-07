<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Create Account — P10 Family Karaoke</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body class="d-flex align-items-center min-vh-100 py-5">
<div class="container">
  <div class="row justify-content-center">
    <div class="col-md-7 col-lg-5">
      <div class="card auth-card p-4 p-md-5">
        <div class="text-center mb-4">
          <span class="badge bg-primary-subtle text-primary px-3 py-2 rounded-pill fw-semibold mb-2">
            <i class="bi bi-mic-fill me-1"></i> P10 Family Karaoke
          </span>
          <h3 class="fw-bold mb-1">Create your account</h3>
          <p class="text-muted small">Choose your membership tier and start singing</p>
        </div>

        <% if (request.getParameter("error") != null) { %>
          <div class="alert alert-danger py-2 small"><%= request.getParameter("error") %></div>
        <% } %>

        <form action="auth" method="POST">
          <input type="hidden" name="action" value="register">
          <div class="mb-3">
            <label class="form-label fw-semibold small">Full Name</label>
            <input type="text" name="fullName" class="form-control" placeholder="Ahmad Afiq" required>
          </div>
          <div class="row g-2 mb-3">
            <div class="col-sm-6">
              <label class="form-label fw-semibold small">Email</label>
              <input type="email" name="email" class="form-control" placeholder="afiq@gmail.com" required>
            </div>
            <div class="col-sm-6">
              <label class="form-label fw-semibold small">Phone Number</label>
              <input type="text" name="phone" class="form-control" placeholder="012-3456789" required>
            </div>
          </div>
          <div class="mb-3">
            <label class="form-label fw-semibold small">Password</label>
            <input type="password" name="password" class="form-control" placeholder="Create a password" required>
          </div>
          <div class="mb-4">
            <label class="form-label fw-semibold small">Membership Tier</label>
            <select name="custType" class="form-select">
              <option value="member">VIP Member — 10% Off All Bookings (1-Year Validity)</option>
              <option value="non_member">Standard Guest — Pay-Per-Session</option>
            </select>
          </div>
          <button type="submit" class="btn btn-brand w-100 py-2">Create Account</button>
        </form>

        <p class="text-center text-muted small mt-4 mb-0">
          Already registered? <a href="index.jsp" class="fw-semibold text-decoration-none">Sign in here</a>
        </p>
      </div>
    </div>
  </div>
</div>
</body>
</html>
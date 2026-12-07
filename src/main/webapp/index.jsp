<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Sign In — P10 Family Karaoke</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body>
<div class="container-fluid p-0">
  <div class="row g-0 auth-wrapper">
    <!-- Left Branding Panel -->
    <div class="col-lg-6 d-none d-lg-flex auth-banner">
      <div>
        <span class="badge bg-white text-dark px-3 py-2 rounded-pill fw-semibold">
          <i class="bi bi-mic-fill text-primary me-1"></i> P10 Family Karaoke
        </span>
        <h1 class="display-5 fw-bold mt-4">Private Suites, Studio Sound &amp; Instant Booking.</h1>
        <p class="lead text-white-50 mt-3">Reserve VIP rooms, enjoy automatic 10% member discounts, and manage your sessions effortlessly.</p>
      </div>
      <div class="small text-white-50">
        <i class="bi bi-shield-check me-1"></i> ICT502 Database &amp; Web Engineering System
      </div>
    </div>

    <!-- Right Login Form -->
    <div class="col-lg-6 d-flex align-items-center justify-content-center p-4">
      <div class="card auth-card p-4 p-md-5 w-100" style="max-width: 460px;">
        <h3 class="fw-bold mb-1">Welcome back</h3>
        <p class="text-muted mb-4">Sign in to book a room or manage reservations</p>

        <% if (request.getParameter("error") != null) { %>
          <div class="alert alert-danger py-2 small"><i class="bi bi-exclamation-circle me-1"></i><%= request.getParameter("error") %></div>
        <% } %>
        <% if (request.getParameter("msg") != null) { %>
          <div class="alert alert-success py-2 small"><i class="bi bi-check-circle me-1"></i><%= request.getParameter("msg") %></div>
        <% } %>

        <form action="auth" method="POST">
          <input type="hidden" name="action" value="login">
          <div class="mb-3">
            <label class="form-label fw-semibold small">Account Role</label>
            <select name="role" class="form-select">
              <option value="customer">Customer</option>
              <option value="admin">Administrator</option>
            </select>
          </div>
          <div class="mb-3">
            <label class="form-label fw-semibold small">Email Address</label>
            <input type="email" name="email" class="form-control" placeholder="you@example.com" required>
          </div>
          <div class="mb-4">
            <label class="form-label fw-semibold small">Password</label>
            <input type="password" name="password" class="form-control" placeholder="••••••••" required>
          </div>
          <button type="submit" class="btn btn-brand w-100 py-2">Sign In <i class="bi bi-arrow-right ms-1"></i></button>
        </form>

        <p class="text-center text-muted small mt-4 mb-0">
          Don't have an account? <a href="register.jsp" class="fw-semibold text-decoration-none">Create an account</a>
        </p>
      </div>
    </div>
  </div>
</div>
</body>
</html>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Register — P10 Family Karaoke</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/style.css" rel="stylesheet">
</head>
<body class="d-flex align-items-center min-vh-100 py-5">
<div class="container">
  <div class="row justify-content-center">
    <div class="col-md-5 col-lg-4">
      <div class="card card-modern p-4">
        <div class="text-center mb-4">
          <i class="bi bi-mic-fill text-primary fs-1"></i>
          <h4 class="fw-bold mt-2 mb-1">Create Account</h4>
          <p class="text-muted small mb-0">Join P10 Family Karaoke to book suites online</p>
        </div>

        <% if (request.getParameter("error") != null) { %>
          <div class="alert alert-danger small"><%= request.getParameter("error") %></div>
        <% } %>

        <form action="auth" method="POST">
          <input type="hidden" name="action" value="register">

          <div class="mb-3">
            <label class="form-label fw-semibold small">Full Name</label>
            <input type="text" name="fullName" class="form-control" placeholder="e.g. Ahmad Daniel" required>
          </div>

          <div class="mb-3">
            <label class="form-label fw-semibold small">Email Address</label>
            <input type="email" name="email" class="form-control" placeholder="you@example.com" required>
          </div>

          <div class="mb-3">
            <label class="form-label fw-semibold small">Phone Number</label>
            <input type="text" name="phone" class="form-control" placeholder="e.g. 012-3456789" required>
          </div>

          <div class="mb-4">
            <label class="form-label fw-semibold small">Password</label>
            <input type="password" name="password" class="form-control" required>
          </div>

          <button type="submit" class="btn btn-brand w-100 mb-3">Register</button>
        </form>

        <div class="text-center small text-muted">
          Already have an account? <a href="index.jsp" class="text-decoration-none fw-semibold">Sign in</a>
        </div>
      </div>
    </div>
  </div>
</div>
</body>
</html>
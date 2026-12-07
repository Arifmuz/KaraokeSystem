<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Register - P10 Family Karaoke</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<div class="container py-5">
    <div class="row justify-content-center">
        <div class="col-md-6">
            <div class="card shadow-sm p-4">
                <h4 class="mb-3">Customer Registration</h4>
                <% if (request.getParameter("error") != null) { %>
                    <div class="alert alert-danger"><%= request.getParameter("error") %></div>
                <% } %>
                <form action="auth" method="POST">
                    <input type="hidden" name="action" value="register">
                    <div class="mb-2"><label>Full Name</label><input type="text" name="fullName" class="form-control" required></div>
                    <div class="mb-2"><label>Email</label><input type="email" name="email" class="form-control" required></div>
                    <div class="mb-2"><label>Phone</label><input type="text" name="phone" class="form-control" required></div>
                    <div class="mb-2"><label>Password</label><input type="password" name="password" class="form-control" required></div>
                    <div class="mb-3">
                        <label>Membership Type (Inheritance)</label>
                        <select name="custType" class="form-select">
                            <option value="member">Member (10% Discount + 1-Year Membership)</option>
                            <option value="non_member">Non-Member (Guest Account)</option>
                        </select>
                    </div>
                    <button type="submit" class="btn btn-success w-100">Create Account</button>
                </form>
                <p class="mt-3 text-center mb-0"><a href="index.jsp">Back to Login</a></p>
            </div>
        </div>
    </div>
</div>
</body>
</html>
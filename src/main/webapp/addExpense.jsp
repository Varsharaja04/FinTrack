<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if(session.getAttribute("user") == null){
        response.sendRedirect("login.jsp");
        return;
    }
    String preType = request.getParameter("type");
    if(preType == null) preType = "Expense";
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Add Transaction - FinTrack</title>
<link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@600&family=DM+Sans:wght@300;400;500&display=swap" rel="stylesheet">
<style>
  *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
  :root {
    --bg:      #1a1d2e;
    --card:    #252a40;
    --card2:   #2d3352;
    --accent:  #6c63ff;
    --green:   #00c48c;
    --red:     #ff647c;
    --text:    #ffffff;
    --muted:   #8b92b8;
    --border:  #2e3550;
  }
  body {
    font-family: 'DM Sans', sans-serif;
    background: var(--bg); min-height: 100vh;
    display: flex; align-items: center;
    justify-content: center; padding: 32px 16px;
  }
  .card {
    background: var(--card); border-radius: 20px;
    padding: 40px; width: 100%; max-width: 460px;
    box-shadow: 0 20px 60px rgba(0,0,0,0.3);
    border: 1px solid var(--border);
  }
  .card-header { margin-bottom: 28px; }
  .card-header h2 {
    font-family: 'Playfair Display', serif;
    font-size: 1.7rem; color: var(--text);
  }
  .card-header p { color: var(--muted); font-size: 0.9rem; margin-top: 4px; }

  .type-badge {
    display: inline-block; padding: 8px 24px;
    border-radius: 30px; font-size: 0.9rem;
    font-weight: 600; margin-bottom: 28px;
  }
  .type-badge.income  { background: rgba(0,196,140,0.15); color: var(--green); border: 1px solid var(--green); }
  .type-badge.expense { background: rgba(255,100,124,0.15); color: var(--red); border: 1px solid var(--red); }

  .form-group { margin-bottom: 18px; }
  .form-group label {
    display: block; font-size: 0.75rem; font-weight: 500;
    color: var(--muted); text-transform: uppercase;
    letter-spacing: 0.8px; margin-bottom: 8px;
  }
  .form-group input, .form-group select {
    width: 100%; padding: 12px 16px;
    background: var(--card2); border: 1.5px solid var(--border);
    border-radius: 10px; font-size: 0.95rem;
    font-family: 'DM Sans', sans-serif; color: var(--text);
    outline: none; transition: border-color 0.2s;
  }
  .form-group input:focus, .form-group select:focus { border-color: var(--accent); }
  .form-group select option { background: var(--card2); color: var(--text); }
  .other-input { margin-top: 10px; display: none; }

  .btn-save {
    width: 100%; padding: 14px;
    background: linear-gradient(135deg, var(--accent), #8b5cf6);
    color: white; border: none; border-radius: 12px;
    font-size: 1rem; font-family: 'DM Sans', sans-serif;
    font-weight: 600; cursor: pointer;
    transition: transform 0.15s, box-shadow 0.15s;
    margin-top: 8px;
  }
  .btn-save:hover { transform: translateY(-2px); box-shadow: 0 8px 24px rgba(108,99,255,0.4); }
  .back-link {
    display: block; text-align: center; margin-top: 18px;
    font-size: 0.88rem; color: var(--muted); text-decoration: none;
  }
  .back-link:hover { color: var(--accent); }
</style>
</head>
<body>
<div class="card">
  <div class="card-header">
    <h2>Add Transaction</h2>
    <p>Record your income or expense</p>
  </div>

  <div class="type-badge <%= preType.equals("Income") ? "income" : "expense" %>">
    <%= preType %>
  </div>

  <form action="addExpense" method="post">
    <input type="hidden" name="type" value="<%= preType %>">

    <div class="form-group">
      <label>Title</label>
      <input type="text" name="title" placeholder="e.g. Salary, Groceries" required>
    </div>

    <div class="form-group">
      <label>Amount (Rs.)</label>
      <input type="number" name="amount" placeholder="Enter amount" step="0.01" min="0" required>
    </div>

    <% if(preType.equals("Expense")) { %>
    <div class="form-group">
      <label>Category</label>
      <select id="categorySelect" name="category" onchange="handleOther(this)">
        <option>Food</option>
        <option>Transport</option>
        <option>Shopping</option>
        <option>Entertainment</option>
        <option>Health</option>
        <option>Education</option>
        <option>Rent</option>
        <option>Utilities</option>
        <option value="Other">Other</option>
      </select>
      <input type="text" id="otherInput" class="other-input" placeholder="Type your category...">
    </div>
    <% } %>

    <div class="form-group">
      <label>Date</label>
      <input type="date" name="transaction_date" required
        value="<%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()) %>">
    </div>

    <button type="submit" class="btn-save">Save Transaction</button>
  </form>
  <a href="dashboard.jsp" class="back-link">Back to Dashboard</a>
</div>

<script>
  function handleOther(select) {
    var other = document.getElementById('otherInput');
    if (select.value === 'Other') {
      other.style.display = 'block';
      other.name = 'category';
      select.name = '';
    } else {
      other.style.display = 'none';
      other.name = '';
      select.name = 'category';
    }
  }
</script>
</body>
</html>
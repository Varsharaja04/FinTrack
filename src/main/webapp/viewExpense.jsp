<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.expense.util.DBconnection" %>
<%@ page import="java.util.*" %>
<%
    if(session.getAttribute("user") == null){
        response.sendRedirect("login.jsp");
        return;
    }
    String currentUser = (String) session.getAttribute("user");

    List<Map<String,String>> incomeList  = new ArrayList<>();
    List<Map<String,String>> expenseList = new ArrayList<>();
    double totalIncome = 0, totalExpense = 0;

    try {
        Connection con = DBconnection.getConnection();
        PreparedStatement ps = con.prepareStatement(
            "SELECT * FROM finance WHERE user_id=(SELECT id FROM users WHERE email=?) ORDER BY transaction_date DESC");
        ps.setString(1, currentUser);
        ResultSet rs = ps.executeQuery();
        while(rs.next()) {
            Map<String,String> row = new LinkedHashMap<>();
            row.put("id",       String.valueOf(rs.getInt("id")));
            row.put("title",    rs.getString("title"));
            row.put("amount",   String.format("%.2f", rs.getDouble("amount")));
            row.put("category", rs.getString("category"));
            row.put("type",     rs.getString("type"));
            row.put("date",     rs.getDate("transaction_date").toString());

            if("Income".equals(rs.getString("type"))) {
                incomeList.add(row);
                totalIncome += rs.getDouble("amount");
            } else {
                expenseList.add(row);
                totalExpense += rs.getDouble("amount");
            }
        }
        rs.close(); ps.close(); con.close();
    } catch(Exception e) {
        e.printStackTrace();
    }

    double balance = totalIncome - totalExpense;
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Transactions - FinTrack</title>
<link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@600&family=DM+Sans:wght@300;400;500&display=swap" rel="stylesheet">
<style>
  *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
  :root {
    --accent: #5b5ef4;
    --green: #1cc88a;
    --red: #e74c3c;
    --bg: #f0f2f9;
    --card: #ffffff;
    --text: #1a1a2e;
    --muted: #888;
    --border: #e0e3ef;
  }
  body { font-family: 'DM Sans', sans-serif; background: var(--bg); min-height: 100vh; padding: 32px; color: var(--text); }
  .page-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 28px; }
  .page-header h2 { font-family: 'Playfair Display', serif; font-size: 1.8rem; color: var(--text); }
  .btn-back { padding: 10px 20px; background: var(--accent); color: white; border-radius: 10px; text-decoration: none; font-size: 0.88rem; font-weight: 500; transition: background 0.2s; }
  .btn-back:hover { background: #4a4dd8; }
  .summary-row { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; margin-bottom: 28px; }
  .sum-card { background: var(--card); border-radius: 12px; padding: 20px 24px; box-shadow: 0 2px 10px rgba(0,0,0,0.06); border-left: 4px solid transparent; }
  .sum-card.inc { border-left-color: var(--green); }
  .sum-card.exp { border-left-color: var(--red); }
  .sum-card.bal { border-left-color: var(--accent); }
  .sum-label { font-size: 0.75rem; text-transform: uppercase; letter-spacing: 0.8px; color: var(--muted); margin-bottom: 8px; }
  .sum-value { font-size: 1.6rem; font-weight: 600; }
  .sum-value.green { color: var(--green); }
  .sum-value.red   { color: var(--red); }
  .sum-value.blue  { color: var(--accent); }

  .filter-bar {
    display: flex; gap: 12px; padding: 16px 18px;
    background: #f7f8fc; border-bottom: 1px solid var(--border);
    flex-wrap: wrap;
  }
  .filter-bar input, .filter-bar select {
    padding: 8px 14px; border: 1px solid var(--border);
    border-radius: 8px; font-family: 'DM Sans', sans-serif;
    font-size: 0.88rem; color: var(--text);
    background: white; outline: none;
  }
  .filter-bar input:focus, .filter-bar select:focus { border-color: var(--accent); }
  .btn-clear {
    padding: 8px 16px; background: var(--muted);
    color: white; border: none; border-radius: 8px;
    font-size: 0.85rem; cursor: pointer;
  }
  .btn-clear:hover { background: #666; }

  .tab-bar { display: flex; border-bottom: 2px solid var(--border); margin-bottom: 0; }
  .tab-btn { padding: 13px 32px; border: none; background: transparent; font-family: 'DM Sans', sans-serif; font-size: 0.92rem; font-weight: 500; cursor: pointer; color: var(--muted); border-bottom: 2px solid transparent; margin-bottom: -2px; transition: all 0.2s; display: flex; align-items: center; gap: 8px; }
  .tab-btn.active-income  { color: var(--green);  border-bottom-color: var(--green); }
  .tab-btn.active-expense { color: var(--red);    border-bottom-color: var(--red); }
  .count { display: inline-flex; align-items: center; justify-content: center; width: 22px; height: 22px; border-radius: 50%; font-size: 0.72rem; font-weight: 600; }
  .tab-btn.active-income  .count { background: #eafaf5; color: var(--green); }
  .tab-btn.active-expense .count { background: #fdf0ee; color: var(--red); }
  .tab-btn:not(.active-income):not(.active-expense) .count { background: #f0f2f9; color: var(--muted); }
  .table-card { background: var(--card); border-radius: 0 0 14px 14px; box-shadow: 0 2px 12px rgba(0,0,0,0.07); overflow: hidden; }
  .tab-panel { display: none; }
  .tab-panel.active { display: block; }
  table { width: 100%; border-collapse: collapse; }
  thead.income-head  tr { background: linear-gradient(135deg, #1cc88a, #17a672); }
  thead.expense-head tr { background: linear-gradient(135deg, #e74c3c, #c0392b); }
  thead th { color: white; padding: 14px 18px; font-size: 0.8rem; text-transform: uppercase; letter-spacing: 0.8px; font-weight: 500; text-align: left; }
  tbody tr { border-bottom: 1px solid var(--border); transition: background 0.15s; }
  tbody tr:last-child { border-bottom: none; }
  tbody tr:hover { background: #f7f8fc; }
  tbody td { padding: 14px 18px; font-size: 0.92rem; }
  .amount-income  { color: var(--green); font-weight: 600; }
  .amount-expense { color: var(--red);   font-weight: 600; }
  .badge { display: inline-block; padding: 3px 12px; border-radius: 20px; font-size: 0.76rem; font-weight: 600; }
  .badge.income  { background: #eafaf5; color: var(--green); }
  .badge.expense { background: #fdf0ee; color: var(--red); }

  .btn-edit {
    display: inline-flex; align-items: center; gap: 5px;
    padding: 5px 12px; background: #f0f2ff;
    color: var(--accent); border: 1px solid var(--accent);
    border-radius: 6px; font-size: 0.78rem;
    cursor: pointer; font-weight: 500; margin-right: 4px;
    text-decoration: none; font-family: 'DM Sans', sans-serif;
  }
  .btn-edit:hover { background: var(--accent); color: white; }
  .btn-edit:hover svg { stroke: white; }
  .btn-delete {
    display: inline-flex; align-items: center; gap: 5px;
    padding: 5px 12px; background: #fff0f0;
    color: var(--red); border: 1px solid var(--red);
    border-radius: 6px; font-size: 0.78rem;
    cursor: pointer; font-weight: 500;
    font-family: 'DM Sans', sans-serif;
  }
  .btn-delete:hover { background: var(--red); color: white; }
  .btn-delete:hover svg { stroke: white; }

  .pagination {
    display: flex; justify-content: center;
    align-items: center; gap: 6px;
    padding: 16px;
  }
  .page-btn {
    padding: 6px 12px; border: 1px solid var(--border);
    background: white; border-radius: 6px;
    font-size: 0.82rem; cursor: pointer; color: var(--text);
  }
  .page-btn:hover { background: var(--accent); color: white; border-color: var(--accent); }
  .page-btn.active { background: var(--accent); color: white; border-color: var(--accent); }

  .modal-overlay {
    display: none; position: fixed; inset: 0;
    background: rgba(0,0,0,0.4); z-index: 999;
    align-items: center; justify-content: center;
  }
  .modal-overlay.open { display: flex; }
  .modal {
    background: white; border-radius: 14px;
    padding: 28px; width: 420px; max-width: 95%;
    box-shadow: 0 10px 40px rgba(0,0,0,0.15);
  }
  .modal h3 { font-family: 'Playfair Display', serif; font-size: 1.3rem; margin-bottom: 20px; color: var(--text); }
  .modal label { font-size: 0.82rem; color: var(--muted); display: block; margin-bottom: 4px; margin-top: 12px; }
  .modal input, .modal select {
    width: 100%; padding: 10px 14px;
    border: 1px solid var(--border); border-radius: 8px;
    font-family: 'DM Sans', sans-serif; font-size: 0.9rem;
    color: var(--text); outline: none;
  }
  .modal input:focus, .modal select:focus { border-color: var(--accent); }
  .modal-btns { display: flex; gap: 10px; margin-top: 20px; justify-content: flex-end; }
  .btn-save { padding: 10px 22px; background: var(--accent); color: white; border: none; border-radius: 8px; font-size: 0.88rem; cursor: pointer; font-weight: 500; }
  .btn-save:hover { background: #4a4dd8; }
  .btn-cancel { padding: 10px 22px; background: #f0f2f9; color: var(--text); border: none; border-radius: 8px; font-size: 0.88rem; cursor: pointer; }

  .empty-state { text-align: center; padding: 56px 24px; color: var(--muted); }
  .empty-state p { font-size: 0.95rem; margin-bottom: 16px; }
  .empty-state a { padding: 10px 22px; background: var(--accent); color: white; border-radius: 8px; text-decoration: none; font-size: 0.88rem; font-weight: 500; }
  @media (max-width: 600px) {
    body { padding: 16px; }
    .summary-row { grid-template-columns: 1fr; }
    .tab-btn { padding: 10px 16px; font-size: 0.82rem; }
  }
</style>
</head>
<body>

<div class="page-header">
  <h2>All Transactions</h2>
  <a href="dashboard.jsp" class="btn-back">Back to Dashboard</a>
</div>

<div class="summary-row">
  <div class="sum-card inc">
    <div class="sum-label">Total Income</div>
    <div class="sum-value green">Rs. <%= String.format("%,.2f", totalIncome) %></div>
  </div>
  <div class="sum-card exp">
    <div class="sum-label">Total Expenses</div>
    <div class="sum-value red">Rs. <%= String.format("%,.2f", totalExpense) %></div>
  </div>
  <div class="sum-card bal">
    <div class="sum-label">Net Balance</div>
    <div class="sum-value <%= balance >= 0 ? "green" : "red" %>">
      Rs. <%= String.format("%,.2f", balance) %>
    </div>
  </div>
</div>

<div class="tab-bar">
  <button class="tab-btn active-income" id="tabIncome" onclick="switchTab('income')">
    Income <span class="count"><%= incomeList.size() %></span>
  </button>
  <button class="tab-btn" id="tabExpense" onclick="switchTab('expense')">
    Expense <span class="count"><%= expenseList.size() %></span>
  </button>
</div>

<div class="table-card">

  <!-- ===== INCOME TAB ===== -->
  <div class="tab-panel active" id="panelIncome">
    <% if(incomeList.isEmpty()) { %>
    <div class="empty-state">
      <p>No income recorded yet.</p>
      <a href="addExpense.jsp?type=Income">Add Income</a>
    </div>
    <% } else { %>

    <div class="filter-bar">
      <input type="text" id="incSearchTitle" placeholder="&#128269; Search title..." oninput="filterTable('income')" />
      <input type="date" id="incSearchDate" onchange="filterTable('income')" />
      <select id="incSearchCat" onchange="filterTable('income')">
        <option value="">All Categories</option>
        <option value="Income">Income</option>
        <option value="Business">Business</option>
        <option value="Freelance">Freelance</option>
        <option value="Investment">Investment</option>
        <option value="Other">Other</option>
      </select>
      <button class="btn-clear" onclick="clearFilter('income')">Clear</button>
    </div>

    <table id="incomeTable">
      <thead class="income-head">
        <tr><th>#</th><th>Title</th><th>Amount</th><th>Category</th><th>Date</th><th>Actions</th></tr>
      </thead>
      <tbody id="incomeTbody">
        <% int incomeCount = 1; for(Map<String,String> row : incomeList) { %>
        <tr data-title="<%= row.get("title").toLowerCase() %>"
            data-category="<%= row.get("category") %>"
            data-date="<%= row.get("date") %>">
          <td><%= incomeCount++ %></td>
          <td><%= row.get("title") %></td>
          <td class="amount-income">+ Rs. <%= row.get("amount") %></td>
          <td><span class="badge income"><%= row.get("category") %></span></td>
          <td><%= row.get("date") %></td>
          <td>
            <button class="btn-edit" onclick="openEdit(
              '<%= row.get("id") %>',
              '<%= row.get("title") %>',
              '<%= row.get("amount") %>',
              '<%= row.get("category") %>',
              '<%= row.get("type") %>',
              '<%= row.get("date") %>'
            )">
              <svg width="12" height="12" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M11 2l3 3-9 9H2v-3L11 2z"/></svg>
              Edit
            </button>
            <button class="btn-delete" onclick="confirmDelete('<%= row.get("id") %>')">
              <svg width="12" height="12" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="3,5 13,5"/><path d="M5 5V3h6v2"/><path d="M6 8v4m4-4v4"/><rect x="4" y="5" width="8" height="8" rx="1"/></svg>
              Delete
            </button>
          </td>
        </tr>
        <% } %>
      </tbody>
    </table>
    <div class="pagination" id="incPagination"></div>
    <% } %>
  </div>

  <!-- ===== EXPENSE TAB ===== -->
  <div class="tab-panel" id="panelExpense">
    <% if(expenseList.isEmpty()) { %>
    <div class="empty-state">
      <p>No expenses recorded yet.</p>
      <a href="addExpense.jsp?type=Expense">Add Expense</a>
    </div>
    <% } else { %>

    <div class="filter-bar">
      <input type="text" id="expSearchTitle" placeholder="&#128269; Search title..." oninput="filterTable('expense')" />
      <input type="date" id="expSearchDate" onchange="filterTable('expense')" />
      <select id="expSearchCat" onchange="filterTable('expense')">
        <option value="">All Categories</option>
        <option value="Food">Food</option>
        <option value="Rent">Rent</option>
        <option value="Transport">Transport</option>
        <option value="Shopping">Shopping</option>
        <option value="Health">Health</option>
        <option value="Other">Other</option>
      </select>
      <button class="btn-clear" onclick="clearFilter('expense')">Clear</button>
    </div>

    <table id="expenseTable">
      <thead class="expense-head">
        <tr><th>#</th><th>Title</th><th>Amount</th><th>Category</th><th>Date</th><th>Actions</th></tr>
      </thead>
      <tbody id="expenseTbody">
        <% int expenseCount = 1; for(Map<String,String> row : expenseList) { %>
        <tr data-title="<%= row.get("title").toLowerCase() %>"
            data-category="<%= row.get("category") %>"
            data-date="<%= row.get("date") %>">
          <td><%= expenseCount++ %></td>
          <td><%= row.get("title") %></td>
          <td class="amount-expense">- Rs. <%= row.get("amount") %></td>
          <td><span class="badge expense"><%= row.get("category") %></span></td>
          <td><%= row.get("date") %></td>
          <td>
            <button class="btn-edit" onclick="openEdit(
              '<%= row.get("id") %>',
              '<%= row.get("title") %>',
              '<%= row.get("amount") %>',
              '<%= row.get("category") %>',
              '<%= row.get("type") %>',
              '<%= row.get("date") %>'
            )">
              <svg width="12" height="12" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M11 2l3 3-9 9H2v-3L11 2z"/></svg>
              Edit
            </button>
            <button class="btn-delete" onclick="confirmDelete('<%= row.get("id") %>')">
              <svg width="12" height="12" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="3,5 13,5"/><path d="M5 5V3h6v2"/><path d="M6 8v4m4-4v4"/><rect x="4" y="5" width="8" height="8" rx="1"/></svg>
              Delete
            </button>
          </td>
        </tr>
        <% } %>
      </tbody>
    </table>
    <div class="pagination" id="expPagination"></div>
    <% } %>
  </div>

</div>

<!-- ===== EDIT MODAL ===== -->
<div class="modal-overlay" id="editModal">
  <div class="modal">
    <h3>Edit Transaction</h3>
    <form action="editExpense" method="post">
      <input type="hidden" id="editId" name="id" />
      <label>Title</label>
      <input type="text" id="editTitle" name="title" required />
      <label>Amount</label>
      <input type="number" id="editAmount" name="amount" step="0.01" required />
      <label>Category</label>
      <select id="editCategory" name="category">
        <option value="Income">Income</option>
        <option value="Business">Business</option>
        <option value="Freelance">Freelance</option>
        <option value="Food">Food</option>
        <option value="Rent">Rent</option>
        <option value="Transport">Transport</option>
        <option value="Shopping">Shopping</option>
        <option value="Health">Health</option>
        <option value="Other">Other</option>
      </select>
      <label>Type</label>
      <select id="editType" name="type">
        <option value="Income">Income</option>
        <option value="Expense">Expense</option>
      </select>
      <label>Date</label>
      <input type="date" id="editDate" name="transaction_date" required />
      <div class="modal-btns">
        <button type="button" class="btn-cancel" onclick="closeEdit()">Cancel</button>
        <button type="submit" class="btn-save">Save Changes</button>
      </div>
    </form>
  </div>
</div>

<script>
const ROWS_PER_PAGE = 5;

function setupPagination(tbodyId, paginationId) {
  const tbody = document.getElementById(tbodyId);
  const pagination = document.getElementById(paginationId);
  if (!tbody || !pagination) return;

  const rows = Array.from(tbody.querySelectorAll('tr:not([style*="display: none"])'));
  const totalPages = Math.ceil(rows.length / ROWS_PER_PAGE);

  rows.forEach((r, i) => r.style.display = i < ROWS_PER_PAGE ? '' : 'none');

  pagination.innerHTML = '';
  if (totalPages <= 1) return;

  for (let p = 1; p <= totalPages; p++) {
    const btn = document.createElement('button');
    btn.className = 'page-btn' + (p === 1 ? ' active' : '');
    btn.textContent = p;
    btn.onclick = () => {
      rows.forEach((r, i) => {
        r.style.display = (i >= (p-1)*ROWS_PER_PAGE && i < p*ROWS_PER_PAGE) ? '' : 'none';
      });
      pagination.querySelectorAll('.page-btn').forEach(b => b.classList.remove('active'));
      btn.classList.add('active');
    };
    pagination.appendChild(btn);
  }
}

function filterTable(type) {
  const titleVal = document.getElementById(type === 'income' ? 'incSearchTitle' : 'expSearchTitle').value.toLowerCase();
  const dateVal  = document.getElementById(type === 'income' ? 'incSearchDate'  : 'expSearchDate').value;
  const catVal   = document.getElementById(type === 'income' ? 'incSearchCat'   : 'expSearchCat').value;
  const tbody    = document.getElementById(type === 'income' ? 'incomeTbody'    : 'expenseTbody');
  const paginId  = type === 'income' ? 'incPagination' : 'expPagination';

  Array.from(tbody.querySelectorAll('tr')).forEach(row => {
    const title = row.dataset.title    || '';
    const cat   = row.dataset.category || '';
    const date  = row.dataset.date     || '';
    const show  = (!titleVal || title.includes(titleVal))
               && (!dateVal  || date === dateVal)
               && (!catVal   || cat  === catVal);
    row.style.display = show ? '' : 'none';
  });

  setupPagination(type === 'income' ? 'incomeTbody' : 'expenseTbody', paginId);
}

function clearFilter(type) {
  if (type === 'income') {
    document.getElementById('incSearchTitle').value = '';
    document.getElementById('incSearchDate').value  = '';
    document.getElementById('incSearchCat').value   = '';
  } else {
    document.getElementById('expSearchTitle').value = '';
    document.getElementById('expSearchDate').value  = '';
    document.getElementById('expSearchCat').value   = '';
  }
  filterTable(type);
}

function openEdit(id, title, amount, category, type, date) {
  document.getElementById('editId').value       = id;
  document.getElementById('editTitle').value    = title;
  document.getElementById('editAmount').value   = amount;
  document.getElementById('editCategory').value = category;
  document.getElementById('editType').value     = type;
  document.getElementById('editDate').value     = date;
  document.getElementById('editModal').classList.add('open');
}

function closeEdit() {
  document.getElementById('editModal').classList.remove('open');
}

function confirmDelete(id) {
  if (confirm('Are you sure you want to delete this transaction?')) {
    window.location.href = 'deleteExpense?id=' + id;
  }
}

function switchTab(tab) {
  const incBtn   = document.getElementById('tabIncome');
  const expBtn   = document.getElementById('tabExpense');
  const incPanel = document.getElementById('panelIncome');
  const expPanel = document.getElementById('panelExpense');
  if (tab === 'income') {
    incBtn.className = 'tab-btn active-income';
    expBtn.className = 'tab-btn';
    incPanel.classList.add('active');
    expPanel.classList.remove('active');
  } else {
    expBtn.className = 'tab-btn active-expense';
    incBtn.className = 'tab-btn';
    expPanel.classList.add('active');
    incPanel.classList.remove('active');
  }
}

window.addEventListener('DOMContentLoaded', () => {
  setupPagination('incomeTbody',  'incPagination');
  setupPagination('expenseTbody', 'expPagination');
  const params = new URLSearchParams(window.location.search);
  if (params.get('tab') === 'expense') switchTab('expense');
});
</script>
</body>
</html>
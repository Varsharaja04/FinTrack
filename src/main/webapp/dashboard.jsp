<%@ page contentType="text/html;charset=UTF-8" isELIgnored="true" %>
<%
    // ✅ Prevent browser caching of dashboard
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma",        "no-cache");
    response.setDateHeader("Expires",   0);

    if(session.getAttribute("user") == null){
        response.sendRedirect("login.jsp");
        return;
    }
    String userName = (String) session.getAttribute("userName");
    if(userName == null) userName = (String) session.getAttribute("user");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0">
<title>Dashboard - FinTrack</title>
<link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@600&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet">
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/xlsx/0.18.5/xlsx.full.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf-autotable/3.5.31/jspdf.plugin.autotable.min.js"></script>
<style>
  *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
  :root {
    --bg:      #1a1d2e;
    --sidebar: #1e2235;
    --card:    #252a40;
    --card2:   #2d3352;
    --accent:  #6c63ff;
    --green:   #00c48c;
    --red:     #ff647c;
    --yellow:  #ffb800;
    --pink:    #f472b6;
    --text:    #ffffff;
    --muted:   #8b92b8;
    --border:  #2e3550;
  }

  html, body {
    width: 100%; height: 100%;
    margin: 0; padding: 0;
    font-family: 'DM Sans', sans-serif;
    background: var(--bg);
    color: var(--text);
    overflow-x: hidden;
  }

  .layout { display: flex; width: 100vw; min-height: 100vh; }

  /* SIDEBAR */
  .sidebar {
    width: 220px; min-width: 220px; max-width: 220px;
    background: var(--sidebar);
    display: flex; flex-direction: column;
    padding: 28px 0; position: fixed;
    top: 0; left: 0; height: 100vh;
    border-right: 1px solid var(--border);
    z-index: 100;
  }
  .sidebar-brand {
    font-family: 'Playfair Display', serif;
    font-size: 1.4rem; color: var(--text);
    padding: 0 24px 32px;
  }
  .sidebar-brand span { color: var(--accent); }
  .sidebar-nav { flex: 1; }
  .nav-item {
    display: flex; align-items: center; gap: 12px;
    padding: 13px 24px; font-size: 0.9rem;
    color: var(--muted); text-decoration: none;
    transition: all 0.2s;
    border-left: 3px solid transparent;
  }
  .nav-item:hover, .nav-item.active {
    color: var(--text);
    background: rgba(108,99,255,0.1);
    border-left-color: var(--accent);
  }
  .nav-icon { font-size: 1rem; width: 20px; text-align: center; }
  .sidebar-bottom { padding: 16px 24px; }
  .btn-signout {
    display: block; width: 100%; padding: 10px;
    background: rgba(255,100,124,0.1);
    color: var(--red); border: 1px solid var(--red);
    border-radius: 10px; font-size: 0.85rem;
    cursor: pointer; font-family: 'DM Sans', sans-serif;
    transition: all 0.2s; text-align: center;
    text-decoration: none;
  }
  .btn-signout:hover { background: var(--red); color: white; }

  /* MAIN */
  .main-content {
    margin-left: 220px;
    width: calc(100vw - 220px);
    min-height: 100vh;
    padding: 24px 28px;
    overflow-y: auto;
    overflow-x: hidden;
  }

  /* TOPBAR */
  .topbar {
    display: flex; align-items: center;
    justify-content: space-between;
    margin-bottom: 24px; width: 100%;
  }
  .topbar-left h2 {
    font-family: 'Playfair Display', serif;
    font-size: 1.5rem; color: var(--text);
  }
  .topbar-left p { color: var(--muted); font-size: 0.88rem; margin-top: 2px; }
  .user-chip {
    display: flex; align-items: center; gap: 10px;
    background: var(--card); padding: 8px 16px;
    border-radius: 30px; border: 1px solid var(--border);
  }
  .user-avatar {
    width: 32px; height: 32px; border-radius: 50%;
    background: linear-gradient(135deg, var(--accent), var(--pink));
    display: flex; align-items: center; justify-content: center;
    font-size: 0.8rem; font-weight: 600; color: white;
  }
  .user-name { font-size: 0.88rem; font-weight: 500; color: var(--text); }

  /* ALERT */
  .alert-box {
    display: none; padding: 14px 18px;
    border-radius: 12px; margin-bottom: 20px;
    font-size: 0.88rem; font-weight: 500; width: 100%;
  }
  .alert-box.show { display: flex; align-items: center; gap: 10px; }
  .alert-box.danger  { background: rgba(255,100,124,0.15); border: 1px solid var(--red);    color: var(--red); }
  .alert-box.warning { background: rgba(255,184,0,0.12);   border: 1px solid var(--yellow); color: var(--yellow); }

  /* STAT CARDS */
  .stat-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 16px; margin-bottom: 20px; width: 100%;
  }
  .stat-card {
    border-radius: 20px; padding: 24px;
    position: relative; overflow: hidden; width: 100%;
  }
  .stat-card.income-card  { background: linear-gradient(135deg, #00c48c, #00a67e); }
  .stat-card.expense-card { background: linear-gradient(135deg, #ff647c, #e0405a); }
  .stat-card.balance-card { background: linear-gradient(135deg, #6c63ff, #8b5cf6); }
  .stat-card::after {
    content: ''; position: absolute;
    right: -20px; top: -20px;
    width: 100px; height: 100px;
    border-radius: 50%;
    background: rgba(255,255,255,0.08);
  }
  .stat-label { font-size: 0.75rem; text-transform: uppercase; letter-spacing: 1px; opacity: 0.85; margin-bottom: 10px; }
  .stat-value { font-size: 1.8rem; font-weight: 700; color: white; }
  .stat-sub   { font-size: 0.75rem; opacity: 0.75; margin-top: 6px; }

  /* BUDGET */
  .budget-card {
    background: var(--card); border-radius: 16px;
    padding: 18px 22px; margin-bottom: 20px;
    border: 1px solid var(--border); width: 100%;
  }
  .budget-type-row { display: flex; gap: 8px; margin-bottom: 12px; }
  .budget-type-btn {
    padding: 6px 18px; border-radius: 20px;
    border: 1px solid var(--border); background: transparent;
    color: var(--muted); font-size: 0.82rem;
    cursor: pointer; font-family: 'DM Sans', sans-serif;
    transition: all 0.2s;
  }
  .budget-type-btn.active { background: var(--accent); color: white; border-color: var(--accent); }
  .budget-top {
    display: flex; align-items: center;
    gap: 12px; flex-wrap: wrap; margin-bottom: 12px;
  }
  .budget-label { font-size: 0.85rem; color: var(--muted); white-space: nowrap; }
  .budget-input-row { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
  .budget-input {
    padding: 8px 14px; border: 1.5px solid var(--border);
    border-radius: 8px; font-family: 'DM Sans', sans-serif;
    font-size: 0.9rem; color: var(--text);
    background: var(--card2); outline: none; width: 150px;
  }
  .budget-input:focus { border-color: var(--accent); }
  .btn-set-budget {
    padding: 8px 18px; background: var(--accent);
    color: white; border: none; border-radius: 8px;
    font-size: 0.83rem; cursor: pointer; font-weight: 500;
    font-family: 'DM Sans', sans-serif;
  }
  .btn-set-budget:hover { background: #5a52e0; }
  .btn-edit-budget {
    padding: 8px 18px;
    background: rgba(255,100,124,0.15);
    color: var(--red); border: 1px solid var(--red);
    border-radius: 8px; font-size: 0.83rem;
    cursor: pointer; font-weight: 500;
    font-family: 'DM Sans', sans-serif; transition: all 0.2s;
  }
  .btn-edit-budget:hover { background: var(--red); color: white; }
  .budget-status { font-size: 0.82rem; color: var(--muted); }
  .budget-bar-wrap { background: var(--border); border-radius: 8px; height: 6px; width: 100%; }
  .budget-bar { height: 6px; border-radius: 8px; transition: width 0.5s; width: 0%; background: var(--green); }

  /* ACTION BUTTONS — only 3 now, no recurring */
  .action-row {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 12px; margin-bottom: 20px; width: 100%;
  }
  .btn-action {
    padding: 13px 16px; border: none;
    border-radius: 14px; font-size: 0.88rem;
    font-family: 'DM Sans', sans-serif; font-weight: 600;
    cursor: pointer; text-decoration: none; text-align: center;
    display: flex; align-items: center; justify-content: center;
    transition: transform 0.15s, box-shadow 0.15s; width: 100%;
  }
  .btn-income  { background: linear-gradient(135deg, #00c48c, #00a67e); color: white; }
  .btn-expense { background: linear-gradient(135deg, #ff647c, #e0405a); color: white; }
  .btn-view    { background: linear-gradient(135deg, #6c63ff, #8b5cf6); color: white; }
  .btn-action:hover { transform: translateY(-2px); box-shadow: 0 6px 20px rgba(0,0,0,0.25); }

  /* EXPORT */
  .export-row { display: flex; gap: 10px; margin-bottom: 20px; width: 100%; }
  .btn-export {
    padding: 9px 20px; border-radius: 10px;
    font-size: 0.83rem; font-family: 'DM Sans', sans-serif;
    font-weight: 500; cursor: pointer; transition: transform 0.15s;
    display: flex; align-items: center; gap: 6px;
  }
  .btn-export:hover { transform: translateY(-2px); }
  .btn-pdf   { background: rgba(255,100,124,0.12); color: var(--red);   border: 1px solid var(--red); }
  .btn-excel { background: rgba(0,196,140,0.12);   color: var(--green); border: 1px solid var(--green); }

  /* CHARTS */
  .charts-row {
    display: grid;
    grid-template-columns: 2fr 1fr;
    gap: 16px; margin-bottom: 24px; width: 100%;
  }
  .chart-card {
    background: var(--card); border-radius: 20px;
    padding: 22px; border: 1px solid var(--border); width: 100%;
  }
  .chart-card-header {
    display: flex; align-items: center;
    justify-content: space-between; margin-bottom: 18px;
  }
  .chart-card-title { font-size: 1rem; font-weight: 600; color: var(--text); }
  .tab-group { display: flex; gap: 4px; background: var(--card2); padding: 4px; border-radius: 10px; }
  .tab-btn {
    padding: 5px 14px; border: none; background: transparent;
    border-radius: 8px; font-size: 0.78rem;
    font-family: 'DM Sans', sans-serif; cursor: pointer;
    color: var(--muted); transition: all 0.2s;
  }
  .tab-btn.active { background: var(--accent); color: white; font-weight: 600; }
  .chart-canvas-wrap { position: relative; height: 230px; width: 100%; }

  /* DONUT */
  .donut-wrap {
    position: relative; height: 190px;
    display: flex; align-items: center;
    justify-content: center; width: 100%;
  }
  .donut-center { position: absolute; text-align: center; pointer-events: none; }
  .donut-center .dc-value { font-size: 1.2rem; font-weight: 700; color: var(--text); }
  .donut-center .dc-label { font-size: 0.7rem; color: var(--muted); }
  .donut-legend { margin-top: 14px; }
  .legend-item { display: flex; align-items: center; justify-content: space-between; font-size: 0.78rem; margin-bottom: 7px; }
  .legend-dot { width: 9px; height: 9px; border-radius: 50%; margin-right: 7px; display: inline-block; }
  .legend-left { display: flex; align-items: center; color: var(--muted); }
  .legend-right { color: var(--text); font-weight: 500; }

  /* RESPONSIVE */
  @media (max-width: 1024px) {
    .action-row  { grid-template-columns: repeat(2, 1fr); }
    .charts-row  { grid-template-columns: 1fr; }
  }
  @media (max-width: 768px) {
    .sidebar      { display: none; }
    .main-content { margin-left: 0; width: 100vw; padding: 16px; }
    .stat-grid    { grid-template-columns: 1fr; }
    .action-row   { grid-template-columns: 1fr; }
  }
</style>
</head>
<body>
<div class="layout">

  <!-- SIDEBAR -->
  <aside class="sidebar">
    <div class="sidebar-brand">FinTrack<span>.</span></div>
    <nav class="sidebar-nav">
      <a class="nav-item active" href="dashboard.jsp">
        <span class="nav-icon">&#9632;</span> Dashboard
      </a>
      <a class="nav-item" href="addExpense.jsp?type=Income">
        <span class="nav-icon">&#43;</span> Add Income
      </a>
      <a class="nav-item" href="addExpense.jsp?type=Expense">
        <span class="nav-icon">&#8722;</span> Add Expense
      </a>
      <a class="nav-item" href="viewExpense.jsp">
        <span class="nav-icon">&#9776;</span> Transactions
      </a>
    </nav>
    <div class="sidebar-bottom">
      <a href="logout" class="btn-signout">Sign Out</a>
    </div>
  </aside>

  <!-- MAIN CONTENT -->
  <div class="main-content">

    <div class="topbar">
      <div class="topbar-left">
        <h2>Dashboard</h2>
        <p>Welcome back, track your finances today</p>
      </div>
      <div class="user-chip">
        <div class="user-avatar"><%= userName.substring(0,1).toUpperCase() %></div>
        <span class="user-name"><%= userName %></span>
      </div>
    </div>

    <!-- ALERT -->
    <div class="alert-box" id="savingsAlert">
      <span id="savingsMsg"></span>
    </div>

    <!-- STAT CARDS -->
    <div class="stat-grid">
      <div class="stat-card income-card">
        <div class="stat-label">Total Income</div>
        <div class="stat-value" id="totalIncome">Rs. 0</div>
        <div class="stat-sub">All time earnings</div>
      </div>
      <div class="stat-card expense-card">
        <div class="stat-label">Total Expenses</div>
        <div class="stat-value" id="totalExpense">Rs. 0</div>
        <div class="stat-sub">All time spending</div>
      </div>
      <div class="stat-card balance-card">
        <div class="stat-label">Net Savings</div>
        <div class="stat-value" id="totalBalance">Rs. 0</div>
        <div class="stat-sub">Income minus Expenses</div>
      </div>
    </div>

    <!-- BUDGET -->
    <div class="budget-card">
      <div class="budget-type-row">
        <button class="budget-type-btn active" id="btnWeekly"  onclick="selectBudgetType('weekly')">Weekly Budget</button>
        <button class="budget-type-btn"         id="btnMonthly" onclick="selectBudgetType('monthly')">Monthly Budget</button>
      </div>
      <div class="budget-top">
        <span class="budget-label" id="budgetLabel">Set Weekly Budget Limit (Rs.):</span>
        <div class="budget-input-row">
          <input type="number" id="budgetInput" class="budget-input" placeholder="e.g. 5000" min="0" step="100" />
          <button class="btn-set-budget"  onclick="setBudget()">Set Budget</button>
          <button class="btn-edit-budget" onclick="editBudget()">Edit</button>
          <span class="budget-status" id="budgetStatus"></span>
        </div>
      </div>
      <div class="budget-bar-wrap">
        <div class="budget-bar" id="budgetBar"></div>
      </div>
    </div>

    <!-- ACTION BUTTONS — 3 only, no recurring -->
    <div class="action-row">
      <a href="addExpense.jsp?type=Income"  class="btn-action btn-income">Add Income</a>
      <a href="addExpense.jsp?type=Expense" class="btn-action btn-expense">Add Expense</a>
      <a href="viewExpense.jsp"             class="btn-action btn-view">View Transactions</a>
    </div>

    <!-- EXPORT -->
    <div class="export-row">
      <button class="btn-export btn-pdf"   onclick="exportPDF()">Export PDF</button>
      <button class="btn-export btn-excel" onclick="exportExcel()">Export Excel</button>
    </div>

    <!-- CHARTS -->
    <div class="charts-row">
      <div class="chart-card">
        <div class="chart-card-header">
          <div class="chart-card-title">Income vs Expense</div>
          <div class="tab-group">
            <button class="tab-btn active" onclick="switchTab('daily',   this)">Daily</button>
            <button class="tab-btn"        onclick="switchTab('monthly', this)">Monthly</button>
            <button class="tab-btn"        onclick="switchTab('yearly',  this)">Yearly</button>
          </div>
        </div>
        <div class="chart-canvas-wrap">
          <canvas id="mainChart"></canvas>
        </div>
      </div>
      <div class="chart-card">
        <div class="chart-card-header">
          <div class="chart-card-title">Spending by Category</div>
        </div>
        <div class="donut-wrap">
          <canvas id="donutChart"></canvas>
          <div class="donut-center">
            <div class="dc-value" id="donutTotal">Rs. 0</div>
            <div class="dc-label">Total Spent</div>
          </div>
        </div>
        <div class="donut-legend" id="donutLegend"></div>
      </div>
    </div>

  </div>
</div>

<script>
  var chartInstance   = null;
  var donutInstance   = null;
  var chartData       = {};
  var expenseTotal    = 0;
  var allTransactions = [];
  var budgetType      = 'weekly';

  function fmt(val) {
    return 'Rs. ' + parseFloat(val || 0).toLocaleString('en-IN', { maximumFractionDigits: 2 });
  }

  // BUDGET
  function selectBudgetType(type) {
    budgetType = type;
    document.getElementById('btnWeekly').classList.toggle('active',  type === 'weekly');
    document.getElementById('btnMonthly').classList.toggle('active', type === 'monthly');
    document.getElementById('budgetLabel').textContent = type === 'weekly'
      ? 'Set Weekly Budget Limit (Rs.):' : 'Set Monthly Budget Limit (Rs.):';
    var saved = localStorage.getItem('fintrack_budget_' + type);
    document.getElementById('budgetInput').value = saved ? saved : '';
    checkBudget(expenseTotal);
  }

  function editBudget() {
    document.getElementById('budgetInput').value = '';
    document.getElementById('budgetInput').focus();
    document.getElementById('budgetStatus').textContent = '';
    document.getElementById('budgetBar').style.width = '0%';
  }

  function setBudget() {
    var val = parseFloat(document.getElementById('budgetInput').value);
    if (!val || val <= 0) { alert('Please enter a valid budget amount.'); return; }
    localStorage.setItem('fintrack_budget_' + budgetType, val);
    checkBudget(expenseTotal);
    alert((budgetType === 'weekly' ? 'Weekly' : 'Monthly') + ' budget set to Rs. ' + val.toLocaleString('en-IN'));
  }

  function checkBudget(expense) {
    var budget  = parseFloat(localStorage.getItem('fintrack_budget_' + budgetType) || 0);
    var alertEl = document.getElementById('savingsAlert');
    var msgEl   = document.getElementById('savingsMsg');
    var bar     = document.getElementById('budgetBar');
    var status  = document.getElementById('budgetStatus');

    if (budget > 0) {
      var saved = localStorage.getItem('fintrack_budget_' + budgetType);
      if (saved) document.getElementById('budgetInput').value = saved;
      var pct = Math.min((expense / budget) * 100, 100);
      bar.style.width      = pct + '%';
      bar.style.background = pct >= 100 ? '#ff647c' : pct >= 80 ? '#ffb800' : '#00c48c';
      status.textContent   = 'Rs. ' + expense.toLocaleString('en-IN') + ' / Rs. ' + budget.toLocaleString('en-IN');
      if (expense >= budget) {
        alertEl.className = 'alert-box show danger';
        msgEl.textContent = 'BUDGET EXCEEDED! You spent Rs. ' + expense.toLocaleString('en-IN') +
          ' out of Rs. ' + budget.toLocaleString('en-IN') + ' ' + budgetType + ' budget!';
      } else if (expense >= budget * 0.8) {
        alertEl.className = 'alert-box show warning';
        msgEl.textContent = 'Warning: ' + Math.round(pct) + '% of your ' + budgetType +
          ' budget used. (Rs. ' + expense.toLocaleString('en-IN') + ' / Rs. ' + budget.toLocaleString('en-IN') + ')';
      } else {
        alertEl.className = 'alert-box';
      }
    } else {
      bar.style.width    = '0%';
      status.textContent = '';
    }
  }

  // EXPORT
  function getTableRows() {
    var rows = [];
    for (var i = 0; i < allTransactions.length; i++) {
      var t = allTransactions[i];
      rows.push([
        i + 1, t.title,
        (t.type === 'Income' ? '+ ' : '- ') + 'Rs. ' + parseFloat(t.amount).toLocaleString('en-IN'),
        t.type, t.category, t.date
      ]);
    }
    return rows;
  }

  function exportPDF() {
    if (allTransactions.length === 0) { alert('No transactions to export.'); return; }
    var jsPDF = window.jspdf.jsPDF;
    var doc   = new jsPDF();
    doc.setFontSize(18);
    doc.text('FinTrack - Transaction Report', 14, 20);
    doc.setFontSize(11);
    doc.text('Generated: ' + new Date().toLocaleDateString('en-IN'), 14, 28);
    doc.autoTable({
      startY: 34,
      head: [['#', 'Title', 'Amount', 'Type', 'Category', 'Date']],
      body: getTableRows(),
      styles: { fontSize: 9 },
      headStyles: { fillColor: [108, 99, 255] }
    });
    doc.save('FinTrack_Transactions.pdf');
  }

  function exportExcel() {
    if (allTransactions.length === 0) { alert('No transactions to export.'); return; }
    var data = [['#', 'Title', 'Amount', 'Type', 'Category', 'Date']];
    var rows = getTableRows();
    for (var i = 0; i < rows.length; i++) data.push(rows[i]);
    var ws = XLSX.utils.aoa_to_sheet(data);
    var wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, ws, 'Transactions');
    XLSX.writeFile(wb, 'FinTrack_Transactions.xlsx');
  }

  // DONUT CHART
  function renderDonut(transactions) {
    var categories = {};
    var total = 0;
    for (var i = 0; i < transactions.length; i++) {
      var t = transactions[i];
      if (t.type === 'Expense') {
        var amt = parseFloat(t.amount);
        categories[t.category] = (categories[t.category] || 0) + amt;
        total += amt;
      }
    }
    var labels = Object.keys(categories);
    var values = [];
    for (var j = 0; j < labels.length; j++) values.push(categories[labels[j]]);
    var colors = ['#6c63ff','#00c48c','#ff647c','#ffb800','#4fc3f7','#f472b6','#a78bfa','#34d399'];
    document.getElementById('donutTotal').textContent = fmt(total);
    if (donutInstance) donutInstance.destroy();
    if (labels.length === 0) return;
    var ctx = document.getElementById('donutChart').getContext('2d');
    donutInstance = new Chart(ctx, {
      type: 'doughnut',
      data: { labels: labels, datasets: [{ data: values, backgroundColor: colors, borderWidth: 0 }] },
      options: {
        responsive: true, maintainAspectRatio: false, cutout: '72%',
        plugins: {
          legend: { display: false },
          tooltip: { callbacks: { label: function(c) { return ' Rs. ' + c.parsed.toLocaleString('en-IN'); } } }
        }
      }
    });
    var legend = '';
    for (var k = 0; k < labels.length && k < 5; k++) {
      var pct = total > 0 ? Math.round((values[k] / total) * 100) : 0;
      legend += '<div class="legend-item">'
              + '<span class="legend-left"><span class="legend-dot" style="background:' + colors[k] + '"></span>' + labels[k] + '</span>'
              + '<span class="legend-right">' + pct + '%</span></div>';
    }
    document.getElementById('donutLegend').innerHTML = legend;
  }

  // BAR CHART
  function switchTab(tab, btn) {
    var btns = document.querySelectorAll('.tab-btn');
    for (var i = 0; i < btns.length; i++) btns[i].classList.remove('active');
    btn.classList.add('active');
    renderChart(tab);
  }

  function renderChart(tab) {
    var labels  = tab === 'daily'   ? chartData.dailyLabels  : tab === 'monthly' ? chartData.monthLabels  : chartData.yearLabels;
    var income  = tab === 'daily'   ? chartData.dailyIncome  : tab === 'monthly' ? chartData.monthIncome  : chartData.yearIncome;
    var expense = tab === 'daily'   ? chartData.dailyExpense : tab === 'monthly' ? chartData.monthExpense : chartData.yearExpense;
    if (chartInstance) chartInstance.destroy();
    var ctx = document.getElementById('mainChart').getContext('2d');
    chartInstance = new Chart(ctx, {
      type: 'bar',
      data: {
        labels: (labels && labels.length) ? labels : ['No data yet'],
        datasets: [
          { label: 'Income',  data: income  || [], backgroundColor: 'rgba(0,196,140,0.8)',  borderWidth: 0, borderRadius: 6 },
          { label: 'Expense', data: expense || [], backgroundColor: 'rgba(255,100,124,0.8)', borderWidth: 0, borderRadius: 6 }
        ]
      },
      options: {
        responsive: true, maintainAspectRatio: false,
        plugins: {
          legend: { position: 'top', labels: { color: '#8b92b8', font: { size: 11 } } },
          tooltip: { callbacks: { label: function(c) { return ' Rs. ' + c.parsed.y.toLocaleString('en-IN'); } } }
        },
        scales: {
          x: { ticks: { color: '#8b92b8', font: { size: 10 } }, grid: { color: 'rgba(255,255,255,0.04)' } },
          y: { beginAtZero: true, ticks: { color: '#8b92b8', font: { size: 10 }, callback: function(v) { return 'Rs.' + v.toLocaleString('en-IN'); } }, grid: { color: 'rgba(255,255,255,0.06)' } }
        }
      }
    });
  }

  // LOAD DATA
  fetch('dashboardData')
    .then(function(res) { return res.json(); })
    .then(function(data) {
      chartData    = data;
      var income   = parseFloat(data.totalIncome  || 0);
      var expense  = parseFloat(data.totalExpense || 0);
      var balance  = income - expense;
      expenseTotal = expense;

      document.getElementById('totalIncome').textContent  = fmt(income);
      document.getElementById('totalExpense').textContent = fmt(expense);
      document.getElementById('totalBalance').textContent = fmt(balance);

      checkBudget(expense);

      var budget  = parseFloat(localStorage.getItem('fintrack_budget_' + budgetType) || 0);
      var alertEl = document.getElementById('savingsAlert');
      var msgEl   = document.getElementById('savingsMsg');
      if (!budget) {
        if (balance < 0) {
          alertEl.className = 'alert-box show danger';
          msgEl.textContent = 'Your expenses exceed your income by ' + fmt(Math.abs(balance)) + '. Consider cutting expenses!';
        } else if (income > 0 && balance < income * 0.2) {
          alertEl.className = 'alert-box show warning';
          msgEl.textContent = 'Your savings are low (' + fmt(balance) + '). Try to save at least 20% of your income.';
        }
      }
      renderChart('daily');
    })
    .catch(function(err) { console.error('Dashboard error:', err); });

  fetch('getTransactions')
    .then(function(res) { return res.json(); })
    .then(function(data) { allTransactions = data; renderDonut(data); })
    .catch(function(err) { console.error('Transactions error:', err); });

  window.addEventListener('DOMContentLoaded', function() {
    selectBudgetType('weekly');
  });
</script>
</body>
</html>
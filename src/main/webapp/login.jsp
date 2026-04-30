<%
    if(session.getAttribute("user") != null){
        response.sendRedirect("dashboard.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Finance Manager - Sign In</title>
<link href="https://fonts.googleapis.com/css2?family=Playfair+Display:ital,wght@0,600;1,400&family=DM+Sans:wght@300;400;500&display=swap" rel="stylesheet">
<style>
 *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
  html {
    width: 100%;
    height: 100%;
    margin: 0;
    padding: 0;
    overflow: hidden;
  }
  :root {
    --accent: #5b5ef4;
    --green: #1cc88a;
    --dark: #1a1a2e;
    --card: #ffffff;
    --text: #2d2d2d;
    --muted: #888;
    --input-bg: #f7f8fc;
    --border: #e0e3ef;
  }
  body {
    font-family: 'DM Sans', sans-serif;
    min-height: 100vh;
    height: 100vh;
    width: 100vw;
    display: flex;
    background: var(--dark);
    overflow: hidden;
    margin: 0;
    padding: 0;
  }
  /* LEFT PANEL */
  .left-panel {
    flex: 1;
    background: linear-gradient(145deg, #1a1a2e 0%, #16213e 40%, #0f3460 100%);
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    padding: 48px 52px;
    position: relative;
    overflow: hidden;
    height: 100vh;
  }
  .left-panel::before {
    content: '';
    position: absolute;
    width: 420px; height: 420px;
    border-radius: 50%;
    border: 60px solid rgba(91,94,244,0.08);
    top: -120px; left: -120px;
  }
  .left-panel::after {
    content: '';
    position: absolute;
    width: 300px; height: 300px;
    border-radius: 50%;
    border: 40px solid rgba(28,200,138,0.07);
    bottom: -80px; right: -80px;
  }
  .brand {
    font-family: 'Playfair Display', serif;
    font-size: 1.6rem;
    color: white;
    position: relative; z-index: 1;
  }
  .brand span { color: var(--green); }
  .left-content { position: relative; z-index: 1; }
  .tagline {
    font-size: 0.78rem;
    font-weight: 500;
    text-transform: uppercase;
    letter-spacing: 2.5px;
    color: var(--green);
    margin-bottom: 18px;
  }
  .left-content h1 {
    font-family: 'Playfair Display', serif;
    font-size: 3rem;
    color: white;
    line-height: 1.15;
    margin-bottom: 20px;
  }
  .left-content h1 em {
    font-style: italic;
    color: rgba(255,255,255,0.5);
  }
  .left-content .desc {
    color: rgba(255,255,255,0.5);
    font-size: 0.95rem;
    font-weight: 300;
    line-height: 1.75;
    max-width: 340px;
  }
  .quote-box {
    position: relative; z-index: 1;
    border-left: 3px solid var(--green);
    padding: 16px 20px;
    background: rgba(255,255,255,0.06);
    border-radius: 0 10px 10px 0;
    min-height: 90px;
  }
  .quote-text {
    font-family: 'Playfair Display', serif;
    font-style: italic;
    font-size: 1.02rem;
    color: rgba(255,255,255,0.85);
    line-height: 1.65;
    transition: opacity 0.5s ease;
  }
  .quote-author {
    font-size: 0.78rem;
    color: var(--green);
    margin-top: 10px;
    font-weight: 500;
    transition: opacity 0.5s ease;
  }
  .quote-dots { display: flex; gap: 6px; margin-top: 14px; }
  .dot {
    width: 6px; height: 6px; border-radius: 50%;
    background: rgba(255,255,255,0.2);
    transition: background 0.3s; cursor: pointer;
  }
  .dot.active { background: var(--green); }

  /* RIGHT PANEL */
  .right-panel {
    width: 38%;
    min-width: 420px;
    background: var(--card);
    display: flex;
    flex-direction: column;
    justify-content: center;
    padding: 48px 52px;
    height: 100vh;
    overflow-y: auto;
  }

  /* USER TOGGLE */
  .user-toggle {
    display: flex;
    background: var(--input-bg);
    border-radius: 10px;
    padding: 4px;
    margin-bottom: 32px;
    gap: 4px;
    width: 80%;
  }
  .user-toggle a {
    flex: 1; text-align: center;
    padding: 9px;
    border-radius: 8px;
    font-size: 0.85rem;
    font-weight: 500;
    text-decoration: none;
    color: var(--muted);
    transition: all 0.2s;
  }
  .user-toggle a.active {
    background: white;
    color: var(--accent);
    box-shadow: 0 1px 4px rgba(0,0,0,0.1);
  }

  .right-panel h2 {
    font-family: 'Playfair Display', serif;
    font-size: 2rem; color: var(--text); margin-bottom: 6px;
  }
  .right-panel .subtitle {
    color: var(--muted); font-size: 0.9rem; margin-bottom: 28px;
  }
  .form-group { margin-bottom: 20px; }
  .form-group label {
    display: block; font-size: 0.78rem; font-weight: 500;
    color: var(--muted); text-transform: uppercase;
    letter-spacing: 0.8px; margin-bottom: 8px;
  }
  .form-group input {
    width: 100%; padding: 13px 16px;
    background: var(--input-bg); border: 1.5px solid var(--border);
    border-radius: 10px; font-size: 0.95rem;
    font-family: 'DM Sans', sans-serif; color: var(--text);
    transition: border-color 0.2s, box-shadow 0.2s; outline: none;
  }
  .form-group input:focus {
    border-color: var(--accent);
    box-shadow: 0 0 0 3px rgba(91,94,244,0.1);
  }

  /* PASSWORD WRAPPER */
  .password-wrap {
    position: relative;
  }
  .password-wrap input {
    padding-right: 48px;
  }
  .toggle-pass {
    position: absolute;
    right: 14px; top: 50%;
    transform: translateY(-50%);
    background: none; border: none;
    cursor: pointer; color: var(--muted);
    font-size: 0.8rem; font-family: 'DM Sans', sans-serif;
    font-weight: 500; padding: 0;
    transition: color 0.2s;
  }
  .toggle-pass:hover { color: var(--accent); }

  .form-row {
    display: flex; align-items: center;
    margin-bottom: 24px;
  }
  .remember {
    display: flex; align-items: center; gap: 8px;
    font-size: 0.85rem; color: var(--muted); cursor: pointer;
  }
  .remember input[type="checkbox"] {
    width: 16px; height: 16px; accent-color: var(--accent);
  }
  .btn-signin {
    width: 100%; padding: 14px;
    background: linear-gradient(135deg, var(--accent), #8b5cf6);
    color: white; border: none; border-radius: 10px;
    font-size: 1rem; font-family: 'DM Sans', sans-serif;
    font-weight: 500; cursor: pointer;
    transition: transform 0.15s, box-shadow 0.15s;
  }
  .btn-signin:hover {
    transform: translateY(-1px);
    box-shadow: 0 8px 20px rgba(91,94,244,0.35);
  }
  .error-msg {
    background: #fff0f0; border: 1px solid #ffcccc; color: #cc0000;
    padding: 10px 14px; border-radius: 8px; font-size: 0.85rem;
    margin-bottom: 16px; display: none;
  }
  .success-msg {
    background: #eafaf5; border: 1px solid #a8e6cf; color: #1a7a4a;
    padding: 10px 14px; border-radius: 8px; font-size: 0.85rem;
    margin-bottom: 16px; display: none;
  }
  @media (max-width: 768px) {
    .left-panel { display: none; }
    .right-panel { width: 100%; padding: 40px 28px; }
  }
</style>
</head>
<body>

<!-- LEFT PANEL -->
<div class="left-panel">
  <div class="brand">FinTrack.</div>
  <div class="left-content">
    <div class="tagline">Take Control of Your Money</div>
    <h1>Handle your<br>finances,<br><em>effortlessly.</em></h1>
    <p class="desc">
      Track every rupee, understand your spending patterns,
      and grow your savings - all in one place.
    </p>
  </div>
  <div>
    <div class="quote-box">
      <div class="quote-text" id="quoteText"></div>
      <div class="quote-author" id="quoteAuthor"></div>
      <div class="quote-dots" id="quoteDots"></div>
    </div>
  </div>
</div>

<!-- RIGHT PANEL -->
<div class="right-panel">

  <!-- EXISTING / NEW USER TOGGLE - shifted left with width 80% -->
  <div class="user-toggle">
    <a href="login.jsp" class="active">Existing User</a>
    <a href="signup.jsp">New User</a>
  </div>

  <h2>Sign In</h2>
  <p class="subtitle">Welcome back - enter your credentials</p>

  <div class="error-msg"   id="errorMsg">Invalid email or password. Please try again.</div>
  <div class="success-msg" id="successMsg">Account created! Please sign in.</div>

  <form action="login" method="post">
    <div class="form-group">
      <label>Email Address</label>
      <input type="email" name="email" id="emailInput"
        placeholder="Enter your email" required>
    </div>

    <div class="form-group">
      <label>Password</label>
      <div class="password-wrap">
        <input type="password" name="password" id="passwordInput"
          placeholder="Enter your password" required>
        <button type="button" class="toggle-pass" id="toggleBtn" onclick="togglePassword()">Show</button>
      </div>
    </div>

    <div class="form-row">
      <label class="remember">
        <input type="checkbox" name="remember" id="rememberCheck"> Remember me
      </label>
    </div>

    <button type="submit" class="btn-signin">Sign In</button>
  </form>

</div>

<script>
  // Show / Hide password
  function togglePassword() {
    const input = document.getElementById('passwordInput');
    const btn   = document.getElementById('toggleBtn');
    if (input.type === 'password') {
      input.type = 'text';
      btn.textContent = 'Hide';
    } else {
      input.type = 'password';
      btn.textContent = 'Show';
    }
  }

  // Rotating quotes
  const quotes = [
    { text: "Do not save what is left after spending, but spend what is left after saving.", author: "- Warren Buffett" },
    { text: "A budget is telling your money where to go instead of wondering where it went.", author: "- Dave Ramsey" }
  ];

  let current = 0;
  const dotsEl = document.getElementById('quoteDots');
  const textEl = document.getElementById('quoteText');
  const authEl = document.getElementById('quoteAuthor');

  quotes.forEach((_, i) => {
    const d = document.createElement('div');
    d.className = 'dot' + (i === 0 ? ' active' : '');
    d.onclick = () => showQuote(i);
    dotsEl.appendChild(d);
  });

  function showQuote(i) {
    textEl.style.opacity = '0';
    authEl.style.opacity = '0';
    setTimeout(() => {
      current = i;
      textEl.textContent = quotes[i].text;
      authEl.textContent = quotes[i].author;
      textEl.style.opacity = '1';
      authEl.style.opacity = '1';
      document.querySelectorAll('.dot').forEach((d, j) =>
        d.classList.toggle('active', j === i));
    }, 400);
  }

  showQuote(0);
  setInterval(() => showQuote((current + 1) % quotes.length), 5000);

  // Cookie auto-fill
  function getCookie(name) {
    const v = `; ${document.cookie}`.split(`; ${name}=`);
    if (v.length === 2) return decodeURIComponent(v.pop().split(';').shift());
    return null;
  }
  window.addEventListener('DOMContentLoaded', () => {
    const e = getCookie('email'), p = getCookie('password');
    if (e) { document.getElementById('emailInput').value = e; document.getElementById('rememberCheck').checked = true; }
    if (p) { document.getElementById('passwordInput').value = p; }
    const params = new URLSearchParams(window.location.search);
    if (params.get('error')  === '1')       document.getElementById('errorMsg').style.display   = 'block';
    if (params.get('signup') === 'success') document.getElementById('successMsg').style.display = 'block';
  });
</script>
</body>
</html>
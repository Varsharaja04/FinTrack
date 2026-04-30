<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Finance Manager - Create Account</title>
<link href="https://fonts.googleapis.com/css2?family=Playfair+Display:ital,wght@0,600;1,400&family=DM+Sans:wght@300;400;500&display=swap" rel="stylesheet">
<style>
  *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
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
    display: flex;
    background: var(--dark);
    overflow: hidden;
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
  .steps {
    position: relative; z-index: 1;
    display: flex;
    flex-direction: column;
    gap: 16px;
  }
  .step {
    display: flex;
    align-items: center;
    gap: 14px;
  }
  .step-icon {
    width: 36px; height: 36px;
    border-radius: 50%;
    background: rgba(28,200,138,0.15);
    border: 1px solid rgba(28,200,138,0.3);
    display: flex; align-items: center;
    justify-content: center;
    font-size: 1rem; flex-shrink: 0;
  }
  .step-text {
    font-size: 0.88rem;
    color: rgba(255,255,255,0.65);
    line-height: 1.4;
  }
  .step-text strong {
    color: white;
    display: block;
    font-size: 0.9rem;
  }

  /* RIGHT PANEL */
  .right-panel {
    width: 460px;
    background: var(--card);
    display: flex;
    flex-direction: column;
    justify-content: center;
    padding: 60px 50px;
  }

  /* NEW USER / EXISTING USER toggle */
  .user-toggle {
    display: flex;
    background: var(--input-bg);
    border-radius: 10px;
    padding: 4px;
    margin-bottom: 32px;
    gap: 4px;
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
  .form-group { margin-bottom: 18px; }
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
  .btn-register {
    width: 100%; padding: 14px;
    background: linear-gradient(135deg, var(--green), #17a672);
    color: white; border: none; border-radius: 10px;
    font-size: 1rem; font-family: 'DM Sans', sans-serif;
    font-weight: 500; cursor: pointer;
    transition: transform 0.15s, box-shadow 0.15s;
    margin-top: 8px;
  }
  .btn-register:hover {
    transform: translateY(-1px);
    box-shadow: 0 8px 20px rgba(28,200,138,0.35);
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
    <div class="tagline">Start Your Journey</div>
    <h1>Track smarter,<br>save <em>better.</em></h1>
    <p class="desc">
      Join thousands managing their money wisely.
      Every rupee tracked is a step closer to financial freedom.
    </p>
  </div>
  <div class="steps">
    <div class="step">
      <div class="step-icon">1</div>
      <div class="step-text">
        <strong>Create your account</strong>
        Takes less than a minute
      </div>
    </div>
    <div class="step">
      <div class="step-icon">2</div>
      <div class="step-text">
        <strong>Add income and expenses</strong>
        Track every transaction easily
      </div>
    </div>
    <div class="step">
      <div class="step-icon">3</div>
      <div class="step-text">
        <strong>See your financial health</strong>
        Visual charts and savings alerts
      </div>
    </div>
  </div>
</div>

<!-- RIGHT PANEL -->
<div class="right-panel">

  <!-- NEW USER / EXISTING USER TOGGLE -->
  <div class="user-toggle">
    <a href="login.jsp">Existing User</a>
    <a href="signup.jsp" class="active">New User</a>
  </div>

  <h2>Create Account</h2>
  <p class="subtitle">Fill in your details to get started</p>

  <form action="register" method="post">
    <div class="form-group">
      <label>Full Name</label>
      <input type="text" name="name"
        placeholder="Enter your full name" required>
    </div>
    <div class="form-group">
      <label>Email Address</label>
      <input type="email" name="email"
        placeholder="Enter your email" required>
    </div>
    <div class="form-group">
      <label>Password</label>
      <input type="password" name="password"
        placeholder="Enter your password" required>
    </div>
    <button type="submit" class="btn-register">Create Account</button>
  </form>

</div>

</body>
</html>
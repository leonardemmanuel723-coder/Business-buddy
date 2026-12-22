"use strict";

(() => {
  const STORAGE_KEY = "business_buddy_workspace_v1";
  const app = document.getElementById("app");
  const toastRegion = document.getElementById("toast-region");

  const icons = {
    sparkles:
      '<path d="m12 3 1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8L12 3Z"/><path d="m19 14 .9 2.1L22 17l-2.1.9L19 20l-.9-2.1L16 17l2.1-.9L19 14Z"/>',
    dashboard:
      '<rect x="3" y="3" width="8" height="8" rx="2"/><rect x="13" y="3" width="8" height="5" rx="2"/><rect x="13" y="10" width="8" height="11" rx="2"/><rect x="3" y="13" width="8" height="8" rx="2"/>',
    products:
      '<path d="m12 3 9 5-9 5-9-5 9-5Z"/><path d="m3 12 9 5 9-5"/><path d="m3 16 9 5 9-5"/><path d="M12 13v8"/>',
    sales:
      '<path d="M3 3v18h18"/><path d="m7 14 4-4 4 3 6-7"/><path d="M17 6h4v4"/>',
    expenses:
      '<path d="M4 3h16v18l-3-2-3 2-3-2-3 2-4-2V3Z"/><path d="M8 8h8M8 12h8M8 16h3"/>',
    customers:
      '<path d="M16 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="10" cy="7" r="4"/><path d="M20 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/>',
    debts:
      '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 10h18M7 15h3"/><path d="m16 14 2 2 3-4"/>',
    reports:
      '<path d="M4 19V5M4 19h17"/><path d="M8 15v-4M13 15V7M18 15v-7"/>',
    notifications:
      '<path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9"/><path d="M10 21h4"/>',
    menu:
      '<path d="M4 6h16M4 12h16M4 18h16"/>',
    plus:
      '<path d="M12 5v14M5 12h14"/>',
    search:
      '<circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/>',
    edit:
      '<path d="M12 20h9"/><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L8 18l-4 1 1-4Z"/>',
    trash:
      '<path d="M3 6h18M8 6V4h8v2M19 6l-1 14H6L5 6"/><path d="M10 11v5M14 11v5"/>',
    check:
      '<path d="m5 12 4 4L19 6"/>',
    chevron:
      '<path d="m9 18 6-6-6-6"/>',
    bell:
      '<path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9"/><path d="M10 21h4"/>',
    logout:
      '<path d="M10 17l5-5-5-5M15 12H3"/><path d="M12 3h6a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-6"/>',
    lock:
      '<rect x="4" y="10" width="16" height="11" rx="2"/><path d="M8 10V7a4 4 0 1 1 8 0v3M12 14v3"/>',
    wifi:
      '<path d="M5 12.55a11 11 0 0 1 14.08 0M1.42 9a16 16 0 0 1 21.16 0M8.53 16.11a6 6 0 0 1 6.95 0M12 20h.01"/>',
    arrowUp:
      '<path d="M7 17 17 7M7 7h10v10"/>',
    arrowRight:
      '<path d="M5 12h14M13 6l6 6-6 6"/>',
    bag:
      '<path d="M5 8h14l1 13H4L5 8Z"/><path d="M9 8V6a3 3 0 0 1 6 0v2"/>',
    wallet:
      '<rect x="3" y="5" width="18" height="15" rx="2"/><path d="M3 8h18M16 14h.01"/>',
    receipt:
      '<path d="M4 3h16v18l-4-2-4 2-4-2-4 2V3Z"/><path d="M8 8h8M8 12h8M8 16h4"/>',
    clock:
      '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
    package:
      '<path d="m12 3 9 5-9 5-9-5 9-5Z"/><path d="M3 8v9l9 5 9-5V8M12 13v9"/>',
    users:
      '<path d="M16 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="10" cy="7" r="4"/><path d="M20 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/>',
    download:
      '<path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><path d="m7 10 5 5 5-5M12 15V3"/>',
    close:
      '<path d="m18 6-12 12M6 6l12 12"/>',
    info:
      '<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/>',
    calendar:
      '<rect x="3" y="5" width="18" height="16" rx="2"/><path d="M16 3v4M8 3v4M3 11h18"/>',
    star:
      '<path d="m12 3 2.7 5.5 6.1.9-4.4 4.3 1 6.1-5.4-2.9-5.4 2.9 1-6.1-4.4-4.3 6.1-.9L12 3Z"/>',
    spark:
      '<path d="m12 3 1.2 5.8L19 11l-5.8 1.2L12 18l-1.2-5.8L5 11l5.8-2.2L12 3Z"/>',
    checkCircle:
      '<circle cx="12" cy="12" r="9"/><path d="m8 12 2.5 2.5L16 9"/>',
    moon:
      '<path d="M20.9 13A9 9 0 0 1 11 3.1 9 9 0 1 0 20.9 13Z"/>',
    sun:
      '<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.93 4.93l1.42 1.42m11.3 11.3 1.42 1.42M2 12h2m16 0h2M4.93 19.07l1.42-1.42m11.3-11.3 1.42-1.42"/>',
  };

  const navigation = [
    { id: "dashboard", label: "Overview", icon: "dashboard" },
    { id: "products", label: "Products", icon: "products" },
    { id: "sales", label: "Sales", icon: "sales" },
    { id: "expenses", label: "Expenses", icon: "expenses" },
    { id: "customers", label: "Customers", icon: "customers" },
    { id: "debts", label: "Debts", icon: "debts" },
    { id: "reports", label: "Reports", icon: "reports" },
    { id: "notifications", label: "Notifications", icon: "notifications" },
  ];

  let state;
  let currentPage = "dashboard";
  let menuOpen = false;
  let toastTimeout;

  function icon(name, className = "") {
    return `<svg class="icon ${className}" viewBox="0 0 24 24" aria-hidden="true">${icons[name] || icons.info}</svg>`;
  }

  function escapeHtml(value) {
    return String(value ?? "").replace(/[&<>"']/g, (character) => {
      const entities = {
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        '"': "&quot;",
        "'": "&#39;",
      };
      return entities[character];
    });
  }

  function makeId(prefix) {
    if (window.crypto && typeof window.crypto.randomUUID === "function") {
      return `${prefix}_${window.crypto.randomUUID()}`;
    }
    return `${prefix}_${Date.now()}_${Math.random().toString(36).slice(2, 9)}`;
  }

  function localDateString(date) {
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, "0");
    const day = String(date.getDate()).padStart(2, "0");
    return `${year}-${month}-${day}`;
  }

  function createStarterData() {
    return {
      signedIn: false,
      theme: "light",
      products: [],
      sales: [],
      expenses: [],
      customers: [],
      notifications: [],
    };
  }

  function normalizeState(value) {
    if (!value || typeof value !== "object" || Array.isArray(value)) {
      throw new Error("Saved business data has an invalid format.");
    }
    const normalized = { ...value };
    const demoIds = {
      products: new Set(["p1", "p2", "p3", "p4", "product_tote", "product_mug", "product_book", "product_candle"]),
      sales: new Set(["s0", "s1", "s2", "s3", "s4", "s5", "s6"]),
      expenses: new Set(["e1", "e2", "expense_packaging", "expense_rent"]),
      customers: new Set(["c1", "c2", "c3", "customer_olivia", "customer_noah", "customer_ava"]),
      notifications: new Set(["n1", "n2", "notice_welcome", "notice_low_candle"]),
    };
    for (const [key, ids] of Object.entries(demoIds)) {
      const records = Array.isArray(normalized[key]) ? normalized[key] : [];
      normalized[key] = records.filter((record) =>
        record && typeof record === "object" && !ids.has(record.id) &&
        !(key === "sales" && /^sale_demo_\d+$/.test(String(record.id))),
      );
    }
    normalized.signedIn = normalized.signedIn === true;
    normalized.theme = normalized.theme === "dark" ? "dark" : "light";
    return normalized;
  }

  function persistState(showError = true) {
    try {
      window.localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
      return true;
    } catch (error) {
      if (showError) {
        showToast(`Could not save your changes on this device: ${error.message}`, true);
      }
      return false;
    }
  }

  function loadState() {
    try {
      const raw = window.localStorage.getItem(STORAGE_KEY);
      if (!raw) {
        state = createStarterData();
        persistState();
        return;
      }
      const saved = JSON.parse(raw);
      state = normalizeState(saved);
      if (JSON.stringify(state) !== JSON.stringify(saved)) persistState();
    } catch (error) {
      renderFatal(
        "Your local workspace could not be opened.",
        `${error.message} Your saved records have not been changed. Clear this site's Business Buddy local storage only if you want to start fresh.`,
      );
      throw error;
    }
  }

  function renderFatal(title, message) {
    if (!app) return;
    app.innerHTML = `
      <main class="fatal-page">
        <section class="fatal-card">
          <div class="brand"><span class="brand-mark">${icon("sparkles")}</span>business buddy</div>
          <h1>${escapeHtml(title)}</h1>
          <p>${escapeHtml(message)}</p>
        </section>
      </main>`;
  }

  function showToast(message, isError = false) {
    const toast = document.createElement("div");
    toast.className = `toast${isError ? " error" : ""}`;
    toast.innerHTML = `${icon(isError ? "info" : "checkCircle")}<span>${escapeHtml(message)}</span>`;
    toastRegion.replaceChildren(toast);
    window.clearTimeout(toastTimeout);
    toastTimeout = window.setTimeout(() => {
      toast.remove();
    }, 3500);
  }

  function money(value) {
    const amount = Number(value);
    return new Intl.NumberFormat("en-US", {
      style: "currency",
      currency: "USD",
      maximumFractionDigits: 2,
    }).format(Number.isFinite(amount) ? amount : 0);
  }

  function formatDate(value, short = false) {
    const date = new Date(value);
    if (Number.isNaN(date.getTime())) return "—";
    return new Intl.DateTimeFormat("en-US", {
      month: "short",
      day: "numeric",
      ...(short ? {} : { year: "numeric" }),
    }).format(date);
  }

  function greeting() {
    const hour = new Date().getHours();
    if (hour < 12) return "Good morning";
    if (hour < 17) return "Good afternoon";
    return "Good evening";
  }

  function sum(items, field) {
    return items.reduce((total, item) => total + (Number(item[field]) || 0), 0);
  }

  function totalRevenue() {
    return sum(state.sales, "total");
  }

  function totalExpenses() {
    return sum(state.expenses, "amount");
  }

  function outstandingTotal() {
    return sum(state.sales.filter((sale) => sale.status === "Due"), "total");
  }

  function unreadCount() {
    return state.notifications.filter((item) => item.read !== true).length;
  }

  function pageTitle(id) {
    const item = navigation.find((entry) => entry.id === id);
    return item ? item.label : "Overview";
  }

  function brandMarkup() {
    return `<div class="brand"><span class="brand-mark">${icon("sparkles")}</span><span>business buddy</span></div>`;
  }

  function themeToggleMarkup() {
    const nextTheme = state.theme === "dark" ? "light" : "dark";
    return `<button class="icon-button" type="button" data-action="theme" title="Switch to ${nextTheme} theme" aria-label="Switch to ${nextTheme} theme">${icon(state.theme === "dark" ? "sun" : "moon")}</button>`;
  }

  function navigationMarkup(mobile = false) {
    if (mobile) {
      const mobilePages = [
        { id: "dashboard", label: "Home", icon: "dashboard" },
        { id: "products", label: "Products", icon: "products" },
        { id: "sales", label: "Sales", icon: "sales" },
      ];
      return `
        <nav class="mobile-nav" aria-label="Primary navigation">
          ${mobilePages.map((item) => `
            <button class="mobile-nav-button${currentPage === item.id ? " active" : ""}" type="button" data-page="${item.id}">
              ${icon(item.icon)}<span>${item.label}</span>
            </button>`).join("")}
          <button class="mobile-nav-button" type="button" data-action="menu">
            ${icon("menu")}<span>More</span>
          </button>
        </nav>`;
    }
    return `
      <nav class="nav-list" aria-label="Workspace">
        ${navigation.map((item) => {
          const count = item.id === "notifications" ? unreadCount() : item.id === "debts"
            ? state.sales.filter((sale) => sale.status === "Due").length
            : 0;
          return `
            <button class="nav-link${currentPage === item.id ? " active" : ""}" type="button" data-page="${item.id}" ${currentPage === item.id ? 'aria-current="page"' : ""}>
              ${icon(item.icon)}<span class="nav-label">${item.label}</span>
              ${count > 0 ? `<span class="nav-count">${count}</span>` : ""}
            </button>`;
        }).join("")}
      </nav>`;
  }

  function renderShell() {
    const title = pageTitle(currentPage);
    const subline = currentPage === "dashboard"
      ? "Here’s what’s happening with your business."
      : `Keep your ${title.toLowerCase()} organized and up to date.`;
    return `
      <div class="app-shell${menuOpen ? " menu-open" : ""}${state.theme === "dark" ? " theme-dark" : ""}">
        <aside class="sidebar">
          ${brandMarkup()}
          <p class="nav-caption">WORKSPACE</p>
          ${navigationMarkup()}
          <div class="sidebar-spacer"></div>
          <div class="storage-note">
            ${icon("lock")}
            <div><strong>Your data stays yours</strong><span>Saved privately on this device. Works offline.</span></div>
          </div>
          <button class="nav-link signout-link" type="button" data-action="signout">
            ${icon("logout")}<span class="nav-label">Sign out</span>
          </button>
        </aside>
        <button class="mobile-overlay" type="button" data-action="close-menu" aria-label="Close navigation menu"></button>
        <div class="main-area">
          <header class="topbar">
            <div class="topbar-left">
              <button class="icon-button menu-toggle" type="button" data-action="menu" aria-label="Open menu">${icon("menu")}</button>
              <div>
                <h1>${escapeHtml(title)}</h1>
                <p class="topbar-subtitle">${escapeHtml(subline)}</p>
              </div>
            </div>
            <div class="topbar-actions">
              <button class="button" type="button" data-action="add" data-record-type="sale" title="Record a sale">
                ${icon("plus")}<span>New sale</span>
              </button>
              ${themeToggleMarkup()}
              <button class="icon-button" type="button" data-page="notifications" aria-label="Notifications">
                ${icon("bell")}${unreadCount() > 0 ? '<span class="notification-dot"></span>' : ""}
              </button>
              <div class="profile">
                <div class="profile-avatar" aria-hidden="true">BB</div>
                <div class="profile-copy"><strong>My business</strong><span>Owner account</span></div>
              </div>
            </div>
          </header>
          <main class="page-wrap">${renderPage()}</main>
        </div>
        ${navigationMarkup(true)}
      </div>`;
  }

  function renderLogin() {
    return `
      <main class="login-page${state.theme === "dark" ? " theme-dark" : ""}">
        <section class="login-art">
          <div class="login-brand"><span class="brand-mark">${icon("sparkles")}</span>business buddy</div>
          <div class="login-copy">
            <h1>Your whole business.<br />A little more in sync.</h1>
            <p>Sales, stock, customers and cash flow — all in one calm, clear place, wherever work takes you.</p>
            <div class="login-chips">
              <span class="login-chip">${icon("products")}Know your stock</span>
              <span class="login-chip">${icon("reports")}See your progress</span>
              <span class="login-chip">${icon("wifi")}Works offline</span>
            </div>
          </div>
          <div class="login-footer">Made for the people building something.</div>
        </section>
        <section class="login-form-area">
          <form class="login-form" data-form="login">
            <div class="login-form-top">${brandMarkup()}${themeToggleMarkup()}</div>
            <h2>Welcome back</h2>
            <p class="login-subtitle">Sign in to pick up where you left off.</p>
            <div class="form-field">
              <label for="login-email">Email address</label>
              <input class="form-control" id="login-email" name="email" type="email" autocomplete="username" value="hello@businessbuddy.app" required />
            </div>
            <div class="form-field">
              <label for="login-password">Password</label>
              <input class="form-control" id="login-password" name="password" type="password" autocomplete="current-password" value="buddy123" required />
            </div>
            <p class="form-error" id="login-error" role="alert"></p>
            <button class="button login-submit" type="submit">Sign in <span aria-hidden="true">→</span></button>
            <div class="demo-box"><strong>Demo account</strong>hello@businessbuddy.app&nbsp; · &nbsp;buddy123</div>
            <p class="local-copy">Your workspace is stored on this device. No account or internet required.</p>
          </form>
        </section>
      </main>`;
  }

  function renderPage() {
    switch (currentPage) {
      case "products":
        return renderRecords("products");
      case "sales":
        return renderRecords("sales");
      case "expenses":
        return renderRecords("expenses");
      case "customers":
        return renderRecords("customers");
      case "debts":
        return renderRecords("debts");
      case "reports":
        return renderReports();
      case "notifications":
        return renderNotifications();
      default:
        return renderDashboard();
    }
  }

  function pageHeading(title, description, action = "") {
    return `
      <div class="page-heading">
        <div><h2>${escapeHtml(title)}</h2><p>${escapeHtml(description)}</p></div>
        ${action}
      </div>`;
  }

  function metricCard(title, value, detail, iconName, color) {
    return `
      <article class="metric-card">
        <div class="metric-top">
          <span class="metric-label">${escapeHtml(title)}</span>
          <span class="metric-icon ${color || ""}">${icon(iconName)}</span>
        </div>
        <div class="metric-value">${escapeHtml(value)}</div>
        <div class="metric-detail">${escapeHtml(detail)}</div>
      </article>`;
  }

  function sortedSales() {
    return [...state.sales].sort((a, b) => new Date(b.date).getTime() - new Date(a.date).getTime());
  }

  function getWeeklySales() {
    const days = [];
    const today = new Date();
    today.setHours(12, 0, 0, 0);
    for (let offset = 6; offset >= 0; offset -= 1) {
      const date = new Date(today);
      date.setDate(today.getDate() - offset);
      const key = localDateString(date);
      const amount = state.sales.reduce((total, sale) => {
        const saleDate = new Date(sale.date);
        return !Number.isNaN(saleDate.getTime()) && localDateString(saleDate) === key
          ? total + (Number(sale.total) || 0)
          : total;
      }, 0);
      days.push({
        label: new Intl.DateTimeFormat("en-US", { weekday: "short" }).format(date),
        amount,
      });
    }
    return days;
  }

  function renderChart() {
    const days = getWeeklySales();
    const maxAmount = Math.max(...days.map((day) => day.amount), 1);
    return `
      <div class="chart" role="img" aria-label="Sales totals for the last seven days">
        ${days.map((day) => {
          const height = Math.max(4, Math.round((day.amount / maxAmount) * 100));
          return `
            <div class="chart-column">
              <span class="chart-amount">${day.amount > 0 ? escapeHtml(money(day.amount)) : "&nbsp;"}</span>
              <div class="chart-track"><div class="chart-bar" style="height:${height}%"></div></div>
              <span class="chart-day">${escapeHtml(day.label)}</span>
            </div>`;
        }).join("")}
      </div>`;
  }

  function renderStatus(status) {
    return `<span class="status-pill${status === "Due" ? " due" : ""}">${escapeHtml(status)}</span>`;
  }

  function renderRecentSales() {
    const sales = sortedSales().slice(0, 5);
    if (sales.length === 0) return emptyState("No sales yet", "Record your first sale to see activity here.", "sales");
    return `
      <div class="recent-table-wrap">
        <table class="recent-table">
          <thead><tr><th>ITEM</th><th>CUSTOMER</th><th>DATE</th><th>AMOUNT</th><th>STATUS</th></tr></thead>
          <tbody>${sales.map((sale) => `
            <tr>
              <td><span class="table-primary">${escapeHtml(sale.product || "Product removed")}</span><span class="table-secondary">Qty ${Number(sale.quantity) || 1}</span></td>
              <td>${escapeHtml(sale.customer || "Walk-in customer")}</td>
              <td>${escapeHtml(formatDate(sale.date, true))}</td>
              <td><span class="table-primary">${escapeHtml(money(sale.total))}</span></td>
              <td>${renderStatus(sale.status)}</td>
            </tr>`).join("")}</tbody>
        </table>
      </div>`;
  }

  function renderStockCheck() {
    const products = [...state.products]
      .sort((a, b) => (Number(a.stock) || 0) - (Number(b.stock) || 0))
      .slice(0, 5);
    const lowCount = state.products.filter((item) => Number(item.stock) <= 5).length;
    return `
      <section class="panel">
        <div class="panel-header">
          <div><h3 class="panel-title">Stock check</h3><p class="panel-subtitle">${lowCount} product${lowCount === 1 ? "" : "s"} running low</p></div>
          <button class="button button-quiet" type="button" data-page="products" aria-label="View all products">View all ${icon("arrowRight")}</button>
        </div>
        ${products.length ? `<div class="stock-list">${products.map((product) => {
          const low = Number(product.stock) <= 5;
          return `
            <div class="stock-item">
              <span class="mini-icon${low ? " low" : ""}">${icon("package")}</span>
              <div class="stock-copy"><strong>${escapeHtml(product.name)}</strong><span>${escapeHtml(product.category || "Uncategorized")}</span></div>
              <span class="stock-count${low ? " low" : ""}">${Number(product.stock) || 0} left</span>
            </div>`;
        }).join("")}</div>` : emptyState("No products yet", "Add products to start tracking stock.", "products")}
      </section>`;
  }

  function renderDashboard() {
    const profit = totalRevenue() - totalExpenses();
    const unpaid = state.sales.filter((sale) => sale.status === "Due").length;
    const recent = sortedSales().slice(0, 5);
    return `
      <section class="hero">
        <div class="hero-content">
          <div class="hero-eyebrow">${icon("spark")}YOUR BUSINESS, AT A GLANCE</div>
          <h2>${greeting()}, business builder.</h2>
          <p>Your business is moving forward. Take a quick look at what’s happening and keep the good work going.</p>
        </div>
        <div class="hero-action"><button class="button" type="button" data-action="add" data-record-type="sale">${icon("plus")}Record a sale</button></div>
      </section>
      <section class="metric-grid" aria-label="Business summary">
        ${metricCard("Total sales", money(totalRevenue()), `${state.sales.length} recorded`, "sales", "")}
        ${metricCard("Expenses", money(totalExpenses()), `${state.expenses.length} entries`, "expenses", "purple")}
        ${metricCard("Net balance", money(profit), "Sales less expenses", "wallet", "green")}
        ${metricCard("Outstanding", money(outstandingTotal()), `${unpaid} unpaid sale${unpaid === 1 ? "" : "s"}`, "clock", "amber")}
      </section>
      <div class="content-grid">
        <section class="panel">
          <div class="panel-header">
            <div><h3 class="panel-title">Sales overview</h3><p class="panel-subtitle">Your sales over the last 7 days</p></div>
            <button class="button button-quiet" type="button" data-page="reports">View reports ${icon("arrowRight")}</button>
          </div>
          ${renderChart()}
        </section>
        ${renderStockCheck()}
      </div>
      <section class="panel">
        <div class="panel-header">
          <div><h3 class="panel-title">Recent sales</h3><p class="panel-subtitle">The latest activity in your business</p></div>
          <button class="button button-quiet" type="button" data-page="sales">All sales ${icon("arrowRight")}</button>
        </div>
        ${recent.length ? renderRecentSales() : emptyState("No sales yet", "Your recent sales will show up here.", "sales")}
      </section>
      <p class="local-copy">All your business data stays right here on this device.</p>`;
  }

  function emptyState(title, message, page = "") {
    return `
      <div class="empty-state">
        <span class="empty-icon">${icon("package")}</span>
        <h3>${escapeHtml(title)}</h3>
        <p>${escapeHtml(message)}</p>
        ${page ? `<button class="button button-secondary" type="button" style="margin-top:15px" data-page="${escapeHtml(page)}">Go to ${escapeHtml(pageTitle(page).toLowerCase())}</button>` : ""}
      </div>`;
  }

  function getRecords(type) {
    if (type === "debts") return state.sales.filter((sale) => sale.status === "Due");
    if (type === "products") return state.products;
    if (type === "sales") return sortedSales();
    if (type === "expenses") return [...state.expenses].sort((a, b) => new Date(b.date) - new Date(a.date));
    if (type === "customers") return state.customers;
    return [];
  }

  function recordCells(type, item) {
    if (type === "products") {
      const stock = Number(item.stock) || 0;
      return [
        `<span class="table-primary">${escapeHtml(item.name)}</span><span class="table-secondary">${escapeHtml(item.category || "Uncategorized")}</span>`,
        escapeHtml(item.category || "—"),
        escapeHtml(money(item.price)),
        `<span class="status-pill${stock <= 3 ? " low" : stock <= 5 ? " due" : ""}">${stock} in stock</span>`,
      ];
    }
    if (type === "sales") {
      return [
        `<span class="table-primary">${escapeHtml(item.product || "Product removed")}</span><span class="table-secondary">Qty ${Number(item.quantity) || 1}</span>`,
        escapeHtml(item.customer || "Walk-in customer"),
        escapeHtml(formatDate(item.date)),
        `<span class="table-primary">${escapeHtml(money(item.total))}</span>`,
        renderStatus(item.status),
      ];
    }
    if (type === "expenses") {
      return [
        `<span class="table-primary">${escapeHtml(item.title)}</span>`,
        escapeHtml(item.category || "—"),
        escapeHtml(formatDate(item.date)),
        `<span class="table-primary">${escapeHtml(money(item.amount))}</span>`,
      ];
    }
    if (type === "customers") {
      const customerSales = state.sales.filter((sale) => sale.customerId === item.id);
      return [
        `<span class="table-primary">${escapeHtml(item.name)}</span>`,
        escapeHtml(item.phone || "—"),
        escapeHtml(item.email || "—"),
        String(customerSales.length),
        escapeHtml(money(sum(customerSales, "total"))),
      ];
    }
    return [
      `<span class="table-primary">${escapeHtml(item.customer || "Walk-in customer")}</span>`,
      escapeHtml(item.product || "Product removed"),
      escapeHtml(formatDate(item.date)),
      `<span class="table-primary">${escapeHtml(money(item.total))}</span>`,
      renderStatus("Due"),
    ];
  }

  function plainRecordValues(type, item) {
    if (type === "products") return [item.name, item.category, money(item.price), `${item.stock} in stock`];
    if (type === "sales") return [item.product, item.customer, formatDate(item.date), money(item.total), item.status];
    if (type === "expenses") return [item.title, item.category, formatDate(item.date), money(item.amount)];
    if (type === "customers") {
      const customerSales = state.sales.filter((sale) => sale.customerId === item.id);
      return [item.name, item.phone, item.email, String(customerSales.length), money(sum(customerSales, "total"))];
    }
    return [item.customer, item.product, formatDate(item.date), money(item.total), "Due"];
  }

  function recordActions(type, item) {
    if (type === "debts") {
      return `<button class="button button-quiet" type="button" data-action="mark-paid" data-id="${escapeHtml(item.id)}" aria-label="Mark ${escapeHtml(item.customer || "sale")} paid">${icon("check")}Mark paid</button>`;
    }
    let actions = "";
    if (type !== "sales") {
      actions += `<button class="action-icon" type="button" data-action="edit" data-record-type="${type}" data-id="${escapeHtml(item.id)}" aria-label="Edit ${escapeHtml(item.name || item.title || "record")}" title="Edit">${icon("edit")}</button>`;
    }
    actions += `<button class="action-icon danger" type="button" data-action="delete" data-record-type="${type}" data-id="${escapeHtml(item.id)}" aria-label="Delete ${escapeHtml(item.name || item.title || "record")}" title="Delete">${icon("trash")}</button>`;
    return `<div class="table-actions">${actions}</div>`;
  }

  function recordData(type) {
    if (type === "products") return { title: "Products", description: "Keep an eye on what you have in stock.", addLabel: "Add product", columns: ["Product", "Category", "Price", "In stock"] };
    if (type === "sales") return { title: "Sales", description: "Every sale, all in one place.", addLabel: "New sale", columns: ["Item", "Customer", "Date", "Amount", "Status"] };
    if (type === "expenses") return { title: "Expenses", description: "Track what it costs to keep things moving.", addLabel: "Add expense", columns: ["Expense", "Category", "Date", "Amount"] };
    if (type === "customers") return { title: "Customers", description: "Get to know the people behind every order.", addLabel: "Add customer", columns: ["Customer", "Phone", "Email", "Sales", "Lifetime spend"] };
    return { title: "Debts", description: "Follow up on unpaid sales and record payments.", addLabel: "", columns: ["Customer", "Item", "Date", "Balance", "Status"] };
  }

  function renderRecords(type) {
    const config = recordData(type);
    const records = getRecords(type);
    const addButton = config.addLabel
      ? `<button class="button" type="button" data-action="add" data-record-type="${type}">${icon("plus")}${escapeHtml(config.addLabel)}</button>`
      : "";
    if (records.length === 0) {
      return `${pageHeading(config.title, config.description, addButton)}
        ${emptyState(type === "debts" ? "You’re all caught up" : `No ${config.title.toLowerCase()} yet`,
          type === "debts" ? "There are no unpaid sales to follow up on." : `Add your first ${type === "sales" ? "sale" : type.slice(0, -1)} to get started.`)}`;
    }
    const rows = records.map((item) => {
      const cells = recordCells(type, item);
      const search = plainRecordValues(type, item).join(" ").toLowerCase();
      const actionCell = type === "debts" ? recordActions(type, item) : recordActions(type, item);
      return `
        <tr class="filterable-record" data-search="${escapeHtml(search)}">
          ${cells.map((cell) => `<td>${cell}</td>`).join("")}
          <td>${actionCell}</td>
        </tr>`;
    }).join("");
    const cards = records.map((item) => {
      const values = plainRecordValues(type, item);
      const search = values.join(" ").toLowerCase();
      const fields = type === "products"
        ? [["Category", values[1]], ["Price", values[2]], ["Stock", values[3]]]
        : type === "sales"
          ? [["Customer", values[1]], ["Date", values[2]], ["Amount", values[3]], ["Payment", values[4]]]
          : type === "expenses"
            ? [["Category", values[1]], ["Date", values[2]], ["Amount", values[3]]]
            : type === "customers"
              ? [["Phone", values[1]], ["Email", values[2]], ["Sales", String(state.sales.filter((sale) => sale.customerId === item.id).length)], ["Lifetime spend", values[4]]]
              : [["Item", values[1]], ["Date", values[2]], ["Balance", values[3]]];
      const title = type === "expenses" ? item.title : type === "customers" ? item.name : type === "debts" ? item.customer || "Walk-in customer" : type === "sales" ? item.product : item.name;
      return `
        <article class="record-card filterable-record" data-search="${escapeHtml(search)}">
          <div class="record-card-top">
            <div class="record-card-title">${escapeHtml(title || "—")}</div>
            ${type === "sales" ? renderStatus(item.status) : type === "debts" ? renderStatus("Due") : ""}
          </div>
          <div class="record-card-grid">${fields.map(([label, value]) => `
            <div class="record-field"><span>${escapeHtml(label)}</span><strong>${escapeHtml(value)}</strong></div>`).join("")}</div>
          <div class="record-card-actions">${recordActions(type, item)}</div>
        </article>`;
    }).join("");
    return `
      ${pageHeading(config.title, config.description, addButton)}
      <div class="records-toolbar">
        <label class="search-wrap">
          ${icon("search")}<input class="search-input" id="record-search" type="search" placeholder="Search ${escapeHtml(config.title.toLowerCase())}..." autocomplete="off" aria-label="Search ${escapeHtml(config.title.toLowerCase())}" />
        </label>
        <span class="metric-detail">${records.length} ${records.length === 1 ? "record" : "records"}</span>
      </div>
      <div class="table-shell">
        <table class="data-table">
          <thead><tr>${config.columns.map((column) => `<th>${escapeHtml(column)}</th>`).join("")}<th>Actions</th></tr></thead>
          <tbody>${rows}</tbody>
        </table>
      </div>
      <div class="record-cards">${cards}</div>
      <div class="search-empty empty-state" hidden><span class="empty-icon">${icon("search")}</span><h3>No matching records</h3><p>Try a different search.</p></div>`;
  }

  function renderReports() {
    const revenue = totalRevenue();
    const expenses = totalExpenses();
    const net = revenue - expenses;
    const scale = Math.max(revenue, expenses, Math.abs(net), 1);
    const bestSellers = new Map();
    for (const sale of state.sales) {
      const name = sale.product || "Product removed";
      bestSellers.set(name, (bestSellers.get(name) || 0) + (Number(sale.quantity) || 1));
    }
    const leaders = [...bestSellers.entries()].sort((a, b) => b[1] - a[1]).slice(0, 6);
    const units = state.products.reduce((total, product) => total + (Number(product.stock) || 0), 0);
    return `
      ${pageHeading("Reports", "A clear picture of how your business is doing.", `<button class="button button-secondary" type="button" data-action="export">${icon("download")}Export CSV</button>`)}
      <section class="report-grid">
        ${metricCard("Total revenue", money(revenue), `${state.sales.length} sales`, "sales", "")}
        ${metricCard("Total expenses", money(expenses), `${state.expenses.length} expenses`, "expenses", "purple")}
        ${metricCard("Net balance", money(net), "Revenue minus expenses", "wallet", "green")}
      </section>
      <div class="report-layout">
        <section class="panel">
          <div class="panel-header"><div><h3 class="panel-title">Revenue & expenses</h3><p class="panel-subtitle">All recorded activity</p></div></div>
          <div class="report-bar-list">
            ${reportBar("Revenue", revenue, scale, "")}
            ${reportBar("Expenses", expenses, scale, "expense")}
            ${reportBar("Net balance", Math.abs(net), scale, "profit")}
          </div>
        </section>
        <section class="panel">
          <div class="panel-header"><div><h3 class="panel-title">Best sellers</h3><p class="panel-subtitle">Units sold by product</p></div></div>
          ${leaders.length ? leaders.map(([name, count], index) => `
            <div class="leader-row">
              <span class="mini-icon${index === 0 ? "" : " low"}" style="width:29px;height:29px">${icon(index === 0 ? "star" : "package")}</span>
              <span class="leader-name">${escapeHtml(name)}</span>
              <span class="leader-value">${count} sold</span>
            </div>`).join("") : `<p class="panel-subtitle">Record sales to see your best sellers.</p>`}
        </section>
      </div>
      <section class="panel">
        <div class="panel-header"><div><h3 class="panel-title">Business snapshot</h3><p class="panel-subtitle">Current workspace totals</p></div></div>
        <div class="snapshot-grid">
          <div class="snapshot-item"><span>Products</span><strong>${state.products.length}</strong></div>
          <div class="snapshot-item"><span>Customers</span><strong>${state.customers.length}</strong></div>
          <div class="snapshot-item"><span>Units in stock</span><strong>${units}</strong></div>
          <div class="snapshot-item"><span>Outstanding</span><strong>${escapeHtml(money(outstandingTotal()))}</strong></div>
        </div>
      </section>
      <p class="local-copy">Report totals include all records saved on this device.</p>`;
  }

  function reportBar(label, value, max, extraClass) {
    const percent = Math.max(0, Math.min(100, (value / max) * 100));
    return `
      <div>
        <div class="report-bar-head"><span>${escapeHtml(label)}</span><strong>${escapeHtml(money(value))}</strong></div>
        <div class="progress-track"><div class="progress-value ${extraClass}" style="width:${percent}%"></div></div>
      </div>`;
  }

  function renderNotifications() {
    const items = [...state.notifications].sort((a, b) => new Date(b.date) - new Date(a.date));
    return `
      <div class="page-heading">
        <div><h2>Notifications</h2><p>Helpful updates about your workspace.</p></div>
        <div class="notification-tools">
          ${items.length && unreadCount() ? `<button class="button button-secondary" type="button" data-action="read-all">${icon("check")}Mark all read</button>` : ""}
          ${items.length ? `<button class="button button-secondary button-danger" type="button" data-action="clear-notifications">${icon("trash")}Clear</button>` : ""}
        </div>
      </div>
      ${items.length ? `<div class="notification-list">${items.map((item) => `
        <button class="notification-card${item.read ? "" : " unread"}" type="button" data-action="read-notification" data-id="${escapeHtml(item.id)}">
          <span class="mini-icon">${icon(item.title.toLowerCase().includes("stock") ? "products" : "bell")}</span>
          <span class="notification-copy">
            <span class="notification-title-row"><span class="notification-title">${escapeHtml(item.title)}</span>${item.read ? "" : '<span class="unread-dot"></span>'}</span>
            <p>${escapeHtml(item.body)}</p>
            <span class="notification-date">${escapeHtml(formatDate(item.date))}</span>
          </span>
        </button>`).join("")}</div>` : emptyState("All quiet here", "New updates will appear here.")}`;
  }

  function render() {
    if (!state || !app) return;
    menuOpen = false;
    app.innerHTML = state.signedIn ? renderShell() : renderLogin();
  }

  function formField(label, key, value = "", options = {}) {
    const {
      type = "text",
      required = true,
      min,
      step,
      placeholder = "",
      full = false,
      help = "",
      autocomplete = "",
      choices,
    } = options;
    const control = choices
      ? `<select class="form-control" id="field-${escapeHtml(key)}" name="${escapeHtml(key)}" ${required ? "required" : ""}>
          ${choices.map((choice) => `<option value="${escapeHtml(choice.value)}" ${String(value) === String(choice.value) ? "selected" : ""} ${choice.disabled ? "disabled" : ""}>${escapeHtml(choice.label)}</option>`).join("")}
        </select>`
      : `<input class="form-control" id="field-${escapeHtml(key)}" name="${escapeHtml(key)}" type="${escapeHtml(type)}" value="${escapeHtml(value)}" placeholder="${escapeHtml(placeholder)}" ${required ? "required" : ""} ${min !== undefined ? `min="${escapeHtml(min)}"` : ""} ${step ? `step="${escapeHtml(step)}"` : ""} ${autocomplete ? `autocomplete="${escapeHtml(autocomplete)}"` : ""} />`;
    return `
      <div class="form-field${full ? " full" : ""}">
        <label for="field-${escapeHtml(key)}">${escapeHtml(label)}</label>
        ${control}
        ${help ? `<p class="form-help">${escapeHtml(help)}</p>` : ""}
      </div>`;
  }

  function openModal(type, id = "") {
    if (type === "sale" && !state.products.some((product) => Number(product.stock) > 0)) {
      showToast("Add a product with stock before recording a sale.", true);
      return;
    }
    const collection = type === "product" ? state.products
      : type === "expense" ? state.expenses
        : type === "customer" ? state.customers : [];
    const record = id ? collection.find((item) => item.id === id) : null;
    if (id && !record) {
      showToast("That record could not be found. Refresh and try again.", true);
      return;
    }
    const editing = Boolean(record);
    const title = type === "product" ? `${editing ? "Edit" : "Add"} product`
      : type === "expense" ? `${editing ? "Edit" : "Add"} expense`
        : type === "customer" ? `${editing ? "Edit" : "Add"} customer`
          : "Record a sale";
    let fields = "";
    if (type === "product") {
      fields = `
        ${formField("Product name", "name", record?.name || "", { full: true, placeholder: "Enter a product name" })}
        ${formField("Category", "category", record?.category || "", { placeholder: "Enter a category" })}
        ${formField("Price", "price", editing ? record.price : "", { type: "number", min: "0", step: "0.01", placeholder: "0.00" })}
        ${formField("Quantity in stock", "stock", editing ? record.stock : "", { type: "number", min: "0", step: "1", placeholder: "0" })}`;
    } else if (type === "expense") {
      fields = `
        ${formField("Expense name", "title", record?.title || "", { full: true, placeholder: "Enter an expense name" })}
        ${formField("Category", "category", record?.category || "", { placeholder: "Enter a category" })}
        ${formField("Amount", "amount", editing ? record.amount : "", { type: "number", min: "0", step: "0.01", placeholder: "0.00" })}`;
    } else if (type === "customer") {
      fields = `
        ${formField("Full name", "name", record?.name || "", { full: true, placeholder: "e.g. Alex Morgan" })}
        ${formField("Phone number", "phone", record?.phone || "", { type: "tel", required: false, placeholder: "+1 555 000 0000", autocomplete: "tel" })}
        ${formField("Email address", "email", record?.email || "", { type: "email", required: false, placeholder: "alex@example.com", autocomplete: "email" })}`;
    } else {
      const availableProducts = state.products.filter((product) => Number(product.stock) > 0);
      const productChoices = availableProducts.map((product) => ({
        value: product.id,
        label: `${product.name} · ${money(product.price)} · ${product.stock} in stock`,
      }));
      const customerChoices = [
        { value: "", label: "Walk-in customer" },
        ...state.customers.map((customer) => ({ value: customer.id, label: customer.name })),
      ];
      fields = `
        ${formField("Product", "productId", productChoices[0]?.value || "", { full: true, choices: productChoices })}
        ${formField("Customer", "customerId", "", { full: true, required: false, choices: customerChoices })}
        ${formField("Quantity", "quantity", "1", { type: "number", min: "1", step: "1", help: "The available stock is shown with each product." })}
        ${formField("Payment status", "status", "Paid", { choices: [{ value: "Paid", label: "Paid" }, { value: "Due", label: "Unpaid · add to debts" }] })}`;
    }
    app.insertAdjacentHTML("beforeend", `
      <div class="modal-backdrop" data-action="backdrop-close">
        <section class="modal" role="dialog" aria-modal="true" aria-labelledby="modal-title">
          <div class="modal-head">
            <div><h2 id="modal-title">${escapeHtml(title)}</h2><p>${type === "sale" ? "Stock and reports update automatically." : "Your changes are saved on this device."}</p></div>
            <button class="icon-button modal-close" type="button" data-action="close-modal" aria-label="Close">${icon("close")}</button>
          </div>
          <form class="modal-form" data-form="record" data-record-type="${escapeHtml(type)}" data-id="${escapeHtml(id)}">
            <div class="form-grid">${fields}</div>
            <p class="form-error" role="alert"></p>
            <div class="modal-footer">
              <button class="button button-secondary" type="button" data-action="close-modal">Cancel</button>
              <button class="button" type="submit">${editing ? "Save changes" : type === "sale" ? "Save sale" : `Save ${type}`}</button>
            </div>
          </form>
        </section>
      </div>`);
    const firstField = app.querySelector(".modal input, .modal select");
    if (firstField) firstField.focus({ preventScroll: true });
  }

  function closeModal() {
    app.querySelector(".modal-backdrop")?.remove();
  }

  function saveRecord(form) {
    const type = form.dataset.recordType;
    const id = form.dataset.id;
    const data = Object.fromEntries(new FormData(form).entries());
    const errorBox = form.querySelector(".form-error");
    const fail = (message) => {
      errorBox.textContent = message;
      errorBox.classList.add("show");
      return false;
    };
    errorBox.textContent = "";
    errorBox.classList.remove("show");

    if (type === "product") {
      const price = Number(data.price);
      const stock = Number(data.stock);
      if (!Number.isFinite(price) || price < 0 || !Number.isInteger(stock) || stock < 0) {
        return fail("Enter a valid, non-negative price and whole-number stock quantity.");
      }
      const record = {
        name: data.name.trim(),
        category: data.category.trim(),
        price,
        stock,
      };
      if (id) Object.assign(state.products.find((item) => item.id === id), record);
      else state.products.unshift({ id: makeId("product"), ...record });
    } else if (type === "expense") {
      const amount = Number(data.amount);
      if (!Number.isFinite(amount) || amount < 0) return fail("Enter a valid, non-negative expense amount.");
      const record = { title: data.title.trim(), category: data.category.trim(), amount };
      if (id) Object.assign(state.expenses.find((item) => item.id === id), record);
      else state.expenses.unshift({ id: makeId("expense"), date: new Date().toISOString(), ...record });
    } else if (type === "customer") {
      const record = { name: data.name.trim(), phone: data.phone.trim(), email: data.email.trim() };
      if (id) Object.assign(state.customers.find((item) => item.id === id), record);
      else state.customers.unshift({ id: makeId("customer"), ...record });
    } else if (type === "sale") {
      const product = state.products.find((item) => item.id === data.productId);
      const quantity = Number(data.quantity);
      if (!product) return fail("Choose a product that is still in your inventory.");
      if (!Number.isInteger(quantity) || quantity < 1) return fail("Enter a whole-number quantity of at least one.");
      if (quantity > Number(product.stock)) {
        return fail(`Only ${Number(product.stock)} ${Number(product.stock) === 1 ? "unit is" : "units are"} available for ${product.name}.`);
      }
      const customer = state.customers.find((item) => item.id === data.customerId);
      product.stock = Number(product.stock) - quantity;
      const sale = {
        id: makeId("sale"),
        productId: product.id,
        product: product.name,
        customerId: customer?.id || "",
        customer: customer?.name || "Walk-in customer",
        quantity,
        total: Number(product.price) * quantity,
        status: data.status === "Due" ? "Due" : "Paid",
        date: new Date().toISOString(),
      };
      state.sales.unshift(sale);
      if (Number(product.stock) <= 3) addLowStockNotification(product);
    }

    const saved = persistState();
    closeModal();
    render();
    if (saved) {
      showToast(type === "sale" ? "Sale recorded and stock updated." : `${type[0].toUpperCase()}${type.slice(1)} ${id ? "updated" : "added"}.`);
    }
    return true;
  }

  function addLowStockNotification(product) {
    const existing = state.notifications.find((item) => item.entityId === product.id && item.title === "Stock running low");
    const notification = {
      id: existing?.id || makeId("notification"),
      entityId: product.id,
      title: "Stock running low",
      body: `${product.name} has ${Number(product.stock)} ${Number(product.stock) === 1 ? "unit" : "units"} left.`,
      date: new Date().toISOString(),
      read: false,
    };
    if (existing) Object.assign(existing, notification);
    else state.notifications.unshift(notification);
  }

  function removeRecord(type, id) {
    const map = {
      product: ["products", "product"],
      sale: ["sales", "sale"],
      expense: ["expenses", "expense"],
      customer: ["customers", "customer"],
    };
    const [key, label] = map[type] || [];
    if (!key) return;
    const records = state[key];
    const item = records.find((record) => record.id === id);
    if (!item) {
      showToast("That record could not be found.", true);
      return;
    }
    const confirmMessage = type === "sale"
      ? "Delete this sale? The sold quantity will be returned to stock."
      : type === "product" && state.sales.some((sale) => sale.productId === id)
        ? "Delete this product? Historical sales will stay in your records, but deleting those sales later will not restore this product's stock."
        : `Delete this ${label}? This cannot be undone.`;
    if (!window.confirm(confirmMessage)) return;

    if (type === "sale") {
      const product = state.products.find((entry) => entry.id === item.productId);
      if (product) product.stock = (Number(product.stock) || 0) + (Number(item.quantity) || 1);
    } else if (type === "product") {
      for (const sale of state.sales) {
        if (sale.productId === id) sale.productId = "";
      }
    } else if (type === "customer") {
      for (const sale of state.sales) {
        if (sale.customerId === id) sale.customerId = "";
      }
    }
    state[key] = records.filter((record) => record.id !== id);
    const saved = persistState();
    render();
    if (saved) showToast(`${label[0].toUpperCase()}${label.slice(1)} deleted.`);
  }

  function markSalePaid(id) {
    const sale = state.sales.find((item) => item.id === id && item.status === "Due");
    if (!sale) return;
    sale.status = "Paid";
    const saved = persistState();
    render();
    if (saved) showToast("Payment marked as received.");
  }

  function exportCsv() {
    const columns = [
      ["Products", ["Name", "Category", "Price", "Stock"], state.products.map((item) => [item.name, item.category, item.price, item.stock])],
      ["Sales", ["Product", "Customer", "Date", "Quantity", "Total", "Status"], state.sales.map((item) => [item.product, item.customer, formatDate(item.date), item.quantity, item.total, item.status])],
      ["Expenses", ["Name", "Category", "Date", "Amount"], state.expenses.map((item) => [item.title, item.category, formatDate(item.date), item.amount])],
      ["Customers", ["Name", "Phone", "Email"], state.customers.map((item) => [item.name, item.phone, item.email])],
    ];
    const csvCell = (value) => `"${String(value ?? "").replace(/"/g, '""')}"`;
    const content = columns.map(([title, headers, rows]) => [
      csvCell(title),
      headers.map(csvCell).join(","),
      ...rows.map((row) => row.map(csvCell).join(",")),
      "",
    ].join("\r\n")).join("\r\n");
    try {
      const blob = new Blob(["\uFEFF", content], { type: "text/csv;charset=utf-8" });
      const url = URL.createObjectURL(blob);
      const link = document.createElement("a");
      link.href = url;
      link.download = `business-buddy-${localDateString(new Date())}.csv`;
      document.body.append(link);
      link.click();
      link.remove();
      URL.revokeObjectURL(url);
      showToast("Your business report has been exported.");
    } catch (error) {
      showToast(`Could not export your report: ${error.message}`, true);
    }
  }

  function handleLogin(form) {
    const data = new FormData(form);
    const email = String(data.get("email") || "").trim().toLowerCase();
    const password = String(data.get("password") || "");
    const error = form.querySelector("#login-error");
    if (email !== "hello@businessbuddy.app" || password !== "buddy123") {
      error.textContent = "That email or password did not match the demo account.";
      error.classList.add("show");
      return;
    }
    error.textContent = "";
    error.classList.remove("show");
    state.signedIn = true;
    const saved = persistState();
    currentPage = "dashboard";
    render();
    if (saved) showToast("Welcome back to Business Buddy.");
  }

  app.addEventListener("click", (event) => {
    const button = event.target.closest("[data-action], [data-page]");
    if (!button) return;

    if (button.dataset.page) {
      currentPage = button.dataset.page;
      menuOpen = false;
      render();
      return;
    }

    const action = button.dataset.action;
    if (action === "menu") {
      menuOpen = !menuOpen;
      app.querySelector(".app-shell")?.classList.toggle("menu-open", menuOpen);
    } else if (action === "close-menu") {
      menuOpen = false;
      app.querySelector(".app-shell")?.classList.remove("menu-open");
    } else if (action === "add") {
      const type = button.dataset.recordType;
      openModal(type === "products" ? "product" : type === "expenses" ? "expense" : type === "customers" ? "customer" : type);
    } else if (action === "edit") {
      openModal(button.dataset.recordType.slice(0, -1), button.dataset.id);
    } else if (action === "delete") {
      const type = button.dataset.recordType === "products" ? "product"
        : button.dataset.recordType === "expenses" ? "expense"
          : button.dataset.recordType === "customers" ? "customer" : "sale";
      removeRecord(type, button.dataset.id);
    } else if (action === "mark-paid") {
      markSalePaid(button.dataset.id);
    } else if (action === "signout") {
      state.signedIn = false;
      const saved = persistState();
      currentPage = "dashboard";
      render();
      if (saved) showToast("Signed out.");
    } else if (action === "theme") {
      state.theme = state.theme === "dark" ? "light" : "dark";
      const saved = persistState();
      render();
      if (saved) showToast(`Switched to ${state.theme} theme.`);
    } else if (action === "close-modal") {
      closeModal();
    } else if (action === "backdrop-close" && event.target === button) {
      closeModal();
    } else if (action === "read-notification") {
      const item = state.notifications.find((notification) => notification.id === button.dataset.id);
      if (item && !item.read) {
        item.read = true;
        persistState();
      }
      render();
    } else if (action === "read-all") {
      state.notifications.forEach((item) => { item.read = true; });
      const saved = persistState();
      render();
      if (saved) showToast("All notifications marked as read.");
    } else if (action === "clear-notifications") {
      if (!window.confirm("Clear all notifications? This cannot be undone.")) return;
      state.notifications = [];
      const saved = persistState();
      render();
      if (saved) showToast("Notifications cleared.");
    } else if (action === "export") {
      exportCsv();
    }
  });

  app.addEventListener("submit", (event) => {
    const form = event.target.closest("form[data-form]");
    if (!form) return;
    event.preventDefault();
    if (form.dataset.form === "login") {
      handleLogin(form);
    } else if (form.dataset.form === "record") {
      if (form.reportValidity()) saveRecord(form);
    }
  });

  app.addEventListener("input", (event) => {
    if (event.target.id !== "record-search") return;
    const query = event.target.value.trim().toLowerCase();
    const records = [...app.querySelectorAll(".filterable-record")];
    let visible = 0;
    for (const record of records) {
      const matches = (record.dataset.search || "").includes(query);
      record.hidden = !matches;
      if (matches) visible += 1;
    }
    const empty = app.querySelector(".search-empty");
    if (empty) empty.hidden = visible > 0;
  });

  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape") {
      if (app.querySelector(".modal-backdrop")) closeModal();
      if (menuOpen) {
        menuOpen = false;
        app.querySelector(".app-shell")?.classList.remove("menu-open");
      }
    }
  });

  window.addEventListener("storage", (event) => {
    if (event.key !== STORAGE_KEY || !event.newValue) return;
    try {
      state = normalizeState(JSON.parse(event.newValue));
      render();
      showToast("Workspace updated in another tab.");
    } catch (error) {
      showToast(`Could not sync this tab: ${error.message}`, true);
    }
  });

  try {
    loadState();
    render();
  } catch {
    // The error is already shown in the workspace.
  }
})();

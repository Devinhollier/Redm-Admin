(() => {
  const UI = window.AdminUI;

  // ── Toasts ────────────────────────────────────────────────────
  UI.showToast = function (data) {
    const wrap = UI.dom.toastWrap || document.getElementById("toastWrap");
    if (!wrap) return;

    const el = document.createElement("div");
    el.className = "toast kind-" + (data.kind || "ticket");
    el.innerHTML = `
      <div class="toast-title">${UI.escapeHtml(data.title || "Admin")}</div>
      <div class="toast-body">${UI.escapeHtml(data.body || "")}</div>`;
    wrap.appendChild(el);

    // keep at most 4 on screen
    while (wrap.children.length > 4) wrap.removeChild(wrap.firstChild);

    requestAnimationFrame(() => el.classList.add("show"));

    const life = data.kind === "ticket-new" ? 9000 : 6500;
    setTimeout(() => {
      el.classList.remove("show");
      setTimeout(() => el.remove(), 220);
    }, life);
  };

  UI.bindEvents = function () {
    const { appEl, searchEl, btnClose, btnCloseFooter, btnTickets, tabPlayers, tabTickets, modalRoot } = UI.dom;

    searchEl.addEventListener("input", UI.renderList);

    const doClose = () => UI.postNui("close");
    if (btnClose) btnClose.addEventListener("click", doClose);
    if (btnCloseFooter) btnCloseFooter.addEventListener("click", doClose);

    // Tab / footer switches are purely client-side - the ticket list is kept
    // live by the server's ticketStateCL pushes. The /reports and /tickets
    // slash commands are what open the panel straight into this view.
    const goPlayers = () => UI.setMode("players");
    const goTickets = () => UI.setMode("tickets");

    if (tabPlayers) tabPlayers.addEventListener("click", goPlayers);
    if (tabTickets) tabTickets.addEventListener("click", goTickets);

    if (btnTickets) {
      btnTickets.addEventListener("click", () => {
        if (UI.state.mode === "players") goTickets();
        else goPlayers();
      });
    }

    document.addEventListener("keydown", (e) => {
      if (UI.hasModal && !modalRoot.classList.contains("hidden")) return;
      if (e.key === "Escape") UI.postNui("close");
    });

    window.addEventListener("message", (event) => {
      const msg = event.data;
      if (!msg || !msg.type) return;

      if (msg.type === "openAdminPanel") {
        appEl.classList.toggle("hidden", !msg.visible);

        if (Array.isArray(msg.players)) {
          UI.state.players = msg.players.map(UI.normalizePlayer);
          if (!UI.state.players.some((p) => p.id === UI.state.selectedId)) {
            UI.state.selectedId = null;
          }
        }

        if (msg.visible && (msg.openMode === "tickets" || msg.openMode === "players")) {
          UI.setMode(msg.openMode);
        } else {
          UI.renderList();
          UI.renderDetails();
        }
        UI.renderStaff();
        UI.renderTicketCounts();
      }

      if (msg.type === "setMode" && (msg.mode === "tickets" || msg.mode === "players")) {
        UI.setMode(msg.mode);
      }

      if (msg.type === "setSelectedDetails") {
        const normalized = UI.normalizePlayer(msg.player);
        const idx = UI.state.players.findIndex((p) => p.id === normalized?.id);
        if (idx >= 0) UI.state.players[idx] = normalized;
        else if (normalized?.id) UI.state.players.push(normalized);
        UI.renderList();
        UI.renderDetails();
      }

      if (msg.type === "loadtables") {
        UI.itemTable = Array.isArray(msg.items) ? msg.items.map((x, i) => UI.normalizeTableEntry(x, i + 1)) : [];
        UI.weaponTable = Array.isArray(msg.weapons) ? msg.weapons.map((x, i) => UI.normalizeTableEntry(x, i + 1)) : [];
      }

      if (msg.type === "perms") {
        UI.perms = msg.perms || {};
        UI.accessLevel = msg.accessLevel || "";
        UI.myAdminName = msg.myAdminName || UI.myAdminName;
        UI.renderDetails();
        UI.renderList();
      }

      if (msg.type === "onlineStaff") {
        UI.state.staff = Array.isArray(msg.staff) ? msg.staff : [];
        UI.renderStaff();
      }

      if (msg.type === "ticketCounts") {
        UI.state.ticketCounts = msg.counts || UI.state.ticketCounts;
        UI.renderTicketCounts();
      }

      if (msg.type === "adminToast") {
        UI.showToast(msg.toast || {});
      }

      if (msg.type === "setTickets") {
        UI.state.tickets = Array.isArray(msg.tickets) ? msg.tickets.map(UI.normalizeTicket) : [];
        if (!UI.state.tickets.some((t) => t.id === UI.state.selectedTicketId)) {
          UI.state.selectedTicketId = null;
        }
        UI.renderList();
        UI.renderDetails();
      }

      if (msg.type === "setTicketDetails") {
        const normalized = UI.normalizeTicket(msg.ticket);
        const idx = UI.state.tickets.findIndex((t) => t.id === normalized?.id);
        if (idx >= 0) UI.state.tickets[idx] = normalized;
        else if (normalized?.id) UI.state.tickets.push(normalized);
        UI.renderList();
        UI.renderDetails();
      }
    });
  };
})();

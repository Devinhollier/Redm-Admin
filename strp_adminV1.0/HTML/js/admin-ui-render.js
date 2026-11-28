(() => {
  const UI = window.AdminUI;
  const esc = (s) => UI.escapeHtml(s);

  const RANK_KEY = (name) =>
    String(name || "player").toLowerCase().trim().replace(/\s+/g, "_");

  const fmtMoney = (v) => {
    const n = Number(v);
    if (!Number.isFinite(n)) return "$0";
    return "$" + n.toLocaleString("en-US");
  };

  UI.setMode = function (mode) {
    UI.state.mode = mode;

    if (mode === "players") UI.state.selectedTicketId = null;
    if (mode === "tickets") UI.state.selectedId = null;

    UI.renderHeader();
    UI.renderList();
    UI.renderDetails();
  };

  UI.renderHeader = function () {
    const { searchEl, detailTitleEl, tabPlayers, tabTickets, btnTickets } = UI.dom;
    const isPlayers = UI.state.mode === "players";

    if (tabPlayers) tabPlayers.classList.toggle("active", isPlayers);
    if (tabTickets) tabTickets.classList.toggle("active", !isPlayers);

    if (searchEl) searchEl.placeholder = isPlayers ? "Search players..." : "Search tickets...";
    if (detailTitleEl) detailTitleEl.textContent = isPlayers ? "Player Info" : "Ticket Details";
    if (btnTickets) btnTickets.textContent = isPlayers ? "Tickets" : "Back to Players";
  };

  // ── Online staff ───────────────────────────────────────────────
  UI.renderStaff = function () {
    const { staffListEl, staffCountEl } = UI.dom;
    if (!staffListEl) return;

    const staff = Array.isArray(UI.state.staff) ? UI.state.staff : [];
    if (staffCountEl) staffCountEl.textContent = String(staff.length);

    if (staff.length === 0) {
      staffListEl.innerHTML = `<div class="ap-staff-empty">No staff online.</div>`;
      return;
    }

    staffListEl.innerHTML = staff
      .map((a) => {
        const rank = esc(a.rank || "Admin");
        const name = esc(a.name || "Unknown");
        const on = a.onDuty ? " on" : "";
        const hidden = a.hidden ? `<span class="staff-hidden">Hidden</span>` : "";
        return `
          <div class="staff-row">
            <span class="staff-dot${on}" title="${a.onDuty ? "On duty" : "Off duty"}"></span>
            <span class="staff-rank">${rank}</span>
            <span class="staff-name">${name}</span>
            ${hidden}
          </div>`;
      })
      .join("");
  };

  // ── Ticket counters in the footer ──────────────────────────────
  UI.renderTicketCounts = function () {
    const c = UI.state.ticketCounts || { open: 0, pending: 0, resolvedToday: 0 };
    const { tcOpen, tcPending, tcResolved } = UI.dom;

    if (tcOpen) tcOpen.textContent = String(c.open ?? 0);
    if (tcPending) tcPending.textContent = String(c.pending ?? 0);
    if (tcResolved) tcResolved.textContent = String(c.resolvedToday ?? 0);

    const pendWrap = tcPending && tcPending.parentElement;
    if (pendWrap) pendWrap.classList.toggle("has-pending", (c.pending ?? 0) > 0);
  };

  // ── Left list ──────────────────────────────────────────────────
  UI.renderList = function () {
    const { searchEl, listEl } = UI.dom;
    if (!listEl) return;

    const q = (searchEl?.value || "").toLowerCase().trim();
    listEl.innerHTML = "";

    if (UI.state.mode === "players") {
      const filtered = UI.state.players.filter((p) => {
        const hay = `${p.charName || ""} ${p.discordName || ""} ${p.steamName || ""} ${p.id || ""}`.toLowerCase();
        return !q || hay.includes(q);
      });

      if (filtered.length === 0) {
        listEl.innerHTML = `<div class="pl-list-empty">${q ? "No players match." : "No players online."}</div>`;
        return;
      }

      for (const p of filtered) {
        const row = document.createElement("div");
        row.className = "pl-row rank-" + RANK_KEY(p.adminRoleName) + (p.id === UI.state.selectedId ? " selected" : "");
        row.dataset.id = String(p.id);

        const grade = p.jobGrade != null && p.jobGrade !== "-" && p.jobGrade !== "" ? ` ${esc(p.jobGrade)}` : "";

        row.innerHTML = `
          <div class="pl-id">${esc(p.id)}</div>
          <div class="pl-main">
            <div class="pl-line1">
              <span class="pl-name">${esc(p.charName || "Unknown")}</span>
              <span class="pl-sep">|</span>
              <span class="pl-discord">${esc(p.discordName || p.steamName || "-")}</span>
            </div>
            <div class="pl-line2">
              <span class="pl-job">${esc(p.job || "Unknown")}${grade}</span>
              <span class="pl-money">${fmtMoney(p.money)}</span>
            </div>
          </div>`;

        row.addEventListener("click", () => UI.selectPlayer(p.id));
        listEl.appendChild(row);
      }
      return;
    }

    // Tickets mode
    const filtered = UI.state.tickets.filter((t) => {
      const hay = `${t.id} ${t.title || ""} ${t.authorName || ""} ${t.status || ""}`.toLowerCase();
      return !q || hay.includes(q);
    });

    if (filtered.length === 0) {
      listEl.innerHTML = `<div class="pl-list-empty">${q ? "No tickets match." : "No tickets."}</div>`;
      return;
    }

    for (const t of filtered) {
      const row = document.createElement("div");
      row.className =
        "pl-row ticket-" +
        String(t.status || "pending").toLowerCase() +
        (t.id === UI.state.selectedTicketId ? " selected" : "") +
        (t.claimedBy && t.claimedBy === UI.myAdminName ? " ticket-mine" : "");
      row.dataset.ticketId = String(t.id);

      row.innerHTML = `
        <div class="pl-id">#${esc(t.id)}</div>
        <div class="pl-main">
          <div class="pl-line1"><span class="pl-name">${esc(t.title || "Untitled ticket")}</span></div>
          <div class="pl-line2">
            <span class="pl-job">${esc(t.authorName || "Unknown")}</span>
            <span>${esc(String(t.status || "pending").toUpperCase())}</span>
            <span>${esc(t.createdAt || "")}</span>
          </div>
        </div>`;

      row.addEventListener("click", () => UI.selectTicket(t.id));
      listEl.appendChild(row);
    }
  };

  // ── Right detail pane ──────────────────────────────────────────
  const actBtn = (action, label, cls) => {
    if (!UI.can(action)) return "";
    return `<button class="btn${cls ? " " + cls : ""}" data-action="${action}">${label}</button>`;
  };

  UI.renderDetails = function () {
    const { detailsEl } = UI.dom;
    if (!detailsEl) return;

    if (UI.state.mode === "players") {
      const p = UI.getSelectedPlayer();
      if (!p) {
        detailsEl.innerHTML = `<div class="ap-empty">Select a player on the left.</div>`;
        return;
      }

      const grade = p.jobGrade != null && p.jobGrade !== "" ? ` ${esc(p.jobGrade)}` : "";

      detailsEl.innerHTML = `
        <div class="sec-title">Identity</div>
        <div class="sec-card">
          <div class="kv"><span class="kv-k">Character</span><span class="kv-v">${esc(p.charName)}</span></div>
          <div class="kv"><span class="kv-k">Discord</span><span class="kv-v">${esc(p.discordName || p.steamName || "-")}</span></div>
          <div class="kv"><span class="kv-k">Server ID</span><span class="kv-v">${esc(p.id)}</span></div>
          <div class="kv"><span class="kv-k">Char ID</span><span class="kv-v">${esc(p.charId ?? "-")}</span></div>
          <div class="kv"><span class="kv-k">Job</span><span class="kv-v">${esc(p.job || "Unknown")}${grade}</span></div>
          <div class="kv"><span class="kv-k">Money</span><span class="kv-v money">$${esc(Number(p.money || 0).toLocaleString("en-US"))}</span></div>
          <div class="kv"><span class="kv-k">Group</span><span class="kv-v">${esc(p.group || "user")}</span></div>
          <div class="kv"><span class="kv-k">Admin Role</span><span class="kv-v">${esc(p.adminRoleName || "Player")}</span></div>
          <div class="kv"><span class="kv-k">Account</span><span class="kv-v">${esc(p.steamName || "-")}</span></div>
          <div class="kv"><span class="kv-k">Steam ID</span><span class="kv-v">${esc(p.steamId || "-")}</span></div>
          <div class="kv"><span class="kv-k">Last Login</span><span class="kv-v">${esc(p.LastLogin || "-")}</span></div>
        </div>

        <div class="sec-title">Actions</div>
        <div class="sec-card" style="padding:12px 14px;">
          <div class="act-grid">
            <div class="act-group">Player</div>
            ${actBtn("spectate", "Spectate")}
            ${actBtn("revive", "Revive")}
            ${actBtn("heal", "Heal")}
            ${actBtn("checkstats", "Check Stats")}
            ${actBtn("delete", "Delete Character", "danger")}
            ${actBtn("ck", "Character Kill", "danger")}

            <div class="act-group">Movement</div>
            ${actBtn("sendto", "Send To")}
            ${actBtn("tp", "Teleport")}
            ${actBtn("bring", "Bring")}
            ${actBtn("goto", "Goto")}
            ${actBtn("freeze", "Freeze")}

            <div class="act-group">Inventory</div>
            ${actBtn("giveMoney", "Give Money")}
            ${actBtn("giveWeapons", "Give Weapons")}
            ${actBtn("giveItems", "Give Items")}

            <div class="act-group">Moderation</div>
            ${actBtn("kill", "Kill", "danger")}
            ${actBtn("kick", "Kick", "warn")}
            ${actBtn("warn", "Warn", "warn")}
            ${actBtn("mute", "Mute", "warn")}
            ${actBtn("showWarnings", "Discipline")}
            ${actBtn("ban", "Ban", "danger")}

            <div class="act-group">Self</div>
            ${actBtn("announce", "Announce", "self")}
            ${actBtn("adminalert", "Admin Alert", "self")}
            ${actBtn("reviveme", "Revive Me", "self")}
            ${actBtn("healme", "Heal Me", "self")}
            ${actBtn("god", "God Mode", "self")}
            ${actBtn("noclip", "No Clip", "self")}
          </div>
        </div>`;

      detailsEl.querySelectorAll("button[data-action]").forEach((btn) => {
        btn.addEventListener("click", () => UI.action(btn.dataset.action));
      });
      return;
    }

    // Ticket detail
    const t = UI.getSelectedTicket();
    if (!t) {
      detailsEl.innerHTML = `<div class="ap-empty">Select a ticket on the left.</div>`;
      return;
    }

    const status = String(t.status || "pending").toLowerCase();
    const thread = Array.isArray(t.messages) && t.messages.length
      ? t.messages
          .map((m) => {
            const isAdmin = m.author && t.authorName && m.author !== t.authorName;
            return `
              <div class="ticket-msg${isAdmin ? " is-admin" : ""}">
                <div class="ticket-msg-head"><span>${esc(m.author || "Unknown")}</span><span>${esc(m.time || "")}</span></div>
                <div class="ticket-msg-body">${esc(m.text || "")}</div>
              </div>`;
          })
          .join("")
      : `<div class="ap-empty">No messages yet.</div>`;

    detailsEl.innerHTML = `
      <div class="sec-title">Ticket #${esc(t.id)}</div>
      <div class="sec-card">
        <div class="kv"><span class="kv-k">Title</span><span class="kv-v">${esc(t.title || "-")}</span></div>
        <div class="kv"><span class="kv-k">Status</span><span class="kv-v"><span class="ticket-status status-${esc(status)}">${esc(status)}</span></span></div>
        <div class="kv"><span class="kv-k">Author</span><span class="kv-v">${esc(t.authorName || "-")}</span></div>
        <div class="kv"><span class="kv-k">Player ID</span><span class="kv-v">${esc(t.authorId ?? "-")}</span></div>
        <div class="kv"><span class="kv-k">Created</span><span class="kv-v">${esc(t.createdAt || "-")}</span></div>
        <div class="kv"><span class="kv-k">Claimed By</span><span class="kv-v">${esc(t.claimedBy || "None")}</span></div>
      </div>

      <div class="sec-title">Conversation</div>
      <div class="ticket-thread">${thread}</div>

      <div class="sec-title">Actions</div>
      <div class="sec-card" style="padding:12px 14px;">
        <div class="act-grid">
          <button class="btn success" data-ticket-action="claim">Claim</button>
          <button class="btn self" data-ticket-action="reply">Reply</button>
          <button class="btn danger" data-ticket-action="close">Close</button>
        </div>
      </div>`;

    detailsEl.querySelectorAll("button[data-ticket-action]").forEach((btn) => {
      btn.addEventListener("click", () => UI.ticketAction(btn.dataset.ticketAction));
    });
  };

  UI.selectPlayer = function (id) {
    UI.state.selectedId = id;
    UI.renderList();
    UI.renderDetails();
  };

  UI.selectTicket = function (id) {
    UI.state.selectedTicketId = id;
    UI.renderList();
    UI.renderDetails();
    UI.postNui("selectTicket", { id });
  };
})();

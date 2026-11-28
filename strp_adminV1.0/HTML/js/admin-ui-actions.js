(() => {
  const UI = window.AdminUI;

  UI.pickFromTable = async function ({ title, message, list }) {
    const picked = await UI.openModal({
      title,
      message,
      kind: "grid",
      items: list,
      searchPlaceholder: "Search...",
      imageFallback: UI.FALLBACK_IMG,
      okText: "Close",
      cancelText: "Close",
      allowBackdropClose: true,
      mode: "display",
    });

    if (!picked) return null;
    return picked;
  };

  UI.askQuantity = async function ({ title, label }) {
    const qty = await UI.openModal({
      title,
      message: `How many of "${label}"?`,
      kind: "input",
      type: "number",
      required: true,
      min: 1,
      defaultValue: 1,
      okText: "Give",
      cancelText: "Cancel",
      allowBackdropClose: false,
    });

    if (qty === false) return null;
    return qty;
  };

  // Simple actions that only need the selected player id.
  const SIMPLE = new Set([
    "spectate", "revive", "heal", "freeze", "kill", "bring", "goto",
    "reviveme", "healme", "god", "noclip",
  ]);

  UI.action = async function (type) {
    if (UI.state.selectedId == null) return;

    const p = UI.getSelectedPlayer();
    const name = p?.charName || `ID ${UI.state.selectedId}`;

    if (SIMPLE.has(type)) {
      UI.postNui(type, { id: UI.state.selectedId, type });
      return;
    }

    if (type === "giveItems") {
      if (!Array.isArray(UI.itemTable) || UI.itemTable.length === 0) {
        await UI.openModal({ mode: "alert", title: "Give Item", message: "Item table is empty.", okText: "Close" });
        return;
      }
      const picked = await UI.pickFromTable({ title: "Give Item", message: `Select an item to give to ${name}`, list: UI.itemTable });
      if (!picked) return;
      const qty = await UI.askQuantity({ title: "Give Item", label: picked.label || "Unknown" });
      if (qty == null) return;
      UI.postNui("giveItems", { id: UI.state.selectedId, type: "agiveItem", item: picked.item, label: picked.label, amount: qty });
      return;
    }

    if (type === "giveWeapons") {
      if (!Array.isArray(UI.weaponTable) || UI.weaponTable.length === 0) {
        await UI.openModal({ mode: "alert", title: "Give Weapon", message: "Weapon table is empty.", okText: "Close" });
        return;
      }
      const picked = await UI.pickFromTable({ title: "Give Weapon", message: `Select a weapon to give to ${name}`, list: UI.weaponTable });
      if (!picked) return;
      UI.postNui("giveWeapons", { id: UI.state.selectedId, type: "giveWeapons", item: picked.item, label: picked.label });
      return;
    }

    if (type === "giveMoney") {
      const amount = await UI.openModal({
        title: "Give Money",
        message: `How much money to give to ${name}?`,
        kind: "input",
        type: "number",
        required: true,
        min: 1,
        placeholder: "e.g. 250",
        okText: "Give",
      });
      if (amount === false) return;
      UI.postNui("giveMoney", { id: UI.state.selectedId, type, amount });
      return;
    }

    if (type === "warn") {
      const reason = await UI.openModal({
        title: "Warn Player",
        message: `Enter a reason for warning ${name}:`,
        kind: "textarea",
        required: true,
        placeholder: "Reason for warning",
        okText: "Warn",
      });
      if (reason === false) return;
      UI.postNui("awarn", { id: UI.state.selectedId, type, reason });
      return;
    }

    if (type === "kick") {
      const reason = await UI.openModal({
        title: "Kick Player",
        message: `Enter a reason for kicking ${name}:`,
        kind: "textarea",
        required: true,
        placeholder: "Reason for kicking",
        okText: "Kick",
      });
      if (reason === false) return;
      UI.postNui("kick", { id: UI.state.selectedId, type, reason });
      return;
    }

    if (type === "mute") {
      const result = await UI.openModal({
        title: "Mute Player",
        message: `Mute ${name}?`,
        okText: "Mute",
        cancelText: "Cancel",
        allowBackdropClose: false,
        fields: [
          { name: "duration", label: "Duration (minutes)", type: "number", defaultValue: 30, min: 1 },
          { name: "reason", label: "Reason", kind: "textarea", placeholder: "Reason for muting" },
        ],
      });
      if (result === false) return;
      UI.postNui("amute", { id: UI.state.selectedId, type, duration: result.duration, reason: result.reason });
      return;
    }

    if (type === "ban") {
      const result = await UI.openModal({
        title: "Ban Player",
        message: `Ban ${name}?`,
        okText: "Ban",
        cancelText: "Cancel",
        allowBackdropClose: false,
        fields: [
          { name: "duration", label: "Duration", type: "number", placeholder: "e.g. 24", defaultValue: 1, min: 1 },
          {
            name: "unit",
            label: "Unit",
            kind: "select",
            defaultValue: "hours",
            choices: [
              { label: "Minutes", value: "minutes" },
              { label: "Hours", value: "hours" },
              { label: "Days", value: "days" },
              { label: "Permanent", value: "permanent" },
            ],
          },
          { name: "reason", label: "Reason", kind: "textarea", placeholder: "Reason for banning" },
        ],
      });
      if (result === false) return;
      let { duration, unit, reason } = result;
      if (unit === "permanent") duration = 0;
      if (unit !== "permanent" && !Number.isFinite(duration)) return;
      UI.postNui("aban", { id: UI.state.selectedId, type, duration, unit, reason });
      return;
    }

    if (type === "showWarnings") {
      UI.postNui("showWarnings", { id: UI.state.selectedId, type });
      return;
    }

    if (type === "sendto") {
      const playerChoices = UI.state.players
        .filter((p2) => p2.id !== UI.state.selectedId)
        .map((p2) => ({ label: `${p2.id}: ${p2.charName || "Unknown"}`, value: p2.id }));

      if (playerChoices.length === 0) {
        await UI.openModal({ mode: "alert", title: "Send Player", message: "No other players to send to." });
        return;
      }

      const result = await UI.openModal({
        title: "Send Player",
        message: `Teleport ${name} to another player:`,
        okText: "Teleport",
        cancelText: "Cancel",
        allowBackdropClose: false,
        kind: "select",
        choices: playerChoices,
        required: true,
      });
      if (result === false) return;
      UI.postNui("sendto", { id: UI.state.selectedId, type, targetId: Number(result) });
      return;
    }

    if (type === "tp") {
      const result = await UI.openModal({
        title: "Teleport Player",
        message: `Teleport ${name} (enter coords OR choose a town)`,
        okText: "Teleport",
        cancelText: "Cancel",
        allowBackdropClose: false,
        fields: [
          { name: "x", label: "X", type: "number", placeholder: "e.g. -250.34" },
          { name: "y", label: "Y", type: "number", placeholder: "e.g. 802.12" },
          { name: "z", label: "Z", type: "number", placeholder: "e.g. 118.55" },
          { name: "town", label: "Or select a town", kind: "select", choices: UI.TOWN_CHOICES },
        ],
      });
      if (result === false) return;

      const town = String(result.town || "").trim();
      const { x, y, z } = result;

      if (town) {
        UI.postNui("tp", { id: UI.state.selectedId, type: "tp", town });
        return;
      }
      if (!UI.hasAllCoords(x, y, z)) return;
      UI.postNui("tp", { id: UI.state.selectedId, type: "tp", coords: { x, y, z } });
      return;
    }

    if (type === "ck" || type === "delete") {
      const heavy = type === "ck" ? "CHARACTER KILL" : "DELETE CHARACTER";
      const value = await UI.openModal({
        title: heavy,
        message: `This permanently ${type === "ck" ? "character-kills" : "deletes"} ${name}. Type the character's full name to confirm.`,
        kind: "input",
        type: "text",
        required: true,
        placeholder: p?.charName || "Full character name",
        okText: "Confirm",
        cancelText: "Cancel",
        allowBackdropClose: false,
        validate: (v) =>
          String(v || "").trim().toLowerCase() === String(p?.charName || "").trim().toLowerCase() ||
          "That does not match the character's name.",
      });
      if (value === false) return;
      UI.postNui(type, { id: UI.state.selectedId, type });
      return;
    }

    if (type === "announce" || type === "adminalert") {
      const message = await UI.openModal({
        title: type === "announce" ? "Announcement" : "Admin Alert",
        message: `Enter the ${type === "announce" ? "announcement" : "admin alert"} message to broadcast:`,
        kind: "textarea",
        placeholder: "Your message here...",
        allowBackdropClose: false,
        required: true,
      });
      if (message === false) return;
      UI.postNui(type, { id: UI.state.selectedId, type, message });
      return;
    }

    if (type === "checkstats") {
      await renderCheckStats(p);
      return;
    }
  };

  async function renderCheckStats(p) {
    const safe = (v) => (v === null || v === undefined || v === "" ? "N/A" : String(v));
    const jsonCount = (t) => (t && typeof t === "object" ? Object.keys(t).length : 0);

    const formatRemainingTime = (endTime) => {
      const ts = Number(endTime);
      if (!Number.isFinite(ts)) return "N/A";
      let remaining = ts - Math.floor(Date.now() / 1000);
      if (remaining <= 0) return "Expired";
      const days = Math.floor(remaining / 86400); remaining %= 86400;
      const hours = Math.floor(remaining / 3600); remaining %= 3600;
      const mins = Math.floor(remaining / 60);
      const parts = [];
      if (days) parts.push(`${days}d`);
      if (hours) parts.push(`${hours}h`);
      if (mins) parts.push(`${mins}m`);
      return parts.length ? parts.join(" ") : "< 1m";
    };

    const hasBan = p?.ban && typeof p.ban === "object" && Object.keys(p.ban).length > 0;
    const warns = Array.isArray(p?.warns) ? p.warns : [];
    const bankCount = jsonCount(p?.bank);
    const jailCount = jsonCount(p?.jail);

    let banHtml = `<div class="sec-title">Active Ban</div><div class="sec-card"><div class="kv"><span class="kv-k">Ban</span><span class="kv-v">None</span></div></div>`;
    if (hasBan) {
      banHtml = `
        <div class="sec-title">Active Ban</div>
        <div class="sec-card">
          <div class="kv"><span class="kv-k">Banned By</span><span class="kv-v">${UI.escapeHtml(safe(p?.ban?.adminName))}</span></div>
          <div class="kv"><span class="kv-k">Reason</span><span class="kv-v">${UI.escapeHtml(safe(p?.ban?.reason))}</span></div>
          <div class="kv"><span class="kv-k">Created</span><span class="kv-v">${UI.escapeHtml(safe(p?.ban?.createdAt))}</span></div>
          <div class="kv"><span class="kv-k">Remaining</span><span class="kv-v">${UI.escapeHtml(p?.ban?.dates?.endTime ? formatRemainingTime(p.ban.dates.endTime) : "N/A")}</span></div>
        </div>`;
    }

    let warnHtml = `<div class="sec-title">Warnings</div><div class="sec-card"><div class="kv"><span class="kv-k">Active</span><span class="kv-v">None</span></div></div>`;
    if (warns.length > 0) {
      warnHtml =
        `<div class="sec-title">Warnings (${warns.length})</div><div class="sec-card">` +
        warns
          .map((w, i) => {
            const rem = w?.dates?.endTime ? formatRemainingTime(w.dates.endTime) : "N/A";
            return `<div class="kv"><span class="kv-k">#${UI.escapeHtml(safe(w?.id ?? i + 1))}</span><span class="kv-v">${UI.escapeHtml(safe(w?.adminName))} · ${UI.escapeHtml(rem)}</span></div>
                    <div class="kv"><span class="kv-k">Reason</span><span class="kv-v">${UI.escapeHtml(safe(w?.reason))}</span></div>`;
          })
          .join("") +
        `</div>`;
    }

    await UI.openModal({
      mode: "alert",
      title: `Stats · ${safe(p?.charName)}`,
      okText: "Close",
      kind: "display",
      contentHtml: `
        <div class="sec-title">Player</div>
        <div class="sec-card">
          <div class="kv"><span class="kv-k">Name</span><span class="kv-v">${UI.escapeHtml(safe(p?.charName))}</span></div>
          <div class="kv"><span class="kv-k">Char ID</span><span class="kv-v">${UI.escapeHtml(safe(p?.charId))}</span></div>
          <div class="kv"><span class="kv-k">Discord</span><span class="kv-v">${UI.escapeHtml(safe(p?.discordName || p?.steamName))}</span></div>
          <div class="kv"><span class="kv-k">Steam ID</span><span class="kv-v">${UI.escapeHtml(safe(p?.steamId))}</span></div>
          <div class="kv"><span class="kv-k">Last Login</span><span class="kv-v">${UI.escapeHtml(safe(p?.LastLogin))}</span></div>
          <div class="kv"><span class="kv-k">Money</span><span class="kv-v money">$${UI.escapeHtml(safe(p?.money))}</span></div>
          <div class="kv"><span class="kv-k">Bank Accounts</span><span class="kv-v">${bankCount}</span></div>
          <div class="kv"><span class="kv-k">Job</span><span class="kv-v">${UI.escapeHtml(safe(p?.job))} ${UI.escapeHtml(safe(p?.jobGrade))}</span></div>
          <div class="kv"><span class="kv-k">Group</span><span class="kv-v">${UI.escapeHtml(safe(p?.group))}</span></div>
          <div class="kv"><span class="kv-k">Admin Role</span><span class="kv-v">${UI.escapeHtml(safe(p?.adminRoleName || "Player"))}</span></div>
          <div class="kv"><span class="kv-k">Donator</span><span class="kv-v">${p?.isDonator ? "Yes" : "No"}</span></div>
          <div class="kv"><span class="kv-k">Jail Entries</span><span class="kv-v">${jailCount}</span></div>
        </div>
        ${banHtml}
        ${warnHtml}`,
    });
  }

  UI.ticketAction = async function (type) {
    const t = UI.getSelectedTicket();
    if (!t) return;

    if (type === "claim") {
      UI.postNui("claim", { id: t.id, type: "ar" });
      return;
    }

    if (type === "close") {
      const ok = await UI.openModal({
        mode: "confirm",
        title: "Close Ticket",
        message: `Close ticket #${t.id}?`,
        okText: "Close",
        cancelText: "Cancel",
        allowBackdropClose: false,
      });
      if (ok === false) return;
      UI.postNui("closeticket", { id: t.id, type: "close" });
      return;
    }

    if (type === "reply") {
      const text = await UI.openModal({
        title: `Reply to Ticket #${t.id}`,
        kind: "textarea",
        required: true,
        placeholder: "Type your reply...",
        okText: "Send",
        allowBackdropClose: false,
      });
      if (text === false) return;
      UI.postNui("ticketReply", { id: t.id, text });
      return;
    }
  };
})();

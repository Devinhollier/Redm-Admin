(() => {
  const UI = window.AdminUI;
UI.isFiniteNumber = function (n) {
  return typeof n === "number" && Number.isFinite(n);
};

UI.hasAnyCoord = function (x, y, z) {
  return UI.isFiniteNumber(x) || UI.isFiniteNumber(y) || UI.isFiniteNumber(z);
};

UI.hasAllCoords = function (x, y, z) {
  return UI.isFiniteNumber(x) && UI.isFiniteNumber(y) && UI.isFiniteNumber(z);
};

UI.normalizePlayer = function (raw) {
  const warns = Array.isArray(raw?.warns) ? raw.warns : [];
  const hasBan = !!(raw?.ban && typeof raw.ban === "object" && Object.keys(raw.ban).length > 0);

  return {
    id: Number(raw?.id ?? 0),
    charId: raw?.charId ?? null,
    charName: raw?.charName ?? "Unknown",
    discordName: raw?.discordName ?? raw?.steamName ?? "-",

    steamId: raw?.steamId ?? "-",
    steamName: raw?.steamName ?? "-",
    license: raw?.license ?? "-",
    ip: raw?.ip ?? "-",
    discordId: raw?.discordId ?? "-",
    LastLogin: raw?.LastLogin ?? "-",

    job: raw?.job ?? "Unknown",
    jobGrade: raw?.jobGrade ?? "-",
    money: raw?.money ?? 0,

    group: raw?.group ?? "user",
    isDonator: raw?.isDonator ?? false,
    isAdmin: raw?.isAdmin ?? false,

    adminRoleName: raw?.adminRoleName ?? null,
    adminRank: raw?.adminRank ?? null,
    adminNumber: raw?.adminNumber ?? null,
    adminColor: raw?.adminColor ?? null,
    adminOnDuty: raw?.adminOnDuty ?? false,
    adminHidden: raw?.adminHidden ?? false,

    ban: raw?.ban ?? {},
    warns,
    historyWarns: raw?.historyWarns ?? [],
    historyBans: raw?.historyBans ?? [],
    bank: raw?.bank ?? {},

    warnCount: warns.length,
    hasBan,

    raw,
  };
};

UI.normalizeTicket = function (raw) {
  const status =
    typeof raw?.status === "string"
      ? raw.status
      : typeof raw?.status?.state === "string"
        ? raw.status.state
        : "pending";

  return {
    id: Number(raw?.id),
    title: raw?.title ?? "",
    status,
    statusColor: raw?.statusColor ?? raw?.status?.colour ?? "",
    authorId: raw?.authorId ?? raw?.user?.id ?? null,
    authorName: raw?.authorName ?? raw?.user?.charName ?? "Unknown",
    createdAt: raw?.createdAt ?? "",
    claimedBy: raw?.claimedBy ?? raw?.currentAdmin ?? null,
    message: raw?.message ?? "",
    messages: Array.isArray(raw?.messages)
      ? raw.messages
      : raw?.message
        ? [{ author: raw?.authorName ?? "Unknown", time: raw?.createdAt ?? "", text: raw.message }]
        : [],
  };
};

UI.normalizeTableEntry = function (raw, fallbackId = 0) {
  return {
    id: Number(raw?.id ?? fallbackId),
    item: String(raw?.item ?? ""),
    label: String(raw?.label ?? raw?.item ?? "Unknown"),
    imagePath: String(raw?.imagePath ?? UI.FALLBACK_IMG),
  };
};

UI.postNui = function (eventName, data = {}) {
  const payload = JSON.stringify(data);

  console.log("[AdminUI] postNui sending:", eventName, data);

  fetch(`https://${GetParentResourceName()}/${eventName}`, {
    method: "POST",
    headers: { "Content-Type": "application/json; charset=UTF-8" },
    body: payload,
  })
    .then((res) => {
      console.log("[AdminUI] postNui response:", eventName, res.status, res.ok);
      return res.text();
    })
    .then((text) => {
      console.log("[AdminUI] postNui response body:", eventName, text);
    })
    .catch((err) => {
      console.error("[AdminUI] postNui failed:", eventName, err);
    });
};

UI.escapeHtml = function (str) {
  return String(str ?? "").replace(/[&<>"']/g, (s) => ({
    "&": "&amp;",
    "<": "&lt;",
    ">": "&gt;",
    '"': "&quot;",
    "'": "&#039;",
  }[s]));
};

UI.getSelectedPlayer = function () {
  return UI.state.players.find((x) => x.id === UI.state.selectedId) || null;
};

UI.getSelectedTicket = function () {
  return UI.state.tickets.find((t) => t.id === UI.state.selectedTicketId) || null;
};

UI.normalizeRole = function (r) {
  return String(r || "").trim().toLowerCase();
};

UI.can = function (action) {
  const role = UI.normalizeRole(UI.accessLevel);
  if (role === "owner" || role === "manager") return true;

  // Perms come back keyed by Config.permissions key (e.g. "agivemoney"),
  // but callers ask by UI action name (e.g. "giveMoney").
  const permKey = (UI.PERM_MAP && UI.PERM_MAP[action]) || action;

  // Default to allowed when we have no perm data yet / key is unknown, so
  // the UI never hides everything just because the map is missing an entry.
  if (!(permKey in UI.perms)) return true;
  return UI.perms[permKey] === true;
};
})();
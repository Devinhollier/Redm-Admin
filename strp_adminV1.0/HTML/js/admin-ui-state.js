(() => {
  // Inline SVG placeholder - shown when a vorp_inventory icon is missing.
  const PLACEHOLDER =
    "data:image/svg+xml;charset=UTF-8," +
    encodeURIComponent(
      "<svg xmlns='http://www.w3.org/2000/svg' width='96' height='96'>" +
        "<rect width='96' height='96' fill='rgba(127,176,255,0.06)'/>" +
        "<path d='M28 62l16-20 10 12 8-9 14 17z' fill='rgba(127,176,255,0.35)'/>" +
        "<circle cx='34' cy='32' r='6' fill='rgba(127,176,255,0.35)'/>" +
      "</svg>"
    );

  window.AdminUI = {
    state: {
      mode: "players",
      players: [],
      selectedId: null,
      tickets: [],
      selectedTicketId: null,
      staff: [],
      ticketCounts: { open: 0, pending: 0, resolvedToday: 0 },
    },

    accessLevel: "",
    perms: {},
    myAdminName: "",

    // UI action name -> Config.permissions key (mirrors the server perm map).
    PERM_MAP: {
      spectate: "spectate",
      revive: "revive",
      heal: "heal",
      checkstats: "checkstats",
      bring: "bring",
      goto: "goto",
      tp: "tp",
      sendto: "sendto",
      freeze: "freeze",
      giveMoney: "agivemoney",
      giveItems: "agiveitem",
      giveWeapons: "agiveweapon",
      kill: "kill",
      kick: "kick",
      warn: "warn",
      mute: "mute",
      ban: "ban",
      announce: "announce",
      adminalert: "adminalert",
      noclip: "noclip",
      god: "god",
      reviveme: "reviveme",
      healme: "healme",
      showWarnings: "showdiscipline",
      ck: "characterkill",
      delete: "deletecharacter",
    },

    TOWN_CHOICES: [
      { label: "None", value: "" },
      { label: "Blackwater", value: "Blackwater" },
      { label: "Armadillo", value: "Armadillo" },
      { label: "Tumbleweed", value: "Tumbleweed" },
      { label: "Gaptooth", value: "Gaptooth" },
      { label: "Thieves", value: "Thieves" },
      { label: "Beechers", value: "Beechers" },
      { label: "Strawberry", value: "Strawberry" },
      { label: "Appleseed", value: "Appleseed" },
      { label: "MacFarlane's Ranch", value: "MacFarlane" },
      { label: "PaintedSky Ranch", value: "PaintedSky" },
      { label: "Pronghorn Ranch", value: "Pronghorn" },
      { label: "HangingDog Ranch", value: "HangingDog" },
    ],

    IMG: PLACEHOLDER,
    FALLBACK_IMG: PLACEHOLDER,

    itemTable: [],
    weaponTable: [],

    dom: {},
    modalState: {
      resolve: null,
      inputEl: null,
      options: null,
    },
  };
})();

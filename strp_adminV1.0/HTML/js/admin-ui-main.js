(() => {
  const UI = window.AdminUI;

  document.addEventListener("DOMContentLoaded", () => {
    UI.dom = {
      appEl: document.getElementById("app"),
      listEl: document.getElementById("playerList"),
      detailsEl: document.getElementById("playerDetails"),
      detailTitleEl: document.getElementById("detailTitle"),
      searchEl: document.getElementById("playerSearch"),

      staffListEl: document.getElementById("staffList"),
      staffCountEl: document.getElementById("staffCount"),

      tcOpen: document.getElementById("tcOpen"),
      tcPending: document.getElementById("tcPending"),
      tcResolved: document.getElementById("tcResolved"),

      tabPlayers: document.getElementById("tabPlayers"),
      tabTickets: document.getElementById("tabTickets"),

      btnClose: document.getElementById("btnClose"),
      btnCloseFooter: document.getElementById("btnCloseFooter"),
      btnTickets: document.getElementById("btnTickets"),

      toastWrap: document.getElementById("toastWrap"),

      modalRoot: document.getElementById("modalRoot"),
      modalTitle: document.getElementById("modalTitle"),
      modalBody: document.getElementById("modalBody"),
      modalOk: document.getElementById("modalOk"),
      modalCancel: document.getElementById("modalCancel"),
      modalX: document.getElementById("modalX"),
    };

    const { appEl, listEl, detailsEl, searchEl } = UI.dom;
    if (!appEl || !listEl || !detailsEl || !searchEl) {
      console.error("[AdminUI] Missing required DOM elements. UI won't initialize.");
      return;
    }

    UI.hasModal = !!(
      UI.dom.modalRoot &&
      UI.dom.modalTitle &&
      UI.dom.modalBody &&
      UI.dom.modalOk &&
      UI.dom.modalCancel &&
      UI.dom.modalX
    );
    if (!UI.hasModal) console.warn("[AdminUI] Modal DOM missing. Input actions will not work.");

    UI.renderHeader();
    UI.renderList();
    UI.renderDetails();
    UI.renderStaff();
    UI.renderTicketCounts();

    UI.bindModalEvents();
    UI.bindEvents();

    console.log("[AdminUI] UI initialized");
  });
})();

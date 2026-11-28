(() => {
  const UI = window.AdminUI;

UI.closeModal = function (result) {
  const { modalRoot, modalBody } = UI.dom;
  if (!UI.hasModal) return;

  modalRoot.classList.add("hidden");
  modalRoot.setAttribute("aria-hidden", "true");

  modalRoot.querySelector(".modal-card")?.classList.remove("modal-large");
  modalBody.classList.remove("modal-large-body");

  const r = UI.modalState.resolve;
  UI.modalState = { resolve: null, inputEl: null, options: null };

  if (r) r(result);
};

UI.showError = function (msg) {
  const err = UI.dom.modalBody.querySelector(".modal-error");
  if (!err) return;
  err.textContent = msg || "Invalid input";
  err.style.display = "block";
};

UI.clearError = function () {
  const err = UI.dom.modalBody.querySelector(".modal-error");
  if (!err) return;
  err.textContent = "";
  err.style.display = "none";
};

UI.getModalValue = function () {
  const { inputEl, options } = UI.modalState;
  if (!inputEl) return null;

  if (options?.mode === "confirm") return true;

  if (options?.fields && typeof inputEl === "object") {
    const out = {};
    for (const key in inputEl) {
      const el = inputEl[key];
      out[key] = el.type === "number" ? Number(el.value) : el.value;
    }
    return out;
  }

  return inputEl.type === "number" ? Number(inputEl.value) : inputEl.value;
};

UI.validateModalValue = function (value) {
  const o = UI.modalState.options || {};

  if (o.mode === "alert") return { ok: true };
  if (o.mode === "confirm") return { ok: true };

  if (Array.isArray(o.fields) && value && typeof value === "object") {
    for (const f of o.fields) {
      const v = value[f.name];

      if (f.required) {
        const empty = v === null || v === undefined || String(v).trim() === "";
        if (empty) return { ok: false, msg: `${f.label || f.name} is required.` };
      }

      if (f.type === "number") {
        if (f.name !== "duration" && !Number.isFinite(v)) {
          return { ok: false, msg: `${f.label || f.name} must be a valid number.` };
        }
        if (Number.isFinite(v)) {
          if (f.min != null && v < f.min) return { ok: false, msg: `${f.label || f.name} minimum is ${f.min}.` };
          if (f.max != null && v > f.max) return { ok: false, msg: `${f.label || f.name} maximum is ${f.max}.` };
        }
      }

      if (typeof f.validate === "function") {
        const res = f.validate(v, value);
        if (res !== true) return { ok: false, msg: typeof res === "string" ? res : "Invalid value." };
      }
    }
    return { ok: true };
  }

  if (o.required) {
    const empty = value === null || value === undefined || String(value).trim() === "";
    if (empty) return { ok: false, msg: "This field is required." };
  }

  if (o.type === "number") {
    if (!Number.isFinite(value)) return { ok: false, msg: "Enter a valid number." };
    if (o.min != null && value < o.min) return { ok: false, msg: `Minimum is ${o.min}.` };
    if (o.max != null && value > o.max) return { ok: false, msg: `Maximum is ${o.max}.` };
  }

  if (typeof o.validate === "function") {
    const res = o.validate(value);
    if (res !== true) return { ok: false, msg: typeof res === "string" ? res : "Invalid value." };
  }

  return { ok: true };
};

UI.openModal = function (options = {}) {
  if (!UI.hasModal) return Promise.resolve(false);

  const {
    modalRoot,
    modalTitle,
    modalBody,
    modalOk,
    modalCancel,
  } = UI.dom;

  return new Promise((resolve) => {
    UI.modalState.resolve = resolve;
    UI.modalState.options = {
      mode: "prompt",
      kind: "input",
      type: "text",
      allowBackdropClose: true,
      okText: "OK",
      cancelText: "Cancel",
      ...options,
    };

    const o = UI.modalState.options;

    modalTitle.textContent = o.title || "Input";
    modalBody.innerHTML = "";

    if (o.message) {
      const p = document.createElement("p");
      p.textContent = o.message;
      modalBody.appendChild(p);
    }

    if (o.contentHtml) {
      const box = document.createElement("div");
      box.innerHTML = o.contentHtml;
      modalBody.appendChild(box);
    }

    let singleEl = null;

    if (Array.isArray(o.fields)) {
      const fieldMap = {};

      for (const field of o.fields) {
        const wrapper = document.createElement("div");
        wrapper.style.marginBottom = "10px";

        if (field.label) {
          const label = document.createElement("div");
          label.style.fontSize = "12px";
          label.style.marginBottom = "4px";
          label.style.opacity = "0.7";
          label.textContent = field.label;
          wrapper.appendChild(label);
        }

        let el;
        if (field.kind === "textarea") {
          el = document.createElement("textarea");
          el.className = "modal-textarea";
        } else if (field.kind === "select") {
          el = document.createElement("select");
          el.className = "modal-select";

          for (const c of field.choices || []) {
            const opt = document.createElement("option");
            opt.value = String(c.value);
            opt.textContent = c.label ?? String(c.value);
            el.appendChild(opt);
          }
        } else {
          el = document.createElement("input");
          el.className = "modal-input";
          el.type = field.type || "text";
        }

        el.placeholder = field.placeholder || "";
        el.value = field.defaultValue ?? "";

        wrapper.appendChild(el);
        modalBody.appendChild(wrapper);

        fieldMap[field.name] = el;
      }

      UI.modalState.inputEl = fieldMap;
    } else if (o.mode === "confirm" || o.mode === "alert") {
      UI.modalState.inputEl = null;
    } else if (o.kind === "textarea") {
      singleEl = document.createElement("textarea");
      singleEl.className = "modal-textarea";
      singleEl.placeholder = o.placeholder || "";
      singleEl.value = o.defaultValue ?? "";
      modalBody.appendChild(singleEl);
      UI.modalState.inputEl = singleEl;
    } else if (o.kind === "select") {
      singleEl = document.createElement("select");
      singleEl.className = "modal-select";

      for (const c of o.choices || []) {
        const opt = document.createElement("option");
        opt.value = String(c.value);
        opt.textContent = c.label ?? String(c.value);
        singleEl.appendChild(opt);
      }

      if (o.defaultValue != null) singleEl.value = String(o.defaultValue);

      modalBody.appendChild(singleEl);
      UI.modalState.inputEl = singleEl;
    } else if (o.kind === "grid") {
      modalRoot.querySelector(".modal-card")?.classList.add("modal-large");
      modalBody.classList.add("modal-large-body");

      const toolbar = document.createElement("div");
      toolbar.className = "modal-grid-toolbar";

      const search = document.createElement("input");
      search.className = "modal-input";
      search.placeholder = o.searchPlaceholder || "search...";
      toolbar.appendChild(search);

      const counter = document.createElement("div");
      counter.className = "modal-grid-count";
      counter.textContent = "0 / 0";
      toolbar.appendChild(counter);

      modalBody.appendChild(toolbar);

      const grid = document.createElement("div");
      grid.className = "modal-grid";
      modalBody.appendChild(grid);

      const fallback = o.imageFallback || UI.FALLBACK_IMG;

      function draw() {
        const q = (search.value || "").toLowerCase().trim();
        const list = Array.isArray(o.items) ? o.items : [];
        const terms = q.split(/\s+/).filter(Boolean);

        const filtered = list.filter((it) => {
          const lbl = String(it?.label || "").toLowerCase();
          if (terms.length === 0) return true;
          return terms.every((t) => lbl.includes(t));
        });

        grid.innerHTML = "";

        for (const it of filtered) {
          const card = document.createElement("div");
          card.className = "modal-pick-card";

          const label = UI.escapeHtml(it?.label || "Unknown");
          const imgPath = it?.imagePath || fallback;

          card.innerHTML = `
            <div class="modal-pick-img">
              <img src="${imgPath}" alt="${label}"
                style="opacity:0"
                onload="this.style.opacity=1"
                onerror="this.onerror=null; this.src='${fallback}'; this.style.opacity=1;" />
            </div>
            <div class="modal-pick-label" title="${label}">${label}</div>
          `;

          card.addEventListener("click", () => UI.closeModal(it));
          grid.appendChild(card);
        }

        counter.textContent = `${filtered.length} / ${list.length}`;
      }

      search.addEventListener("input", draw);
      draw();

      singleEl = search;
      UI.modalState.inputEl = null;

      modalOk.textContent = o.okText || "Close";
      modalCancel.textContent = o.cancelText || "Close";
    } else if (o.mode === "display" || o.mode === "alert") {
      UI.modalState.inputEl = null;
    } else {
      singleEl = document.createElement("input");
      singleEl.className = "modal-input";
      singleEl.type = o.type || "text";
      singleEl.placeholder = o.placeholder || "";
      singleEl.value = o.defaultValue ?? "";
      modalBody.appendChild(singleEl);
      UI.modalState.inputEl = singleEl;
    }

    const err = document.createElement("div");
    err.className = "modal-error";
    modalBody.appendChild(err);

    modalOk.textContent = o.okText || "OK";
    modalCancel.textContent = o.cancelText || "Cancel";
    modalCancel.style.display = o.mode === "alert" ? "none" : "inline-flex";

    modalRoot.classList.remove("hidden");
    modalRoot.setAttribute("aria-hidden", "false");
    UI.clearError();

    setTimeout(() => {
      if (Array.isArray(o.fields)) {
        const firstKey = o.fields[0]?.name;
        const firstEl = firstKey ? UI.modalState.inputEl[firstKey] : null;
        if (firstEl) firstEl.focus();
        else modalOk.focus();
      } else if (singleEl) {
        singleEl.focus();
      } else {
        modalOk.focus();
      }
    }, 0);
  });
};

UI.bindModalEvents = function () {
  if (!UI.hasModal) return;

  const { modalOk, modalCancel, modalX, modalRoot } = UI.dom;

  modalOk.addEventListener("click", () => {
    UI.clearError();
    const o = UI.modalState.options || {};

    if (o.mode === "alert" || o.mode === "display" || o.kind === "grid") {
      return UI.closeModal(false);
    }

    const val = UI.getModalValue();
    const v = UI.validateModalValue(val);
    if (!v.ok) return UI.showError(v.msg);

    UI.closeModal(val);
  });

  modalCancel.addEventListener("click", () => UI.closeModal(false));
  modalX.addEventListener("click", () => UI.closeModal(false));

  modalRoot.addEventListener("click", (e) => {
    const o = UI.modalState.options || {};
    if (!o.allowBackdropClose) return;

    const target = e.target;
    if (target && target.dataset && target.dataset.modalClose === "1") {
      UI.closeModal(false);
    }
  });

  document.addEventListener("keydown", (e) => {
    if (UI.dom.modalRoot.classList.contains("hidden")) return;

    if (e.key === "Escape") UI.closeModal(false);

    if (e.key === "Enter") {
      if (document.activeElement?.tagName === "TEXTAREA") return;
      UI.dom.modalOk.click();
    }
  });
};
})();
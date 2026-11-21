/* Shared mock of the lmtyas prompter for sketches. Plain JS, no build.
   Real copy from Entry.lua, real rows from Stories/Hogger.lua. Nothing here is the addon. */
(function () {
  const COPY = {
    ready: "Ready. Press the button or your keybind to send line 1.",
    sent: "Sent line %d as %s. Press again for the next line.",
    finished: "That was the last line. Press Restart story to tell it again.",
    restarted: "Story restarted at line 1.",
    movedBack: "Back to line %d.",
    skipped: "Skipped to line %d. Nothing was sent.",
    editKept: "Edit kept for this telling. Press Send to say it.",
    editTooLong: "Too long: %d of 255 bytes. Shorten the line.",
    choiceStatus: "Choose how the story goes on.",
    picked: "Picked %d: %s",
    atStart: "Already at the first line.",
  };
  const BADGE = { say: "SAY", emote: "EMOTE", anim: "ANIM", note: "NOTE", choice: "CHOICE" };
  const NAME = "Tjoffe";

  const MAIN = [
    { kind: "note", text: "Keep it light. This one is for laughs, so let the pauses land." },
    { kind: "emote", text: "raises an imaginary mug and grins around the fire." },
    { kind: "say", text: "Settle in, friends. This one is for lighter hearts, and it comes from a tavern, not a graveyard." },
    { kind: "say", text: "My cousin in Goldshire swore this tale by his mother's stew pot, and he is a careful man." },
    { kind: "say", text: "In the southwest of Elwynn Forest there is a hill, and folk have learned not to climb it." },
    { kind: "say", text: "On top of it sat Hogger, who ruled the Riverpaw gnolls, and he did not like visitors." },
    { kind: "anim", text: "POINT" },
    { kind: "say", text: "His pack raided farms and little villages, and the whisper was that the Defias had armed them." },
    { kind: "note", text: "Pause here. Let someone guess what the marshals did." },
    { kind: "say", text: "The marshals of Stormwind lost their patience, and they put a fat bounty on his head." },
    { kind: "say", text: "Proof was a claw, to be brought to Marshal Dughan, the lawman of Goldshire. Hunters came, and some came home." },
    { kind: "emote", text: "leans in as if sharing a secret." },
    { kind: "say", text: "Now, there was a farm lad, no more than a pitchfork and a good heart, who went to see for himself." },
    { kind: "say", text: "And here the tellers disagree, as tellers always do, on just how he met the beast." },
    { kind: "choice", text: "How did the farm lad face Hogger?",
      options: ["Bravely, sword first", "Cleverly, with a trap", "He ran, and lived to tell it"] },
  ];
  const BRANCH = [
    { kind: "say", text: "He marched up that hill with a borrowed sword and a borrowed hat, and he lost both." },
    { kind: "emote", text: "pats the top of their head, mourning a hat that never existed." },
    { kind: "say", text: "Hogger laughed so hard the whole pack joined in, and the lad walked home alive and wiser." },
  ];

  const SHEET = [
    { heading: "Names", text: "Hogger, the gnoll who led the Riverpaw pack.\nMarshal Dughan, who keeps order at Goldshire.\nThe farm lad, an invented figure of the tale." },
    { heading: "Places", text: "Hogger Hill, in the southwest of Elwynn Forest.\nGoldshire, the village at the heart of the forest.\nThe Lion's Pride Inn, where travellers swap stories." },
    { heading: "If asked...", text: "Is Hogger real? \"As real as the bounty on him.\"\nWho paid the bounty? \"The marshals of Stormwind, through Marshal Dughan.\"" },
  ];

  const fmt = (s, ...a) => { let i = 0; return s.replace(/%[ds]/g, () => a[i++]); };
  const bytes = (s) => new TextEncoder().encode(s).length;
  const sendable = (r) => r.kind === "say" || r.kind === "emote" || r.kind === "anim";

  function el(tag, cls, text) {
    const e = document.createElement(tag);
    if (cls) e.className = cls;
    if (text != null) e.textContent = text;
    return e;
  }

  /* createPrompter(host, { chat, withSheet }) -> api */
  window.LMTYAS_Mock = function createPrompter(host, opts) {
    opts = opts || {};
    const st = { rows: MAIN.map((r) => ({ ...r })), cur: 0, picked: null, editing: false, sheet: !!opts.withSheet };

    const wrap = el("div", "lm-dock");
    const win = el("div", "lm-win");
    const title = el("div", "lm-title");
    title.append(el("span", "lm-title-text", "Let Me Tell You A Story"));
    const close = el("button", "lm-close", "×");
    close.title = "Close (Esc)";
    title.append(close);

    const header = el("div", "lm-header");
    const story = el("span", "lm-story", "Hogger of the Riverpaw");
    const bgBtn = el("button", "lm-btn lm-btn-small", "Background");
    const libBtn = el("button", "lm-btn lm-btn-small", "Library");
    const counter = el("span", "lm-counter");
    header.append(story, bgBtn, libBtn, counter);

    const list = el("div", "lm-list");
    const buttons = el("div", "lm-buttons");
    const prev = el("button", "lm-btn lm-nav", "<");
    const send = el("button", "lm-btn lm-primary", "Send next line");
    const skip = el("button", "lm-btn lm-nav", ">");
    const spacer = el("span", "lm-spacer");
    const restart = el("button", "lm-btn", "Restart story");
    buttons.append(prev, send, skip, spacer, restart);
    const status = el("div", "lm-status", COPY.ready);
    const grip = el("div", "lm-grip");
    win.append(title, header, list, buttons, status, grip);

    const sheet = el("div", "lm-win lm-sheet");
    const sTitle = el("div", "lm-title");
    sTitle.append(el("span", "lm-title-text", "Background"));
    const sClose = el("button", "lm-close", "×");
    sTitle.append(sClose);
    const sBody = el("div", "lm-sheet-body");
    SHEET.forEach((s) => {
      sBody.append(el("div", "lm-sheet-h", s.heading));
      s.text.split("\n").forEach((t) => sBody.append(el("div", "lm-sheet-line", t)));
    });
    sheet.append(sTitle, sBody);

    wrap.append(win, sheet);
    host.append(wrap);

    let chat = opts.chat || null;
    function toChat(r, text) {
      if (!chat) return;
      const line = el("div", "lm-chat-line");
      if (r.kind === "say") { line.textContent = "[" + NAME + "] says: " + text; line.style.color = "var(--chat-say)"; }
      else if (r.kind === "emote") { line.textContent = NAME + " " + text; line.style.color = "var(--chat-emote)"; }
      else { line.textContent = NAME + " points."; line.style.color = "var(--chat-emote)"; }
      chat.append(line);
      while (chat.children.length > 7) chat.firstChild.remove();
    }

    const totalSendable = () => st.rows.filter(sendable).length;
    const posOf = (i) => st.rows.slice(0, i + 1).filter(sendable).length;
    function setStatus(t, kind) { status.textContent = t; status.dataset.kind = kind || ""; }

    function phase(i) {
      if (i < st.cur) {
        // D-07a: the run of notes right before the current line stays undimmed
        let j = i, allNotes = true;
        for (; j < st.cur; j++) if (st.rows[j].kind !== "note") { allNotes = false; break; }
        return allNotes ? "note-run" : "sent";
      }
      return i === st.cur ? "current" : "upcoming";
    }

    function render() {
      list.innerHTML = "";
      let curEl = null;
      st.rows.forEach((r, i) => {
        const ph = phase(i);
        const row = el("div", "lm-row kind-" + r.kind + " ph-" + ph);
        row.append(el("span", "lm-badge", BADGE[r.kind]));
        const txt = el("span", "lm-text", r.kind === "choice" && st.picked != null
          ? r.text + "  -> " + r.options[st.picked] : r.text);
        row.append(txt);
        if (r.edited) row.append(el("span", "lm-flag", "(edited)"));
        if (ph === "current" && (r.kind === "say" || r.kind === "emote")) {
          const eb = el("button", "lm-btn lm-edit", "Edit");
          eb.onclick = (e) => { e.stopPropagation(); startEdit(row, txt, r); };
          row.append(eb);
        }
        row.onclick = () => { if (r.kind !== "choice") { st.cur = i; skipNotes(); setStatus(fmt("Now at line %d. Nothing was sent.", posOf(st.cur))); render(); } };
        list.append(row);
        if (ph === "current") curEl = row;
        if (r.kind === "choice" && ph === "current" && st.picked == null) {
          r.options.forEach((o, k) => {
            const opt = el("div", "lm-row lm-option");
            opt.append(el("span", "lm-badge", String(k + 1)), el("span", "lm-text", (k + 1) + ". " + o));
            opt.onclick = () => pick(k);
            list.append(opt);
          });
        }
      });
      const cr = st.rows[st.cur];
      const done = st.cur >= st.rows.length;
      counter.textContent = (done ? totalSendable() : posOf(st.cur)) + " / " + totalSendable() + (st.picked == null ? "+" : "");
      send.textContent = done ? "Story finished" : cr && cr.kind === "choice" && st.picked == null ? "Pick an option" : "Send next line";
      send.disabled = done;
      sheet.style.display = st.sheet ? "" : "none";
      bgBtn.classList.toggle("on", st.sheet);
      if (curEl) {
        const top = curEl.offsetTop - list.clientHeight * 0.33;
        list.scrollTo({ top: Math.max(top, 0), behavior: "smooth" });
      }
    }

    function skipNotes() { while (st.cur < st.rows.length && st.rows[st.cur].kind === "note") st.cur++; }

    function pick(k) {
      st.picked = k;
      const at = st.cur;
      st.rows.splice(at + 1, 0, ...BRANCH.map((r) => ({ ...r })));
      st.cur = at + 1;
      setStatus(fmt(COPY.picked, k + 1, st.rows[at].options[k]));
      render();
    }

    function startEdit(row, txt, r) {
      if (st.editing) return;
      st.editing = true;
      const box = el("textarea", "lm-editbox");
      box.value = r.text;
      const cnt = el("span", "lm-flag lm-count");
      const upd = () => { const b = bytes(box.value); cnt.textContent = b + " / 255"; cnt.dataset.over = b > 255 ? "1" : ""; };
      box.oninput = upd; upd();
      box.onkeydown = (e) => {
        if (e.key === "Enter") {
          e.preventDefault();
          if (bytes(box.value) > 255) { setStatus(fmt(COPY.editTooLong, bytes(box.value)), "error"); return; }
          r.text = box.value; r.edited = true; st.editing = false; setStatus(COPY.editKept); render();
        } else if (e.key === "Escape") { st.editing = false; render(); }
        e.stopPropagation();
      };
      txt.replaceWith(box);
      row.querySelector(".lm-edit").remove();
      row.append(cnt);
      box.focus();
      row.onclick = null;
    }

    function sendNext() {
      if (st.editing) return;
      skipNotes();
      const r = st.rows[st.cur];
      if (!r) { setStatus(COPY.finished, "finished"); return; }
      if (r.kind === "choice") {
        if (st.picked == null) { setStatus("Pick an option first (Choose option 1-9, or click it).", "warning"); return; }
      }
      toChat(r, r.text);
      const n = posOf(st.cur);
      send.classList.add("pressed"); setTimeout(() => send.classList.remove("pressed"), 120);
      st.cur++;
      skipNotesForDisplay();
      if (st.cur >= st.rows.length) setStatus(COPY.finished, "finished");
      else setStatus(fmt(COPY.sent, n, r.kind.toUpperCase()));
      render();
    }
    // Keep notes visible (undimmed) before the next sendable line instead of skipping past them visually.
    function skipNotesForDisplay() {
      let j = st.cur;
      while (j < st.rows.length && st.rows[j].kind === "note") j++;
      st.cur = j;
    }

    send.onclick = sendNext;
    prev.onclick = () => {
      let j = st.cur - 1;
      while (j >= 0 && !sendable(st.rows[j]) && st.rows[j].kind !== "choice") j--;
      if (j < 0) { setStatus(COPY.atStart, "warning"); return; }
      st.cur = j; setStatus(fmt(COPY.movedBack, posOf(j))); render();
    };
    skip.onclick = () => {
      if (st.cur >= st.rows.length) return;
      st.cur++; skipNotesForDisplay(); setStatus(fmt(COPY.skipped, Math.min(posOf(st.cur), totalSendable()))); render();
    };
    restart.onclick = () => {
      if (!confirm("Restart from line 1?")) return;
      st.rows = MAIN.map((r) => ({ ...r })); st.cur = 0; st.picked = null; skipNotesForDisplay();
      setStatus(COPY.restarted); render();
    };
    bgBtn.onclick = () => { st.sheet = !st.sheet; render(); };
    sClose.onclick = () => { st.sheet = false; render(); };
    close.onclick = () => { win.classList.add("closing"); setTimeout(() => win.classList.remove("closing"), 400); };
    libBtn.onclick = () => setStatus("(Library opens here; see sketch 004.)");

    skipNotesForDisplay();
    render();
    return {
      win, sheet, sendNext, render,
      pickKey(k) { const r = st.rows[st.cur]; if (r && r.kind === "choice" && st.picked == null && r.options[k]) pick(k); },
      setChat(c) { chat = c; },
      setSheet(on) { st.sheet = !!on; render(); },
    };
  };
})();

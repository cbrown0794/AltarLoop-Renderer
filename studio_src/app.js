/* Altar Loops storefront. Plain JS, no build step. Each page sets <body data-page="..."> and this file does the rest. */
(function () {
  "use strict";
  var page = document.body.dataset.page;
  var PACKS = false;   // no packs at launch (Matthew, 2026-11-12): the library, pack pages and single-pack sales are off; true brings them back
  if (!PACKS && (page === "library" || page === "pack")) { location.replace("/studio"); return; }
  // Library filter tags come from site.json ("filters" = the chips, "tags" = which chips each pack belongs to).
  var SITE = { filters: [], tags: {} };
  function tags(p) { return (SITE.tags && SITE.tags[p.slug]) || [p.family]; }
  // Everyday color words for the loop palette names, so a search for "purple" or "blue" finds them.
  var COLOR_WORDS = {
    abyss: "blue dark navy", amber: "orange gold yellow warm", aurora: "green teal purple", bioluminescent: "blue teal green",
    chrome: "silver grey gray white", cobalt: "blue", copper: "orange brown warm", crimson: "red", dusk: "purple orange pink warm",
    ember: "orange red warm", emerald: "green", flame: "orange red warm", gilded: "gold yellow warm", glacier: "blue white ice cool",
    gold: "yellow warm", ice: "blue white cool", indigo: "blue purple", infrared: "red", jade: "green", lapis: "blue",
    magenta: "pink purple", midnight: "blue dark navy", mono: "black white grey gray", neon: "bright", night: "dark blue",
    nordic: "blue white cool", orchid: "purple pink", oxblood: "red dark", pink: "rose", plum: "purple", rose: "pink",
    rosewater: "pink", saffron: "orange yellow warm", sea: "blue teal", silver: "grey gray white", steel: "blue grey gray",
    sunset: "orange pink warm", teal: "blue green", tide: "blue teal", ultraviolet: "purple violet", verdant: "green", violet: "purple"
  };
  function colorWords(label) {
    return label.toLowerCase().split(/[^a-z]+/).map(function (w) { return COLOR_WORDS[w] || ""; }).join(" ");
  }
  function tagLabel(id) { var f = (SITE.filters || []).filter(function (x) { return x.id === id; })[0]; return f ? f.label : id; }
  // Errors on the page go to /api/client-error (then to Sentry when the site has a DSN). Message and position only: no
  // query strings, no cookies, nothing typed into a form. At most a few per visit.
  (function () {
    var sent = 0;
    window.addEventListener("error", function (e) {
      if (!e || !e.message || window.AL_PREVIEW) return;
      // not ours and not readable: masked cross-origin errors, browser extensions, wallet injections
      var src = String(e.filename || ""); if ((/^Script error\.?$/i.test(e.message) && !src) || /-extension:|^webkit-masked-url:|^iabjs:/i.test(src) || /ethereum/.test(e.message)) return;
      if (sent++ > 4) return;
      try {
        var eid = (crypto.randomUUID ? crypto.randomUUID() : String(Math.random()).slice(2) + Date.now()).replace(/[^0-9a-f]/gi, "").toLowerCase().padEnd(32, "0").slice(0, 32);
        try { sessionStorage.setItem("al_last_error", JSON.stringify({ id: eid, at: Date.now(), page: location.pathname })); } catch (er2) {}
        var body = JSON.stringify({ id: eid, message: String(e.message).slice(0, 500), source: String(e.filename || "").replace(/\?.*$/, ""), line: e.lineno || 0, col: e.colno || 0,
          stack: e.error && e.error.stack ? String(e.error.stack).slice(0, 1500) : "", page: location.pathname, release: (document.querySelector('script[src*="app.js?v="]') || {}).src ? document.querySelector('script[src*="app.js?v="]').src.split("v=")[1] : "" });
        if (navigator.sendBeacon) navigator.sendBeacon("/api/client-error", new Blob([body], { type: "application/json" }));
        else fetch("/api/client-error", { method: "POST", headers: { "content-type": "application/json" }, body: body, keepalive: true });
      } catch (er) {}
    });
  })();
  var canHover = window.matchMedia("(hover: hover)").matches;
  // Motion: the system's "reduce motion" setting, or the visitor's own choice with the Pause motion button (WCAG 2.2.2).
  var motionOff = false; try { motionOff = localStorage.getItem("al_motion") === "off"; } catch (e) {}
  var reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches || motionOff;
  var qs = new URLSearchParams(location.search);
  // Share-preview build (scripts/build_share.py): no server, so no sign-in, checkout or form sending.
  var PREVIEW = !!window.AL_PREVIEW;
  var PREVIEW_MSG = "Preview only: checkout opens when the site launches.";
  // Pre-launch: /api/me reports SALES_OPEN from wrangler.toml. Stays closed if that call fails.
  var SALES_OPEN = false, WAIVER_BOX = true;
  var SPECIAL = null;
  // Altar Live is off the site until its January announcement (Matthew, 2026-11-22). Flip this to true then (and LIVE_PUBLIC in lib/live-strip.js, which strips it server-side): it brings back the
  // home section, the plans add-on and calculator row, the comparison rows, the footer links, the changelog lines and the hints.
  var LIVE_PUBLIC = false;
  function hideLive() {
    if (LIVE_PUBLIC) return;
    document.querySelectorAll("[data-live]").forEach(function (el) { el.remove(); });
    document.querySelectorAll("[data-nolive]").forEach(function (el) { el.removeAttribute("hidden"); });
    if (/^\/changelog/.test(location.pathname)) {
      document.querySelectorAll(".rel li, .rel p.note").forEach(function (el) { if (/altar live|\bLive\b/.test(el.textContent)) el.remove(); });   // in release notes a capital Live is the product
      document.querySelectorAll(".rel").forEach(function (r) { if (!r.querySelector("li")) r.remove(); });
    }
    if (/^\/studio/.test(location.pathname)) {
      var fix = function (t) { return t.replace(/ and Altar Live/g, "").replace(/Altar Render \/ Altar Live/g, "Altar Render").replace(/Altar Render or Altar Live/g, "Altar Render").replace(/ and in Altar Live/g, "").replace(/here and in Altar Live/g, "here").replace(/ or into Altar Live/g, ""); };
      document.querySelectorAll(".vid-note, .pane-hint").forEach(function (el) { if (/Altar Live/.test(el.textContent)) el.textContent = fix(el.textContent); });
      var msg = document.getElementById("studio-msg");
      if (msg && window.MutationObserver) new MutationObserver(function () { if (/Altar Live/.test(msg.textContent)) msg.textContent = fix(msg.textContent); }).observe(msg, { childList: true, characterData: true, subtree: true });
    }
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", hideLive); else hideLive();
  var SOON_BTN = '<button class="btn" type="button" disabled>Available Monday, Nov 30</button>';   // plans open Monday, Nov 30 (Matthew 2026-11-24)

  /* ---------- helpers ---------- */
  function $(sel, root) { return (root || document).querySelector(sel); }
  function esc(s) { return String(s == null ? "" : s).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); }
  function nn(n) { return (n < 10 ? "0" : "") + n; }
  function poster(slug, n) { return "/p/" + slug + "/" + nn(n) + ".jpg"; }
  function preview(slug, n) { return "/p/" + slug + "/" + nn(n) + ".mp4"; }
  function money(n) { return "$" + Number(n).toLocaleString("en-US"); }   // prices show before launch; buying opens at launch
  // big prices: the display face's "$" is a thin S, so the sign is set in the sans face, small and raised
  function bigMoney(n) { return '<span class="cur">$</span>' + Number(n).toLocaleString("en-US"); }
  var PAYING = false;   // an existing paying customer (a Stripe Render plan): can change plans and add Live before launch
  function size(b) { return b >= 1e9 ? (b / 1e9).toFixed(1) + " GB" : Math.max(1, Math.round(b / 1e6)) + " MB"; }
  function dlUrl(key) { return "/dl/" + key.split("/").map(encodeURIComponent).join("/"); }
  function toast(msg) {
    var t = document.createElement("div");
    t.className = "toast"; t.setAttribute("aria-hidden", "true"); t.textContent = msg;
    document.body.appendChild(t); announce(msg);
    setTimeout(function () { t.remove(); }, 4200);
  }
  // Screen readers: one polite live region made at page load; messages written to it are read out.
  var LIVE = null;
  function announce(msg) { if (!LIVE) return; LIVE.textContent = ""; setTimeout(function () { LIVE.textContent = msg; }, 60); }
  window.alAnnounce = announce;
  // Skip link, live region and the Pause motion button, on every page.
  (function chrome() {
    if (!document.body) { document.addEventListener("DOMContentLoaded", chrome); return; }
    var main = document.querySelector("main") || document.querySelector("[data-main]");
    if (main) {
      if (!main.id) main.id = "main"; if (!main.hasAttribute("tabindex")) main.setAttribute("tabindex", "-1");
      var skip = document.createElement("a"); skip.className = "skip-link"; skip.href = "#" + main.id; skip.textContent = "Skip to content";
      document.body.insertBefore(skip, document.body.firstChild);
    }
    LIVE = document.createElement("div"); LIVE.className = "sr-only"; LIVE.setAttribute("role", "status"); LIVE.setAttribute("aria-live", "polite");
    document.body.appendChild(LIVE);
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;   // nothing moves on its own: no control needed
    // Pause motion (WCAG 2.2.2), in three places instead of a floating button (Matthew, 2026-11-25): next to Skip to content
    // for keyboard and screen-reader users (shows on Tab), as the play/pause button of the home page's preview, and in the footer.
    function toggleMotion() {
      motionOff = !motionOff; try { if (motionOff) localStorage.setItem("al_motion", "off"); else localStorage.removeItem("al_motion"); } catch (e) {}
      if (motionOff && !document.querySelector("canvas")) {   // stop what's moving now; the choice also holds on the next pages
        reduceMotion = true; document.querySelectorAll("video").forEach(function (v) { v.pause(); }); drawMotion(); announce("Motion paused"); return;
      }
      location.reload();   // starting again (or a live canvas): the page sets itself up for the new choice
    }
    window.__alMotion = { toggle: toggleMotion, off: function () { return motionOff; } };
    function drawMotion() {
      document.querySelectorAll("[data-motion]").forEach(function (b) {
        b.setAttribute("aria-pressed", motionOff ? "true" : "false");
        if (b.classList.contains("srv-play")) { b.setAttribute("aria-label", motionOff ? "Play motion" : "Pause motion"); b.classList.toggle("is-paused", motionOff); }
        else b.textContent = motionOff ? "Play motion" : "Pause motion";
      });
    }
    window.__alDrawMotion = drawMotion;
    var mb = document.createElement("button"); mb.type = "button"; mb.className = "skip-link motion-skip"; mb.setAttribute("data-motion", "");
    mb.addEventListener("click", toggleMotion);
    var sk = document.querySelector(".skip-link"); document.body.insertBefore(mb, sk ? sk.nextSibling : document.body.firstChild);
    var sp = document.querySelector("span.srv-play");
    if (sp) { var pb = document.createElement("button"); pb.type = "button"; pb.className = "srv-play"; pb.setAttribute("data-motion", ""); pb.addEventListener("click", toggleMotion); sp.parentNode.replaceChild(pb, sp); }
    document.addEventListener("click", function (e) { var f = e.target.closest && e.target.closest(".foot-motion"); if (f) toggleMotion(); });
    drawMotion();
  })();
  var CLERK = null;   // {pk, fapi} when the site signs in with Clerk (set from /api/me); null = emailed-code sign-in
  function getJSON(url) { return fetch(url, { credentials: "same-origin" }).then(function (r) { if (!r.ok) throw new Error(r.status); return r.json(); }); }
  function post(url, body) {
    return fetch(url, { method: "POST", credentials: "same-origin", headers: { "content-type": "application/json" }, body: JSON.stringify(body || {}) })
      .then(function (r) { return r.json().catch(function () { return {}; }).then(function (d) { if (!r.ok) { var er = new Error(d.error || "Something went wrong. Try again."); er.data = d; throw er; } return d; }); });
  }

  // Email verification after sign-up (Matthew, 2026-11-25): sign-up is instant; Clerk emails a 6-digit code, and buying needs it.
  var CLERK_JS = "@clerk/clerk-js@6.40.1/dist/clerk.browser.js", CLERK_UI = "@clerk/ui@1.41.2/dist/ui.browser.js";
  function clerkHeadless() {
    if (window.Clerk && window.Clerk.loaded) return Promise.resolve(window.Clerk);
    return getJSON("/api/me").then(function (m) {
      if (!m.clerk) throw new Error("Sign-in is unavailable right now.");
      var base = "https://" + m.clerk.fapi + "/npm/";
      function load(src, attrs) { return new Promise(function (ok, bad) { var sc = document.createElement("script"); sc.src = src; sc.async = true; sc.crossOrigin = "anonymous";
        Object.keys(attrs || {}).forEach(function (k) { sc.setAttribute(k, attrs[k]); }); sc.onload = ok; sc.onerror = function () { bad(new Error("Couldn't reach sign-in. Check your connection.")); }; document.head.appendChild(sc); }); }
      return load(base + CLERK_UI).then(function () { return load(base + CLERK_JS, { "data-clerk-publishable-key": m.clerk.pk }); })
        .then(function () { return window.Clerk.load({ ui: { ClerkUI: window.__internal_ClerkUICtor } }); }).then(function () { return window.Clerk; });
    });
  }
  function sendCode(C) {
    var em = C.user && C.user.primaryEmailAddress;
    if (!em) return Promise.reject(new Error("Sign out and sign in again, then verify."));
    return em.prepareVerification({ strategy: "email_code" });
  }
  // a code box inside `host`; send: email a code straight away; done(): after the code is accepted and the session refreshed
  function verifyBox(host, send, done) {
    host.innerHTML = '<div class="verify-box" style="display:flex;flex-direction:column;gap:10px">' +
      '<p class="auth-sub" style="margin:0" data-v-msg>' + (send ? "Sending a 6-digit code to your email…" : "Verify your email to buy plans and packs.") + '</p>' +
      '<div style="display:flex;gap:8px;flex-wrap:wrap"><input inputmode="numeric" autocomplete="one-time-code" maxlength="6" placeholder="6-digit code" data-v-code style="font:inherit;font-size:18px;letter-spacing:.2em;width:9em;padding:8px 10px;border-radius:10px;border:1px solid #6f6875;background:#1c1920;color:#ece5da">' +
      '<button class="btn primary" type="button" data-v-go>Verify</button></div>' +
      '<p class="auth-foot" style="margin:0"><button type="button" class="linkish" data-v-send>' + (send ? "Send a new code" : "Email me a code") + '</button> · check your spam folder too.</p></div>';
    var msg = host.querySelector("[data-v-msg]"), inp = host.querySelector("[data-v-code]"), go = host.querySelector("[data-v-go]"), C = null;
    function ready() { return C ? Promise.resolve(C) : clerkHeadless().then(function (c) { C = c; return c; }); }
    function doSend() { msg.textContent = "Sending a 6-digit code to your email…";
      return ready().then(sendCode).then(function () { msg.textContent = "We've emailed you a 6-digit code. Enter it here."; inp.focus(); })
        .catch(function (e) { msg.textContent = (e.errors && e.errors[0] && e.errors[0].longMessage) || e.message; }); }
    host.querySelector("[data-v-send]").addEventListener("click", doSend);
    go.addEventListener("click", function () {
      var code = inp.value.replace(/\D/g, ""); if (code.length !== 6) { msg.textContent = "Enter the 6 digits from the email."; return; }
      go.classList.add("busy");
      ready().then(function (c) { return c.user.primaryEmailAddress.attemptVerification({ code: code }).then(function () { return c.session.getToken({ skipCache: true }); }); })
        .then(function (token) { return post("/api/auth/clerk", { token: token }); })
        .then(function () { msg.textContent = "Verified. Thank you!"; done && done(); })
        .catch(function (e) { go.classList.remove("busy"); msg.textContent = (e.errors && e.errors[0] && e.errors[0].longMessage) || e.message; });
    });
    inp.addEventListener("keydown", function (e) { if (e.key === "Enter") go.click(); });
    if (send) doSend();
  }
  function verifyDialog(done) {
    var d = document.createElement("dialog"); d.className = "consent";
    d.innerHTML = '<h2 style="margin-top:0">Verify your email</h2><div data-host></div><p style="margin:12px 0 0"><button class="btn" type="button" data-x>Not now</button></p>';
    document.body.appendChild(d); d.querySelector("[data-x]").addEventListener("click", function () { d.close(); d.remove(); });
    verifyBox(d.querySelector("[data-host]"), true, function () { setTimeout(function () { d.close(); d.remove(); done(); }, 600); });
    d.showModal();
  }

  // Same content stamp as this script's own ?v= (set by scripts/deploy.py), so data files are never served stale.
  var VER = ((document.currentScript && document.currentScript.src.match(/[?&]v=([0-9a-f]+)/)) || [])[1] || "";
  (function () { var c = document.createElement("script"); c.src = "/consent.js?v=" + VER; c.defer = true; document.head.appendChild(c); })();   // cookie notice + Meta Pixel (public/consent.js)
  // the home page's counts follow the built Studio (public/counts.json, written at deploy by scripts/site-counts.mjs)
  if (document.querySelector("[data-count]")) getJSON("/counts.json" + (VER ? "?v=" + VER : "")).then(function (c) {
    document.querySelectorAll("[data-count]").forEach(function (el) { var v = c && c[el.getAttribute("data-count")]; if (v > 0) el.textContent = Number(v).toLocaleString("en-US"); });
  }).catch(function () {});
  var data = Promise.all([
    getJSON("/catalog.json" + (VER ? "?v=" + VER : "")).catch(function () { return { packs: [] }; }),
    getJSON("/site.json" + (VER ? "?v=" + VER : "")),
    (PREVIEW ? Promise.reject() : getJSON("/api/me")).catch(function () { return { email: null, plan: null, packs: [], offline: true }; })
  ]).then(function (r) {
    CLERK = (r[2] && r[2].clerk) || null;
    // An invite started but not claimed (Lucas 2026-11-16: the sign-up finished somewhere else and the claim never ran):
    // once signed in, any page goes back to the invite, which sends the saved answers. Forgotten after a day.
    try { var pend = JSON.parse(localStorage.getItem("al_invite") || "null");
      if (pend && r[2] && r[2].email && !r[2].plan && Date.now() - pend.t < 864e5 && /^[A-Z0-9-]{6,40}$/.test(pend.code) && !/^\/redeem\//.test(location.pathname)) { location.replace("/redeem/" + pend.code); return new Promise(function () {}); }
      if (pend && (Date.now() - pend.t >= 864e5 || (r[2] && r[2].plan))) localStorage.removeItem("al_invite");
    } catch (e) {}
    PAYING = !!(r[2] && r[2].render && /^sub_/.test(r[2].render.subId || ""));
    // site.json "lineup" picks which packs the site shows, in order. Without it, every pack in the catalog shows.
    var packs = r[0].packs || [], lineup = r[1].lineup;
    if (lineup && lineup.length) {
      packs = lineup.map(function (slug) { return packs.filter(function (p) { return p.slug === slug; })[0]; }).filter(Boolean);
    }
    SITE = r[1];
    SALES_OPEN = r[2].salesOpen === true;
    WAIVER_BOX = r[2].waiverBox !== false;   // EU/EEA/UK buyers (and unknown locations) get the 14-day waiver box at checkout
    // Launch special (Matthew 2026-11-24): Pro $500 and Max $750 on Nov 30 – Dec 1 (Eastern), Basic unchanged. Inside the window
    // each plan keeps its list price as .was and shows the special as its price everywhere (cards, totals, buttons, table).
    // ?special=1 previews it outside the window. Checkout applies the matching discount on the server (functions/api/checkout.js).
    var ls = r[1].launchSpecial, now = Date.now();
    SPECIAL = ls && (/[?&]special=1/.test(location.search) || (now >= Date.parse(ls.from) && now < Date.parse(ls.until))) ? ls : null;
    if (SPECIAL) Object.keys(SPECIAL.prices).forEach(function (k) { var pl = r[1].plans[k]; if (pl && !pl.was) { pl.was = pl.price; pl.price = SPECIAL.prices[k]; } });
    return { catalog: packs, site: r[1], me: r[2] };
  });

  function owns(me, slug, format) {
    if (!me || !me.email) return false;
    if (me.render || me.plan) return true;        // every Render plan: every pack, every format
    return me.packs.indexOf(slug) >= 0;
  }

  function checkout(kind, extra, btn) {
    if (PREVIEW) { toast(PREVIEW_MSG); return Promise.resolve(); }
    if (!SALES_OPEN && !(PAYING && (kind === "live" || kind === "livepro" || kind === "seat"))) { toast("Plans open Monday, Nov 30."); return Promise.resolve(); }
    return askConsent().then(function (ok) {
      if (!ok) return;
      if (btn) btn.classList.add("busy");
      var body = Object.assign({ kind: kind, agree: true, start: WAIVER_BOX, terms: TERMS_VERSION }, extra || {});
      return post("/api/checkout", body).then(function (d) { location.href = d.url; })
        .catch(function (e) {
          if (btn) btn.classList.remove("busy");
          if (e.data && e.data.verify) return verifyDialog(function () { checkout(kind, extra, btn); });
          toast(e.message);
        });
    });
  }
  // The version of /legal the buyer agreed to (its "Last updated" date); the server stores it with the order.
  var TERMS_VERSION = "2026-11-27";   // plan licence: up to 3 campuses (Max 5), 3/5 Render computers (Matthew 2026-11-25; Max 5 campuses 2026-11-27)
  function askConsent() {
    return new Promise(function (resolve) {
      var d = document.createElement("dialog"); d.className = "consent"; d.setAttribute("aria-labelledby", "consent-h");
      d.innerHTML = '<form method="dialog"><h2 id="consent-h">Before you pay</h2>' +
        '<label class="consent-row" for="consent-terms"><input type="checkbox" id="consent-terms" required><span>I agree to the <a href="/legal#terms" target="_blank" rel="noopener">Terms</a>, the <a href="/license" target="_blank" rel="noopener">License</a> and the <a href="/legal#privacy" target="_blank" rel="noopener">Privacy policy</a>. I understand Altar Loops is in public beta and features may change. A membership renews each year until I cancel.</span></label>' +
        (WAIVER_BOX ? '<label class="consent-row" for="consent-start"><input type="checkbox" id="consent-start" required><span>I want access to start right away. If I\'m buying as a consumer in the EU or the UK, I understand I give up my 14-day right to cancel once it starts.</span></label>' : "") +
        '<div class="ctas"><button class="btn" type="button" id="consent-no">Cancel</button><button class="btn primary" type="submit" id="consent-yes">Continue to payment</button></div></form>';
      document.body.appendChild(d);
      function done(ok) { if (d.open && d.close) d.close(); d.remove(); resolve(ok); }
      d.querySelector("#consent-no").addEventListener("click", function () { done(false); });
      d.querySelector("form").addEventListener("submit", function (e) { e.preventDefault(); done(true); });
      d.addEventListener("cancel", function (e) { e.preventDefault(); done(false); });
      if (d.showModal) d.showModal(); else d.setAttribute("open", "");
    });
  }

  /* ---------- header + footer on every page ---------- */
  // The last signed-in header is remembered in this browser so the first paint already shows My Altar
  // (no Sign in flash); /api/me then confirms or clears it.
  var HEAD_KEY = "al_head";
  function cachedMe() { try { var c = JSON.parse(localStorage.getItem(HEAD_KEY) || "null"); return c && c.email ? c : null; } catch (e) { return null; } }
  function rememberMe(me) {
    try {
      if (me && me.email) localStorage.setItem(HEAD_KEY, JSON.stringify({ email: me.email, plan: me.plan && me.plan.tier ? { tier: me.plan.tier } : null, packs: new Array((me.packs || []).length), billing: !!me.billing }));
      else localStorage.removeItem(HEAD_KEY);
    } catch (e) {}
  }
  function header(me) {
    var head = $("#site-head");
    if (head) {
      var signedIn = me && me.email;
      head.className = "site-head";
      head.innerHTML =
        (SPECIAL ? '<div class="beta-bar special-bar"><span><b>' + esc(SPECIAL.label) + ':</b> Pro <s>' + money(SITE.plans.premium.was) + '</s> ' + money(SITE.plans.premium.price) + ' and Max <s>' + money(SITE.plans.max.was) + '</s> ' + money(SITE.plans.max.price) + ' for your first year when you sign up by Dec 10.' + (SALES_OPEN ? '' : ' Plans open Monday, Nov 30.') + '</span><span class="bb-links"><a href="/plans">See plans</a></span></div>' : "") +
        (SALES_OPEN || PREVIEW || SPECIAL ? "" : '<div class="beta-bar"><span><b>The Studio is open.</b> Make a free account and start designing<span class="bb-x">; purchases open Monday, Nov 30</span>.</span>' +
          '<span class="bb-links">' + (page === "signin" ? "" : '<a href="/signin?next=%2Fstudio">Sign up here for free access</a>') + (page === "studio" ? "" : '<a href="/studio">Open the Studio</a>') + "</span></div>") +
        '<div class="wrap">' +
          '<a class="wordmark" href="/" aria-label="Altar Loops home"><img class="logo" src="/brand/logo-header.png?v=' + VER + '" alt="Altar Loops" width="632" height="127">' +
            (PREVIEW ? '<span class="label preview-tag">Preview</span>' : '<span class="label preview-tag beta-tag" title="Altar Loops is in public beta">Public beta</span>') + "</a>" +
          '<nav class="nav" aria-label="Main">' +
            '<a href="/studio"' + (page === "studio" ? ' aria-current="page"' : "") + '>Studio</a>' +
            (LIVE_PUBLIC ? '<a href="/live"' + (page === "live" ? ' aria-current="page"' : "") + '>Live</a>' : "") +
            (PACKS ? '<a href="/library"' + (page === "library" ? ' aria-current="page"' : "") + '>Library</a>' : "") +
            '<a href="/community"' + (page === "community" ? ' aria-current="page"' : "") + '>Community</a>' +
            '<a href="/plans"' + (page === "plans" ? ' aria-current="page"' : "") + '>Plans</a>' +
            '<a href="/custom"' + (page === "custom" ? ' aria-current="page"' : "") + '>Custom</a>' +
            '<a href="/license"' + (page === "license" ? ' aria-current="page"' : "") + '>License</a>' +
            (signedIn ? acctMenu(me)
              : '<a class="nav-signin" href="/signin"' + (page === "signin" ? ' aria-current="page"' : "") + '>Sign in</a><a class="btn primary" href="/studio">Open the Studio</a>') +
            '<button class="nav-burger" type="button" aria-label="Menu" aria-expanded="false" aria-controls="m-menu"><span></span><span></span></button>' +
          "</nav>" +
        "</div>";
      mobileMenu(me, page);
      // the header is position: fixed, so pages pad by its real height (it is shorter on phones)
      var setHead = function () {
        var rs = document.documentElement.style, bar = head.querySelector(".beta-bar");
        rs.setProperty("--head-h", head.offsetHeight + "px");
        rs.setProperty("--bar-h", (bar ? bar.offsetHeight : 0) + "px");   // the home hero runs under the header, so it makes room for the banner
      };
      setHead(); window.addEventListener("resize", setHead);
    }
  }

  // Phones: the header's menu button opens this full-screen window (it lives on <body>: the header's blur would trap a fixed child)
  function mobileMenu(me, page) {
    var mm = document.getElementById("m-menu");
    if (!mm) { mm = document.createElement("div"); mm.id = "m-menu"; mm.className = "m-menu"; mm.hidden = true; mm.setAttribute("role", "dialog"); mm.setAttribute("aria-label", "Menu"); document.body.appendChild(mm); }
    var links = [["/", "Home", "home"], ["/studio", "Studio", "studio"], ["/songs", "Songs", "songs"],].concat(LIVE_PUBLIC ? [["/live", "Live", "live"]] : []).concat([["/library", "Library", "library"], ["/community", "Community", "community"], ["/plans", "Plans", "plans"], ["/custom", "Custom", "custom"], ["/license", "License", "license"]]);
    if (!PACKS) links = links.filter(function (l) { return l[2] !== "library"; });
    var signedIn = me && me.email, tier = signedIn && me.plan && me.plan.tier;
    mm.innerHTML = '<nav class="mm-links" aria-label="Pages">' + links.map(function (l, i) {
        return '<a href="' + l[0] + '"' + (page === l[2] ? ' aria-current="page"' : "") + '><span class="mm-n">' + (i < 9 ? "0" : "") + (i + 1) + "</span>" + l[1] + "</a>";
      }).join("") + "</nav>" +
      '<div class="mm-acct">' + (signedIn
        ? '<div class="mm-who"><span class="avatar" aria-hidden="true">' + esc(me.email.charAt(0).toUpperCase()) + '</span><span><b>' + esc(me.email) + '</b><small>' + (tier ? esc(tier) + " member" : (me.packs || []).length ? me.packs.length + " pack" + (me.packs.length === 1 ? "" : "s") : "No plan yet") + "</small></span></div>" +
          '<div class="mm-btns"><a class="btn primary" href="/account">My Altar</a>' + (me.billing ? '<button class="btn" type="button" data-portal>Billing</button>' : "") + '<button class="btn" type="button" data-logout>Sign out</button></div>'
        : '<div class="mm-btns"><a class="btn primary" href="/studio">Open the Studio</a><a class="btn" href="/signin">Sign in</a></div>') +
      "</div>";
  }
  function setMobileMenu(open) {
    var mm = document.getElementById("m-menu"), b = $(".nav-burger"); if (!mm || !b) return;
    if (open === (b.getAttribute("aria-expanded") === "true")) return;
    b.setAttribute("aria-expanded", open ? "true" : "false"); b.setAttribute("aria-label", open ? "Close menu" : "Menu");
    document.body.classList.toggle("m-open", open);
    if (open) { mm.hidden = false; requestAnimationFrame(function () { mm.classList.add("on"); }); }
    else { mm.classList.remove("on"); setTimeout(function () { if (!mm.classList.contains("on")) mm.hidden = true; }, 260); }
  }
  document.addEventListener("click", function (e) {
    if (!e.target.closest) return;
    if (e.target.closest(".nav-burger")) { setMobileMenu($(".nav-burger").getAttribute("aria-expanded") !== "true"); return; }
    if (e.target.closest(".m-menu a")) setMobileMenu(false);
    var pb = e.target.closest(".m-menu [data-portal]"); if (pb) openPortal(pb);
  });
  document.addEventListener("keydown", function (e) { if (e.key === "Escape" && document.body.classList.contains("m-open")) { setMobileMenu(false); var b = $(".nav-burger"); if (b) b.focus(); } });
  window.addEventListener("resize", function () { if (window.innerWidth > 720) setMobileMenu(false); });

  function acctMenu(me) {
    var tier = me.plan && me.plan.tier;
    return '<details class="acct-menu"><summary class="btn"><span class="avatar" aria-hidden="true">' + esc(me.email.charAt(0).toUpperCase()) + "</span>My Altar</summary>" +
      '<div class="menu" role="menu">' +
        '<div class="who"><span class="mono">' + esc(me.email) + '</span><span class="label">' +
          (tier ? esc(tier) + " member" : PACKS && me.packs.length ? me.packs.length + " pack" + (me.packs.length === 1 ? "" : "s") : "No plan yet") + "</span></div>" +
        '<a role="menuitem" href="/account">My Altar</a>' +
        (PACKS ? '<a role="menuitem" href="/library">Library</a>' : "") +
        (me.billing ? '<button role="menuitem" type="button" data-portal>Billing and receipts</button>' : "") +
        '<button role="menuitem" type="button" data-logout>Sign out</button>' +
      "</div></details>";
  }

  function signOut() {
    rememberMe(null);
    post("/api/auth/logout").then(function () { location.href = CLERK ? "/signin?signout=1" : "/"; }).catch(function (e) { toast(e.message); });
  }

  // Close the account menu on outside click or Escape.
  document.addEventListener("click", function (e) {
    var m = $(".acct-menu[open]");
    if (m && !m.contains(e.target)) m.removeAttribute("open");
    if (e.target.closest && e.target.closest("[data-logout]")) signOut();
    var pb = e.target.closest && e.target.closest(".acct-menu [data-portal]");
    if (pb) openPortal(pb);
  });
  document.addEventListener("keydown", function (e) {
    var m = $(".acct-menu[open]");
    if (e.key === "Escape" && m) { m.removeAttribute("open"); m.querySelector("summary").focus(); }
  });

  function footer(cat) {
    var foot = $("#site-foot");
    if (foot) {
      var packs = (cat || []).slice(0, 5);
      var col = function (title, links) {
        return '<nav class="foot-col" aria-label="' + title + '"><span class="label">' + title + "</span>" +
          links.map(function (l) { return '<a href="' + l[1] + '">' + esc(l[0]) + "</a>"; }).join("") + "</nav>";
      };
      foot.className = "site-foot";
      foot.innerHTML =
        '<div class="wrap foot-cta">' +
          '<span class="label">Altar Loops</span>' +
          "<h2>Ready for <em>Sunday?</em></h2>" +
          "<p>Seamless motion for every song in the set.</p>" +
          '<div class="ctas">' + (PACKS ? '<a class="btn primary" href="/library">Browse the library</a>' : '<a class="btn primary" href="/studio">Open the Studio</a>') + '<a class="btn" href="/plans">See plans</a></div>' +
        "</div>" +
        '<div class="wrap foot-grid">' +
          '<div class="foot-brand"><a href="/" aria-label="Altar Loops home"><img src="/brand/logo-header.png?v=' + VER + '" alt="Altar Loops" width="632" height="127"></a>' +
            "<p>Worship motion by Altar Loops. Abstract, seamless loops made for the room.</p></div>" +
          (PACKS ? col("Library", packs.map(function (p) { return [p.name, "/pack?p=" + encodeURIComponent(p.slug)]; }).concat([["All packs", "/library"]])) : col("Make", [["Altar Studio", "/studio"]].concat(LIVE_PUBLIC ? [["Altar Live", "/live"]] : []).concat([["Community", "/community"]]))) +
          col("Plans", (PACKS ? [["Single pack", "/plans"]] : []).concat([["Basic", "/plans"], ["Pro", "/plans"], ["Max", "/plans"]].concat(LIVE_PUBLIC ? [["Altar Live", "/plans"]] : []).concat([["Compare plans", "/plans#compare"]]))) +
          col("Custom work", (PACKS ? [["Custom screen sizes", "/custom#size"]] : []).concat([["Custom visuals", "/custom#visuals"]])) +
          col("Fine print", [["License", "/license"], ["Terms", "/legal#terms"], ["Refunds", "/legal#refunds"], ["Privacy", "/legal#privacy"], ["Accessibility", "/legal#accessibility"], ["What's new", "/changelog"], ["Help & feedback", "/feedback"], ["Report an issue", "/feedback?kind=Bug&app=Website"]].concat(window.__alAds ? [["Cookie settings", "#cookie-settings"]] : [])) +
        "</div>" +
        '<div class="wrap foot-bar"><span>© ' + new Date().getFullYear() + ' Altar Loops LLC · Public beta' + (window.__alMotion ? ' · <button type="button" class="foot-motion" data-motion>Pause motion</button>' : '') + '</span><span class="mono">Seamless · any size · ProRes · HAP · DXV</span></div>' +
        '<div class="wrap" style="display:block;padding-top:10px;font-size:.72rem;color:var(--ash)">NDI® is a registered trademark of Vizrt NDI AB (<a href="https://ndi.video">ndi.video</a>). ProPresenter, Resolume, DXV, Apple ProRes, Mac, Windows, grandMA, ATEM, Stream Deck, OBS and other product names belong to their owners. Altar Loops is not affiliated with or endorsed by them. Art-Net™ Designed by and Copyright Artistic Licence Holdings Ltd.</div>';
      if (window.__alDrawMotion) window.__alDrawMotion();
      // Footer background: the hero's ember Flow (already cached from the top of the page) as a quiet loop, loaded only as the footer comes near.
      var fv = document.createElement("video");
      fv.className = "foot-gl"; fv.muted = true; fv.loop = true; fv.playsInline = true; fv.preload = "none";
      fv.setAttribute("aria-hidden", "true"); fv.setAttribute("muted", ""); fv.poster = "/media/hero-flow.jpg";
      foot.insertBefore(fv, foot.firstChild);
      function startFoot() {
        if (fv.getAttribute("src")) return;
        fv.src = "/media/hero-flow.mp4";
        fv.addEventListener("playing", function () { fv.classList.add("on"); }, { once: true });
        if (reduceMotion) { fv.addEventListener("loadeddata", function () { fv.classList.add("on"); }, { once: true }); return; }
        var pr = fv.play(); if (pr && pr.catch) pr.catch(function () {});
      }
      if (io) new IntersectionObserver(function (e) {
        if (!e[0].isIntersecting) { if (fv.getAttribute("src")) fv.pause(); return; }
        if (!fv.getAttribute("src")) startFoot(); else if (!reduceMotion) { var pr = fv.play(); if (pr && pr.catch) pr.catch(function () {}); }
      }, { rootMargin: "600px 0px" }).observe(foot);
      else startFoot();
    }
  }

  /* ---------- plan cards ---------- */
  // Render plans (Matthew 2026-11-22): the plan includes 2 licences (one computer each); every extra seat is one more licence.
  // Live stays per room. licOf / seatsOf convert between what people see (licences) and what billing stores (seats).
  function licOf(p, seats) { return p.product === "live" ? seats : seats + 1; }
  function seatsOf(p, lic) { return p.product === "live" ? lic : Math.max(1, lic - 1); }
  function licMin(p) { return p.product === "live" ? 1 : 2; }
  // a seat price: "$700 / year with 2 licenses" (Render) or "$200 / year for one room" (Live); one-time items: "$20 one time"
  function priceLine(p) {
    if (!p.extraSeat && p.product !== "render") return bigMoney(p.price) + " <small>" + esc(p.period) + "</small>";
    var was = p.was ? '<s class="was" aria-label="was ' + money(p.was) + '">' + money(p.was) + "</s> " : "";
    return was + bigMoney(p.price) + " <small>/ year</small><span class=\"seat-extra\">" + (p.product === "live" ? "for one room" : (p.computers || 3) + " computers · up to " + (p.name === "Max" ? 5 : 3) + " campuses") + "</span>" +
      (p.was ? '<span class="special-note">' + esc(SPECIAL.label) + " · first year · " + esc(SPECIAL.dates) + "</span>" : "");
  }
  function moneyWas(p) { return p.was ? '<s class="was">' + money(p.was) + "</s> " + money(p.price) : money(p.price); }
  function planCard(key, p, opts) {
    return '<div class="plan' + (opts.feature ? " feature" : "") + '" data-plan="' + esc(key) + '">' +
      (p.was ? '<span class="tag special">' + esc(SPECIAL.label) + "</span>" : opts.tag ? '<span class="tag">' + esc(opts.tag) + "</span>" : "") +
      "<h3>" + esc(p.name) + "</h3>" +
      '<div class="price">' + (opts.price || priceLine(p)) + "</div>" +
      '<p class="blurb">' + esc(p.blurb) + "</p>" +
      "<ul>" + p.features.filter(function (f) { return LIVE_PUBLIC || !/altar live/i.test(f); }).map(function (f) { return "<li>" + esc(f) + "</li>"; }).join("") + "</ul>" +
      opts.cta +
    "</div>";
  }
  // a seat count chooser + buy button for a plan nobody on this account has yet
  function seatBuy(kind, p, primary, label) {
    var unit = p.product === "live" ? "rooms" : "licenses";
    return '<div class="seat-buy" data-kind="' + esc(kind) + '"><label class="seat-n"><span>' + unit + '</span><input type="number" min="' + licMin(p) + '" max="50" value="' + licMin(p) + '" inputmode="numeric"></label>' +
      '<button class="btn' + (primary ? " primary" : "") + '" type="button" data-seatbuy>' + esc(label) + ' <span class="seat-total">' + money(p.price) + "</span>/yr</button></div>";
  }
  function seatTotal(p, n) { n = Math.max(1, n | 0); return p.price + (n - 1) * (p.extraSeat || p.price); }

  // opts.custom: false leaves out the custom size / custom visuals row (the home page shows the main plans only)
  function renderPlans(el, site, me, opts) {
    opts = opts || {};
    var P = site.plans, r = me.render, l = me.live, tier = r && r.tier;
    var liveOK = tier === "premium" || tier === "max";
    var betaBuy = !!(r && r.beta);   // free beta (invite) plans can buy a paid plan: show Join buttons, not "Your plan" (2026-11-27 early opening)
    function renderBtn(kind, primary) {
      if (tier === kind && !betaBuy) return '<a class="btn" href="/account#render">Your plan</a>';
      if (!SALES_OPEN) return SOON_BTN;
      if (tier && !betaBuy) return '<a class="btn' + (primary ? " primary" : "") + '" href="/account#render">Switch on My Altar</a>';
      return '<button class="btn' + (primary ? " primary" : "") + '" type="button" data-planbuy="' + esc(kind) + '">Join ' + esc(P[kind].name) + " · " + money(P[kind].price) + "/yr</button>";
    }
    function liveBtn(kind, primary) {
      if (l && l.tier === kind && !l.blocked) return '<a class="btn" href="/account#live">Your add-on · ' + l.seats + " room" + (l.seats === 1 ? "" : "s") + "</a>";
      if (!SALES_OPEN) return SOON_BTN;
      if (!me.email) return '<a class="btn" href="/signin?next=/plans">Sign in to add</a>';
      if (!liveOK) return '<button class="btn" type="button" disabled>Needs Pro or Max</button>';
      if (l && !l.blocked) return '<a class="btn' + (primary ? " primary" : "") + '" href="/account#live">Switch on My Altar</a>';
      return seatBuy(kind, P[kind], primary, "Add " + P[kind].name);
    }
    el.innerHTML =
      (SALES_OPEN ? "" : '<div class="notice" style="margin-bottom:18px"><span>Plans open <b>Monday, Nov 30</b>, with the launch special through Dec 1. Until then the Studio is free with an account: <a href="/studio">open the Studio</a>.</span></div>') +
      '<p class="beta-note">Altar Loops is in <b>public beta</b>. Plans include everything available today and the updates that follow; features may change and you may hit rough edges, so test before a service. <a href="/legal#terms">See the terms</a>.</p>' +
      (opts.custom === false ? "" :
      '<ol class="how-plans">' +
        '<li><b>Pick your account.</b> Every plan includes the Studio and Altar Render: 3 computers on Basic, 5 on Pro and Max. Up to 3 campuses on Basic and Pro, 5 on Max.</li>' +
        (LIVE_PUBLIC ? '<li><b>Running visuals live?</b> Add Altar Live for each room that runs them. Pro and Max only.</li>' : '') +
        '<li><b>Pay once a year.</b> Sign up by Dec 10 and your first year of Pro or Max is at the founding price. More campuses? <a href="/feedback?kind=Quote">Ask us for a quote</a></li>' +
      '</ol>') +
      '<div class="plans">' +
        planCard("basic", P.basic, { cta: renderBtn("basic", false) }) +
        planCard("premium", P.premium, { feature: true, tag: "Most churches", cta: renderBtn("premium", true) }) +
        planCard("max", P.max, { cta: renderBtn("max", false) }) +
      "</div>" +
      (LIVE_PUBLIC ? '<h3 class="plans-sub">Add Altar Live <small>per room · with Pro or Max</small></h3>' +
      '<p class="plans-note">Only if you play visuals live during services. Pick one for each room. Live follows ProPresenter; Live Pro adds any output size and every other control.</p>' +
      '<div class="plans two">' +
        planCard("live", P.live, { cta: liveBtn("live", false) }) +
        planCard("livepro", P.livepro, { feature: true, cta: liveBtn("livepro", true) }) +
      "</div>" : "") +
      (opts.custom === false ? "" : priceCalc()) +
      // single packs: their own section, like Altar Live above (every Render plan already has every pack)
      (PACKS ? packOffer(site, me, opts.catalog || []) : "") +
      (opts.custom === false || !PACKS ? "" :   // custom visuals are off the pricing page for now (Matthew, 2026-11-24)
      '<div class="plans custom">' +
        planCard("customSize", P.customSize, { cta: SALES_OPEN ? '<a class="btn" href="/custom#size">Order a custom size</a>' : SOON_BTN }) +
      "</div>");
    wireSeatBuy(el, P); wireCalc(el, P);
    el.querySelectorAll("[data-planbuy]").forEach(function (b) { b.addEventListener("click", function () { var pe = document.getElementById("promo"); checkout(b.dataset.planbuy, { seats: 1, promo: pe ? pe.value.trim() : "" }, b); }); });
  }
  // "Your price": plan with its licences (2 included, each extra one seat) + Live × rooms = the yearly total, the same math checkout uses (seatTotal)
  function priceCalc() {
    var opt = function (v, t, on) { return '<button type="button" data-v="' + v + '"' + (on ? ' aria-pressed="true"' : ' aria-pressed="false"') + ">" + t + "</button>"; };
    return '<div class="calc" id="calc"><div class="calc-in">' +
      '<span class="label">Your price</span>' +
      '<div class="calc-row"><span>Plan</span><div class="calc-seg" data-k="plan">' + opt("basic", "Basic", 0) + opt("premium", "Pro", 1) + opt("max", "Max", 0) + "</div></div>" +
      (LIVE_PUBLIC ? '<div class="calc-row"><span>Altar Live</span><div class="calc-seg" data-k="live">' + opt("", "None", 1) + opt("live", "Live", 0) + opt("livepro", "Live Pro", 0) + "</div></div>" : "") +
      '<div class="calc-row" data-rooms><span>Rooms</span><input type="number" data-k="rooms" min="1" max="50" value="1" inputmode="numeric"></div>' +
      '</div><div class="calc-out"><ul class="calc-lines"></ul><div class="calc-total"></div><p class="calc-fine">Billed yearly. Change or cancel any time on My Altar.</p></div></div>';
  }
  function wireCalc(el, P) {
    var c = el.querySelector("#calc"); if (!c) return;
    var st = { plan: "premium", live: "", licenses: 2, rooms: 1 };
    function draw() {
      if (st.plan === "basic") st.live = "";
      c.querySelectorAll(".calc-seg").forEach(function (g) { g.querySelectorAll("button").forEach(function (b) {
        b.setAttribute("aria-pressed", String(b.dataset.v === st[g.dataset.k])); if (g.dataset.k === "live") b.disabled = st.plan === "basic" && b.dataset.v !== ""; }); });
      c.querySelector("[data-rooms]").hidden = !st.live;
      var rp = P[st.plan], lines = [[rp.name + " · " + (rp.computers || 3) + " computers", rp.price]];
      if (st.live) lines.push([P[st.live].name + " · " + st.rooms + " room" + (st.rooms === 1 ? "" : "s"), seatTotal(P[st.live], st.rooms)]);
      else if (st.plan === "basic" && LIVE_PUBLIC) lines.push(["Altar Live needs Pro or Max", null]);
      var tot = lines.reduce(function (a, l) { return a + (l[1] || 0); }, 0);
      c.querySelector(".calc-lines").innerHTML = lines.map(function (l) { return "<li><span>" + esc(l[0]) + "</span><span>" + (l[1] == null ? "" : money(l[1])) + "</span></li>"; }).join("");
      c.querySelector(".calc-total").innerHTML = bigMoney(tot) + " <small>/ year</small>";
    }
    c.addEventListener("click", function (e) { var b = e.target.closest(".calc-seg button"); if (!b || b.disabled) return; st[b.parentNode.dataset.k] = b.dataset.v; draw(); });
    c.addEventListener("input", function (e) { var k = e.target.dataset && e.target.dataset.k; if (!k) return; st[k] = Math.max(k === "licenses" ? 2 : 1, Math.min(50, parseInt(e.target.value, 10) || 1)); draw(); });
    draw();
  }
  // Single packs: price + what you get + a peek at real packs. Browsing is open before launch; buying opens at launch.
  function packOffer(site, me, catalog) {
    var P = site.plans, pk = P.pack, tier = me.render && me.render.tier, covers = site.covers || {};
    var art = catalog.slice(0, 4).map(function (c) {
      return '<a class="po-tile" href="/pack?p=' + encodeURIComponent(c.slug) + '"><img src="' + poster(c.slug, covers[c.slug] || 1) + '" alt="" loading="lazy" decoding="async"><span>' + esc(c.name) + "</span></a>";
    }).join("");
    var cta = tier ? '<a class="btn" href="/library">Included in ' + esc(P[tier].name) + " · open the library</a>"
      : '<a class="btn primary" href="/library">Browse the packs</a>' + (SALES_OPEN ? "" : '<span class="po-note">Buying opens at launch.</span>');
    return '<h3 class="plans-sub">Single packs <small>no plan needed</small></h3>' +
      '<div class="pack-offer">' +
        '<div class="po-copy">' +
          '<div class="price">' + bigMoney(pk.price) + ' <small>per pack, one time</small></div>' +
          '<p class="blurb">One look in every colorway and every format. Make a free account, buy just the packs you need, and keep them for good.</p>' +
          '<ul class="po-list">' + pk.features.map(function (f) { return "<li>" + esc(f) + "</li>"; }).join("") + "</ul>" +
          '<div class="po-cta">' + cta + "</div>" +
        "</div>" +
        (art ? '<div class="po-art">' + art + "</div>" : "") +
      "</div>";
  }
  function wireSeatBuy(el, P) {
    el.querySelectorAll(".seat-buy:not(.beta-add)").forEach(function (w) {
      var kind = w.dataset.kind, inp = w.querySelector("input"), tot = w.querySelector(".seat-total"), btn = w.querySelector("[data-seatbuy]");
      var n = function () { return Math.max(licMin(P[kind]), Math.min(50, +inp.value | 0)); };
      inp.addEventListener("input", function () { tot.textContent = money(seatTotal(P[kind], seatsOf(P[kind], n()))); });
      btn.addEventListener("click", function () { var pe = document.getElementById("promo"); checkout(kind, { seats: seatsOf(P[kind], n()), promo: pe ? pe.value.trim() : "" }, btn); });
    });
  }

  function openPortal(btn) {
    if (PREVIEW) { toast(PREVIEW_MSG); return; }
    if (btn) btn.classList.add("busy");
    post("/api/portal").then(function (d) { location.href = d.url; })
      .catch(function (e) { toast(e.message); if (btn) btn.classList.remove("busy"); });
  }

  /* ---------- loop thumbnails that play on hover / tap ---------- */
  function wireThumb(thumb, name) {
    var vid = thumb.querySelector("video");
    function play() {
      if (!vid.getAttribute("src")) vid.src = vid.dataset.src;
      var p = vid.play(); if (p && p.catch) p.catch(function () {});
      thumb.classList.add("playing");
    }
    function stop() { vid.pause(); thumb.classList.remove("playing"); }
    if (canHover) {
      thumb.addEventListener("mouseenter", play);
      thumb.addEventListener("mouseleave", stop);
    } else {
      thumb.addEventListener("click", function (e) {
        if (!thumb.classList.contains("playing")) { e.preventDefault(); play(); }
      });
    }
  }

  function packCard(p, me, cover) {
    cover = cover || 1; // site.json "covers": which colorway shows in the library
    var secs = p.loops.reduce(function (a, l) { return a.indexOf(l.secs) < 0 ? a.concat(l.secs) : a; }, []).sort(function (a, b) { return a - b; });
    var owned = me.packs.indexOf(p.slug) >= 0;
    var card = document.createElement("article");
    card.className = "card";
    card.dataset.tags = " " + tags(p).join(" ") + " ";
    card.dataset.name = p.name.toLowerCase() + " " + tags(p).map(tagLabel).join(" ").toLowerCase() + " " + p.loops.map(function (l) { return l.label.toLowerCase() + " " + colorWords(l.label); }).join(" ");
    card.innerHTML =
      '<a class="cover" href="/pack?p=' + encodeURIComponent(p.slug) + '" aria-label="' + esc(p.name) + ' pack">' +
        '<div class="thumb">' +
          '<img src="' + poster(p.slug, cover) + '" alt="" loading="lazy">' +
          '<video muted loop playsinline preload="none" data-src="' + preview(p.slug, cover) + '"></video>' +
          '<span class="badge">' + esc(tagLabel(tags(p)[0])) + '</span><span class="play" aria-hidden="true"></span>' +
        "</div>" +
      "</a>" +
      '<div class="card-meta"><h3><a href="/pack?p=' + encodeURIComponent(p.slug) + '" style="text-decoration:none">' + esc(p.name) + "</a></h3>" +
      '<span class="mono' + (owned ? " owned" : "") + '">' + (owned ? "Owned" : p.loops.length + " loops · " + secs.join("/") + " s") + "</span></div>";
    wireThumb(card.querySelector(".thumb"), p.name);
    return card;
  }

  /* ---------- pages ---------- */
  var pages = {};

  // Pack grid with family filters and search. Home passes its own pick of packs (site.json "home") and has no tools.
  function library(d, pick) {
    var packs = d.catalog, grid = $("#grid"), empty = $("#empty"), search = $("#search");
    if (!grid) return;
    if (!packs.length) { empty.hidden = false; empty.textContent = "The library is being uploaded. Check back shortly."; return; }
    if (pick) packs = pick.map(function (slug) { return d.catalog.filter(function (p) { return p.slug === slug; })[0]; }).filter(Boolean);
    packs.forEach(function (p) { grid.appendChild(packCard(p, d.me, (d.site.covers || {})[p.slug])); });
    if (!search) return;
    var fam = "all";
    function apply() {
      var q = search.value.trim().toLowerCase(), shown = 0;
      grid.querySelectorAll(".card").forEach(function (c) {
        var on = (fam === "all" || c.dataset.tags.indexOf(" " + fam + " ") >= 0) && (!q || c.dataset.name.indexOf(q) >= 0);
        c.hidden = !on; if (on) shown++;
      });
      empty.hidden = shown > 0;
      empty.textContent = "Nothing matches that. Try another color or family.";
    }
    var bar = $(".filters");
    if (bar && SITE.filters && SITE.filters.length) {
      bar.innerHTML = '<button class="chip" data-filter="all" aria-pressed="true">All <span class="n">' + packs.length + "</span></button>" +
        SITE.filters.map(function (f) {
          var n = packs.filter(function (p) { return tags(p).indexOf(f.id) >= 0; }).length;
          return n ? '<button class="chip" data-filter="' + esc(f.id) + '" aria-pressed="false" title="' + esc(f.hint || "") + '">' + esc(f.label) + ' <span class="n">' + n + "</span></button>" : "";
        }).join("");
    }
    var chips = document.querySelectorAll(".chip");
    chips.forEach(function (c) {
      c.addEventListener("click", function () {
        chips.forEach(function (x) { x.setAttribute("aria-pressed", x === c ? "true" : "false"); });
        fam = c.dataset.filter; apply();
      });
    });
    search.addEventListener("input", apply);
  }

  // Color previews for the video server: index 0 keeps the loop's own colors; the rest map its brightness onto a
  // four-stop ramp (dark -> mid -> glow -> highlight), the same way the packs' colorways are made.
  var PALETTES = [
    { name: "Original", dot: "#888" },
    { name: "Ember", dot: "#f0642a", stops: [[4, 2, 2], [120, 25, 10], [240, 100, 30], [255, 210, 150]] },
    { name: "Deep Sea", dot: "#2f7ae6", stops: [[1, 4, 12], [10, 40, 110], [40, 120, 230], [170, 210, 255]] },
    { name: "Verdant", dot: "#5fae4c", stops: [[3, 6, 3], [25, 70, 25], [120, 190, 90], [225, 250, 200]] },
    { name: "Ultraviolet", dot: "#7a5cff", stops: [[4, 2, 14], [60, 20, 140], [110, 90, 255], [210, 235, 255]] },
    { name: "Crimson", dot: "#dc2832", stops: [[5, 1, 2], [100, 5, 20], [220, 30, 40], [255, 150, 130]] },
    { name: "Gilded", dot: "#dca03c", stops: [[6, 4, 2], [90, 50, 10], [220, 160, 60], [255, 235, 180]] },
    { name: "Tide", dot: "#1e9aa8", stops: [[2, 8, 20], [8, 45, 80], [30, 140, 160], [180, 235, 225]] },
    { name: "Rosewater", dot: "#e66e96", stops: [[8, 3, 8], [110, 30, 70], [230, 110, 150], [255, 220, 230]] },
    { name: "Silver", dot: "#a0aab9", stops: [[4, 4, 6], [50, 55, 65], [150, 160, 175], [245, 248, 252]] }
  ];
  var TINT_FRAG = [
    "precision mediump float;",
    "uniform sampler2D v, st; uniform vec3 a0,a1,a2,a3,b0,b1,b2,b3; uniform float ma, mb, x, sw; varying vec2 uv;",
    "vec3 ramp(float l, vec3 c0, vec3 c1, vec3 c2, vec3 c3){",
    " return l < .35 ? mix(c0, c1, l / .35) : l < .7 ? mix(c1, c2, (l - .35) / .35) : mix(c2, c3, (l - .7) / .3);}",
    "void main(){",
    " vec3 c = mix(texture2D(v, uv).rgb, texture2D(st, uv).rgb, sw); float l = clamp(pow(dot(c, vec3(.3,.59,.11)) / .82, .95), 0., 1.);",
    " vec3 A = mix(c, ramp(l, a0,a1,a2,a3) * .86 + c * .14, ma), B = mix(c, ramp(l, b0,b1,b2,b3) * .86 + c * .14, mb);",
    " gl_FragColor = vec4(mix(A, B, x), 1.);",
    "}"
  ].join("\n");

  // Draws `vid` into `cv` through TINT_FRAG. Returns tint(j) to blend to PALETTES[j] over 0.6 s, or null without WebGL.
  // tint.still(img) shows a still through the same palette (faded in over 0.4 s) until tint.release() fades back to the video,
  // so a clip switch stays in the chosen color from its first frame.
  function recolor(cv, vid) {
    var gl = cv && cv.getContext("webgl", { antialias: false, alpha: false, powerPreference: "low-power" });
    if (!gl) return null;
    function sh(type, src) { var o = gl.createShader(type); gl.shaderSource(o, src); gl.compileShader(o); return gl.getShaderParameter(o, gl.COMPILE_STATUS) ? o : null; }
    var vs = sh(gl.VERTEX_SHADER, "attribute vec2 p;varying vec2 uv;void main(){uv=p*.5+.5;gl_Position=vec4(p,0.,1.);}"), fs = sh(gl.FRAGMENT_SHADER, TINT_FRAG);
    if (!vs || !fs) return null;
    var pr = gl.createProgram(); gl.attachShader(pr, vs); gl.attachShader(pr, fs); gl.linkProgram(pr);
    if (!gl.getProgramParameter(pr, gl.LINK_STATUS)) return null;
    gl.useProgram(pr);
    gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
    gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);
    gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, true);
    function tex(unit) {
      var t = gl.createTexture();
      gl.activeTexture(gl.TEXTURE0 + unit); gl.bindTexture(gl.TEXTURE_2D, t);
      [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T].forEach(function (k) { gl.texParameteri(gl.TEXTURE_2D, k, gl.CLAMP_TO_EDGE); });
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, 1, 1, 0, gl.RGB, gl.UNSIGNED_BYTE, new Uint8Array(3));
      return t;
    }
    var tv = tex(0), ts = tex(1);
    var U = {}; ["a0", "a1", "a2", "a3", "b0", "b1", "b2", "b3", "ma", "mb", "x", "sw", "v", "st"].forEach(function (k) { U[k] = gl.getUniformLocation(pr, k); });
    gl.uniform1i(U.v, 0); gl.uniform1i(U.st, 1);
    function set(side, j) {
      var stp = PALETTES[j].stops || [[0, 0, 0], [0, 0, 0], [0, 0, 0], [0, 0, 0]];
      stp.forEach(function (c, q) { gl.uniform3f(U[side + q], c[0] / 255, c[1] / 255, c[2] / 255); });
      gl.uniform1f(U["m" + side], PALETTES[j].stops ? 1 : 0);
    }
    var to = 0, t0 = 0, sw = 0, swFrom = 0, swTo = 0, sT0 = 0;
    set("a", 0); set("b", 0);
    function ease(k) { k = Math.min(1, Math.max(0, k)); return k * k * (3 - 2 * k); }
    function frame(now) {
      var live = vid.readyState >= 2;
      sw = swFrom + (swTo - swFrom) * ease((now - sT0) / 400);
      if ((live || sw > 0) && !document.hidden) {
        var w = live ? vid.videoWidth : cv.width, h = live ? vid.videoHeight : cv.height;
        if (w && cv.width !== w) { cv.width = w; cv.height = h; gl.viewport(0, 0, w, h); }
        if (live) { gl.activeTexture(gl.TEXTURE0); gl.bindTexture(gl.TEXTURE_2D, tv); gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, gl.RGB, gl.UNSIGNED_BYTE, vid); }
        gl.uniform1f(U.x, ease((now - t0) / 600));
        gl.uniform1f(U.sw, sw);
        gl.drawArrays(gl.TRIANGLES, 0, 3);
        cv.classList.add("ready");
      }
      requestAnimationFrame(frame);
    }
    requestAnimationFrame(frame);
    function fadeStill(target) { swFrom = sw; swTo = target; sT0 = performance.now(); }
    var tint = function (j) { set("a", to); to = j; set("b", to); t0 = performance.now(); };
    tint.active = function () { return to !== 0; };
    tint.still = function (img) {
      gl.activeTexture(gl.TEXTURE1); gl.bindTexture(gl.TEXTURE_2D, ts);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, gl.RGB, gl.UNSIGNED_BYTE, img);
      fadeStill(1);
    };
    tint.release = function () { if (swTo) fadeStill(0); };
    return tint;
  }

  // Hero video server: one home pack's preview loops in the output window; the clip bank below switches it.
  // Only one video is ever loaded.
  function monitor(d) {
    var box = $("#monitor");
    if (!box || getComputedStyle(box).display === "none") return;
    var picks = (d.site.home || []).map(function (slug) { return d.catalog.filter(function (p) { return p.slug === slug; })[0]; }).filter(Boolean);
    if (!picks.length) return;
    var vid = box.querySelector("video"), name = box.querySelector(".mon-name"), tc = box.querySelector(".tc");
    var bank = box.querySelector(".srv-clips"), prog = box.querySelector(".srv-prog b"), len = box.querySelector(".srv-len");
    var covers = d.site.covers || {}, i = 0;
    function cover(p) { return covers[p.slug] || 1; }
    var still = box.querySelector(".srv-poster"), fade = box.querySelector(".srv-cover"), swaps = 0;
    var built = [].map.call(bank.querySelectorAll(".clip"), function (c) { return c.dataset.slug; }).join(",");
    if (built !== picks.map(function (p) { return p.slug; }).join(",")) bank.innerHTML = picks.map(function (p, k) {
      return '<button class="clip" type="button" data-k="' + k + '" data-slug="' + esc(p.slug) + '" aria-label="Preview ' + esc(p.name) + '"><span><img src="' + poster(p.slug, cover(p)) + '" alt="" loading="lazy"></span><span class="nm">' + esc(p.name) + "</span></button>";
    }).join("");
    var clips = bank.querySelectorAll(".clip");
    function show(k) {
      i = (k + picks.length) % picks.length;
      var p = picks[i], n = cover(p);
      var src = preview(p.slug, n), img = poster(p.slug, n);
      if (vid.getAttribute("src") === src) {          // first clip is already in the page
        if (!reduceMotion) { var p0 = vid.play(); if (p0 && p0.catch) p0.catch(function () {}); }
        // it may have started (autoplay) before this script listened for "playing"
        if (!vid.paused && vid.readyState > 2) vid.classList.add("on");
        else vid.addEventListener("timeupdate", function on() { vid.classList.add("on"); vid.removeEventListener("timeupdate", on); });
      } else {
        // crossfade: the next still fades in over the playing video, the video swaps underneath it,
        // and the still lifts once the new video is running
        var token = ++swaps;
        fade.onload = function () {
          if (token !== swaps) return;
          if (tint && tint.active()) tint.still(fade);   // the still fades in already in the chosen color
          else fade.classList.add("on");
          setTimeout(function () {
            if (token !== swaps) return;
            still.src = img; vid.poster = img; vid.src = src;
            if (reduceMotion) { vid.classList.add("on"); fade.classList.remove("on"); return; }
            var pr = vid.play(); if (pr && pr.catch) pr.catch(function () {});
          }, 500);
        };
        fade.src = img;
      }
      name.textContent = p.name + " · " + nn(n);
      clips.forEach(function (c, j) { c.classList.toggle("on", j === i); });
    }
    clips.forEach(function (c) { c.addEventListener("click", function () { show(+c.dataset.k); }); });
    // color dots: the playing video is recolored live through a palette shader, so a color change never loads a video
    // opacity fader: fades the output toward black (srv-dim), like a media server's layer fader
    var fader = box.querySelector(".fader input"), fill = box.querySelector(".fader b"), opN = box.querySelector(".op-n"), out = box.querySelector(".srv-out");
    fader.addEventListener("input", function () {
      var v = +fader.value;
      fill.style.width = v + "%"; opN.textContent = v + "%";
      out.style.setProperty("--op", (v / 100).toFixed(2));
    });
    // the recolor shader compiles on the first color pick: compiling WebGL during the intro stalls Safari for a beat
    var tint = null, tintTried = false;
    function ensureTint() {
      if (!tintTried) { tintTried = true; tint = recolor(box.querySelector(".srv-gl"), vid); }
      return tint;
    }
    var cw = box.querySelector(".cw"), cwN = box.querySelector(".cw-n");
    if (window.WebGLRenderingContext) {
      cw.innerHTML = PALETTES.map(function (p, j) {
        return '<button type="button" class="' + (j ? "" : "orig on") + '" style="--c:' + p.dot + ";--i:" + j + '" data-j="' + j + '" aria-label="' + esc(p.name) + '" title="' + esc(p.name) + '"></button>';
      }).join("");
      cw.addEventListener("click", function (e) {
        var b = e.target.closest("button");
        if (!b) return;
        var j = +b.dataset.j;
        if (!ensureTint()) { cw.parentNode.hidden = true; return; }
        tint(j);
        cwN.textContent = PALETTES[j].name;
        cw.querySelectorAll("button").forEach(function (x) { x.classList.toggle("on", x === b); });
      });
    } else cw.parentNode.hidden = true;
    vid.addEventListener("playing", function () { vid.classList.add("on"); fade.classList.remove("on"); if (tint) tint.release(); });
    vid.addEventListener("loadeddata", function () { if (reduceMotion) vid.classList.add("on"); });
    vid.addEventListener("loadedmetadata", function () { len.textContent = "0:" + nn(Math.round(vid.duration || 10)); });
    var start = Date.now();
    setInterval(function () {
      var f = Math.floor((Date.now() - start) / (1000 / 30)), s = Math.floor(f / 30);
      tc.textContent = nn(Math.floor(s / 3600)) + ":" + nn(Math.floor(s / 60) % 60) + ":" + nn(s % 60) + ":" + nn(f % 30);
      if (vid.duration) prog.style.width = (100 * vid.currentTime / vid.duration).toFixed(1) + "%";
    }, 1000 / 15);
    show(0);
    // no auto-advance: the playing visual loops seamlessly until a visitor picks another clip (Matthew, 2026-10-30)
  }

  pages.home = function (d) {
    var packs = d.catalog;
    var loops = packs.reduce(function (a, p) { return a + p.loops.length; }, 0);
    if (packs.length) {
      if ($("#fact-packs")) $("#fact-packs").textContent = packs.length;
      if ($("#fact-loops")) $("#fact-loops").textContent = loops;
    }
    monitor(d);
    idleStep(function () { library(d, d.site.home || d.catalog.slice(0, 8).map(function (p) { return p.slug; })); });
    idleStep(function () { renderPlans($("#plans"), d.site, d.me, { custom: false, catalog: d.catalog }); });
    var all = $("#all-packs");
    if (all && packs.length) all.textContent = "See all " + packs.length + " packs";
    if (reduceMotion) { var hv = $(".hero video"); if (hv) { hv.removeAttribute("autoplay"); hv.pause(); } }
    else { pauseOffscreen($(".hero > video")); pauseOffscreen($("#monitor video")); }
  };

  // A looping background video only decodes while it's on screen (Safari keeps decoding hidden videos otherwise).
  function pauseOffscreen(v) {
    if (!v || !io) return;
    new IntersectionObserver(function (e) {
      if (e[0].isIntersecting) { var pr = v.play(); if (pr && pr.catch) pr.catch(function () {}); } else v.pause();
    }, { rootMargin: "200px 0px" }).observe(v);
  }

  // "Tune" bar on the library and pack pages: color / speed / intensity previews for everything inside `target`.
  // Visual only; downloads are the rendered files.
  var TUNE_HTML =
    '<div class="tune" role="group" aria-label="Tune the previews">' +
      '<div class="tune-title"><span>Tune</span><small>Live preview</small></div>' +
      '<label class="tune-row"><span>Color <b data-out="color">Original</b></span><input type="range" data-k="color" min="0" max="360" step="1" value="0"></label>' +
      '<label class="tune-row"><span>Speed <b data-out="speed">1.0×</b></span><input type="range" data-k="speed" min="0.5" max="2" step="0.05" value="1"></label>' +
      '<label class="tune-row"><span>Intensity <b data-out="intensity">100%</b></span><input type="range" data-k="intensity" min="0.4" max="1.6" step="0.01" value="1"></label>' +
      '<button class="tune-reset" type="button">Reset</button>' +
    "</div>" +
    '<p class="tune-note">Previews only. Your media server can adjust color, speed and intensity live.</p>';
  function tune(slot, target) {
    if (!slot || !target) return;
    slot.innerHTML = TUNE_HTML;
    var box = slot.querySelector(".tune");
    target.classList.add("tune-target");
    var v = { color: 0, speed: 1, intensity: 1 };
    // the color slider tints like the home video server: brightness kept, glow recolored to one hue (0 = Original)
    var NAMES = [[15, "Red"], [40, "Orange"], [65, "Gold"], [100, "Lime"], [150, "Green"], [190, "Teal"], [235, "Blue"], [275, "Indigo"], [315, "Violet"], [345, "Pink"], [361, "Red"]];
    function colorName(h) { if (!h) return "Original"; for (var k = 0; k < NAMES.length; k++) if (h < NAMES[k][0]) return NAMES[k][1]; return "Red"; }
    var inputs = box.querySelectorAll("input");
    function fill(inp) { inp.style.setProperty("--fill", ((inp.value - inp.min) / (inp.max - inp.min) * 100) + "%"); }
    function rate(vid) { vid.defaultPlaybackRate = v.speed; vid.playbackRate = v.speed; }
    function apply() {
      var i = v.intensity;
      // tint: drop to grey, warm it with sepia, push the saturation, then turn sepia's ~30° hue to the chosen one
      var tint = v.color ? "grayscale(1) sepia(1) saturate(4.2) hue-rotate(" + (v.color - 30) + "deg) " : "";
      target.style.setProperty("--tune-filter", tint + "saturate(" + i.toFixed(2) + ") contrast(" + (0.85 + 0.15 * i).toFixed(3) + ") brightness(" + (0.82 + 0.18 * i).toFixed(3) + ")");
      target.classList.toggle("tuned", v.color !== 0 || i !== 1);
      target.querySelectorAll("video").forEach(rate);
      box.querySelector('[data-out="color"]').textContent = colorName(v.color);
      box.querySelector('[data-out="speed"]').textContent = v.speed.toFixed(2).replace(/0$/, "") + "×";
      box.querySelector('[data-out="intensity"]').textContent = Math.round(i * 100) + "%";
    }
    inputs.forEach(function (inp) {
      fill(inp);
      inp.addEventListener("input", function () { v[inp.dataset.k] = +inp.value; fill(inp); apply(); });
    });
    // videos load on demand (hover, colorway switches), so give each one the chosen speed as it starts
    target.addEventListener("play", function (e) { if (e.target.tagName === "VIDEO") rate(e.target); }, true);
    box.querySelector(".tune-reset").addEventListener("click", function () {
      inputs.forEach(function (inp) { inp.value = inp.dataset.k === "color" ? 0 : 1; v[inp.dataset.k] = +inp.value; fill(inp); });
      apply();
    });
    apply();
  }

  pages.library = function (d) { library(d); tune($(".tune-slot"), $("#grid")); };

  pages.plans = function (d) {
    var P = d.site.plans;
    renderPlans($("#plans"), d.site, d.me, { catalog: d.catalog });
    var Y = '<span class="yes" aria-label="Included">✓</span>', N = '<span class="no" aria-label="Not included">—</span>';
    var rows = [
      ["Price", money(P.pack.price) + " once", money(P.basic.price) + " / yr", moneyWas(P.premium) + " / yr", moneyWas(P.max) + " / yr"],
      ["Campuses", N, "Up to 3", "Up to 3", "Up to 5 (have more? Ask for a custom quote)"],
      ["Studio", N, Y, Y, Y],
      ["Altar Render export size", N, "Up to 1920×1080", "Up to 4K UHD (3840×2160)", "Any size your computer can handle"],
      // export formats per plan (Matthew 2026-11-28; convex/plans.js RENDER.formats is what the apps enforce)
      ["H.264 MP4 · Mac + Windows", N, Y, Y, Y],
      ["ProRes 422 · Mac", N, N, Y, Y],
      ["ProRes 422 HQ · Mac", N, N, N, Y],
      ["ProRes 4444 · text-only layer · Mac", N, N, N, Y],
      ["HAP · HAP Q · Mac + Windows", N, N, N, Y],
      ["DXV 3 (Resolume) · Mac + Windows", N, N, N, Y],
      ["PNG · JPG stills", N, Y, Y, Y],
      ["Frame rates", N, "24 · 25 · 29.97 · 30 · 50 · 59.94 · 60", "24 · 25 · 29.97 · 30 · 50 · 59.94 · 60", "24 · 25 · 29.97 · 30 · 50 · 59.94 · 60"],
      ["Exact sizes", N, "Any shape up to 1080p's pixel count (vertical 1080×1920 fits)", "Any shape up to 4K's pixel count", "Any width and height"],
    ].concat(LIVE_PUBLIC ? [
      ["Altar Live add-on, per room", N, N, "Live " + money(P.live.price) + " or Live Pro " + money(P.livepro.price) + " / yr", "Live " + money(P.live.price) + " or Live Pro " + money(P.livepro.price) + " / yr"],
      ["Each extra room", N, N, "Live " + money(P.live.extraSeat) + " · Live Pro " + money(P.livepro.extraSeat), "Live " + money(P.live.extraSeat) + " · Live Pro " + money(P.livepro.extraSeat)],
    ] : []).concat([
      ["Packs", "The one you pick", "Every pack, every format", "Every pack, every format", "Every pack, every format"],
      ["New packs as they release", N, Y, Y, Y],
      ["Render computers", N, "3", LIVE_PUBLIC ? "5 + 1 per Live room" : "5", LIVE_PUBLIC ? "5 + 1 per Live room" : "5"],
      ["After you cancel", "Forever", "Past service recordings can stay up", "Past service recordings can stay up", "Past service recordings can stay up"]
    ]);
    if (!PACKS) rows = rows.filter(function (r) { return !/packs/i.test(r[0]); }).map(function (r) { return [r[0]].concat(r.slice(2)); });
    $("#compare-root").innerHTML = '<table class="compare"><thead><tr><th scope="col"><span class="sr">Feature</span></th>' +
      (PACKS ? '<th scope="col">' + esc(P.pack.name) + '</th>' : "") + '<th scope="col">' + esc(P.basic.name) + '</th><th scope="col" class="hot">' + esc(P.premium.name) + '</th><th scope="col">' + esc(P.max.name) + "</th></tr></thead><tbody>" +
      rows.map(function (r) { return '<tr><th scope="row">' + esc(r[0]) + "</th><td>" + r.slice(1).join("</td><td>") + "</td></tr>"; }).join("") +
      "</tbody></table>";
  };

  pages.license = function () {};
  // /live: the download is for members; everyone else is pointed at plans (the /dl route enforces it either way)
  pages.live = function (d) {
    var me = d.me || {}, P = d.site.plans || {}, plan = me.live && !me.live.blocked ? me.live : null;
    document.querySelectorAll("[data-live-dl]").forEach(function (a) {
      if (plan) return;
      if (me.email && !SALES_OPEN) { a.textContent = "Available Monday, Nov 30"; a.removeAttribute("href"); a.setAttribute("disabled", ""); return; }
      a.textContent = me.email ? "Add Altar Live" : "Sign in to download";
      a.href = me.email ? "/account#live" : "/signin?next=" + encodeURIComponent("/live");
    });
    var note = document.querySelector("[data-live-note]");
    if (note && plan) note.textContent = "Your " + (P[plan.tier] ? P[plan.tier].name : "") + " add-on · macOS 13+ or Windows 10/11";
    document.querySelectorAll("[data-live-plans]").forEach(function (a) { if (plan) a.remove(); });
  };

  pages.pack = function (d) {
    var slug = qs.get("p") || decodeURIComponent(location.hash.slice(1));
    var p = d.catalog.filter(function (x) { return x.slug === slug; })[0];
    var root = $("#pack-root");
    if (!p) {
      root.innerHTML = '<div class="wrap page-head"><h1>Pack not found.</h1><p><a href="/library">Back to the library</a></p></div>';
      return;
    }
    document.title = p.name + " · Altar Loops";
    var me = d.me, P = d.site.plans;
    var canMp4 = owns(me, p.slug, "mp4"), canPro = owns(me, p.slug, "prores");
    var secs = p.loops.map(function (l) { return l.secs; });

    var notice = "";
    if (qs.get("thanks")) notice = '<div class="notice">It\'s yours. Every file in this pack is ready to download below, and it\'s saved to your account.</div>';
    else if (qs.get("locked") === "prores" && canMp4) notice = '<div class="notice">ProRes masters come with Pro or when you buy this pack. Your Basic plan includes the MP4s and stills.</div>';
    else if (qs.get("locked")) notice = '<div class="notice">Downloads unlock with a membership or when you buy this pack.</div>';

    var side;
    if (canPro) {
      side = '<h2>' + (me.packs.indexOf(p.slug) >= 0 ? "You own this pack" : "Included in your plan") + "</h2>" +
        '<div class="stack">' +
          '<a class="btn primary" href="' + dlUrl("zips/" + p.slug + "-prores.zip") + '">Download ProRes pack · ' + size(p.zip.prores) + "</a>" +
          '<a class="btn" href="' + dlUrl("zips/" + p.slug + "-mp4.zip") + '">Download MP4 pack · ' + size(p.zip.mp4) + "</a>" +
        "</div><p class=\"lock\">Both include a PNG still of every loop. Or grab single files below.</p>";
    } else if (canMp4) {
      side = "<h2>Included in Basic</h2><p class=\"lock\">Basic downloads are 1920×1080. Pro and single-pack buyers get 4K.</p>" +
        '<div class="stack">' +
          '<a class="btn primary" href="' + dlUrl("zips/" + p.slug + "-mp4.zip") + '">Download MP4 pack · ' + size(p.zip.mp4) + "</a>" +
          (SALES_OPEN ? '<button class="btn" data-portal>Upgrade to Pro for ProRes</button>' : "") +
        "</div>";
    } else {
      side = "<h2>Get " + esc(p.name) + "</h2>" +
        '<div class="price-line"><strong>' + money(P.pack.price) + '</strong>' + (SALES_OPEN ? '<span class="label">one time</span>' : "") + '</div>' +
        (SALES_OPEN ? '<div class="stack">' +
          '<button class="btn ember" data-buy-pack>Buy this pack</button>' +
          '<p class="or">or get every pack</p>' +
          '<button class="btn" data-buy="basic">Basic · ' + money(P.basic.price) + " / yr</button>" +
          '<button class="btn primary" data-buy="premium">Pro · ' + moneyWas(P.premium) + " / yr</button>" +
        "</div>"
        : '<div class="stack">' + SOON_BTN + '<a class="btn primary" href="/studio">Test the Studio builder</a></div>') +
        (me.email || PREVIEW ? "" : '<p class="lock">Already a member? <a href="/signin?next=' + encodeURIComponent(location.pathname + location.search) + '">Sign in</a></p>');
    }

    var rows = p.loops.map(function (l) {
      var base = "packs/" + p.slug + "/";
      var links = canMp4
        ? '<a class="btn small" href="' + dlUrl(base + "mp4/" + l.file + ".mp4") + '">MP4</a>' +
          (canPro ? '<a class="btn small" href="' + dlUrl(base + "prores/" + l.file + ".mov") + '">ProRes</a>' : "") +
          '<a class="btn small" href="' + dlUrl(base + "stills/" + l.file + ".png") + '">Still</a>'
        : '<span class="lock">Locked</span>';
      return "<tr><td class=\"mono\">" + nn(l.n) + "</td><td>" + esc(l.label) + '</td><td class="mono">' + l.secs + " s</td>" +
        '<td class="mono">' + size(canPro || !canMp4 ? l.bytes.prores : l.bytes.mp4) + '</td><td class="dl">' + links + "</td></tr>";
    }).join("");

    root.innerHTML =
      '<div class="wrap page-head">' +
        '<div class="crumbs label"><a href="/library">Library</a><span>/</span><span>' + esc(tagLabel(tags(p)[0])) + "</span></div>" +
        "<h1>" + esc(p.name) + "</h1>" +
        "<p>" + p.loops.length + " seamless variations of one look. " + (Math.min.apply(null, secs) === Math.max.apply(null, secs) ? secs[0] + "-second" : Math.min.apply(null, secs) + "–" + Math.max.apply(null, secs) + "-second") + " loops in 4K, 30 fps.</p>" +
      "</div>" +
      '<section style="padding-top:clamp(28px,4vw,44px)"><div class="wrap">' + notice +
        '<div class="pack-layout">' +
          '<div class="pack-view">' +
            '<div class="stage"><img id="stage-img" src="' + poster(p.slug, 1) + '" alt=""><video class="stage-vid on" muted loop playsinline></video><video class="stage-vid" muted loop playsinline></video><span class="badge" id="stage-label"></span></div>' +
            '<div class="strip" role="group" aria-label="Variations">' + p.loops.map(function (l) {
              return '<button type="button" data-n="' + l.n + '" aria-pressed="' + (l.n === 1) + '" aria-label="Play ' + esc(l.label) + '"><img src="' + poster(p.slug, l.n) + '" alt="" loading="lazy"><span>' + nn(l.n) + "</span></button>";
            }).join("") + "</div>" +
            '<div class="tune-slot"></div>' +
          "</div>" +
          '<aside class="side panel">' + side +
            '<dl class="specs"><dt>Loops</dt><dd>' + p.loops.length + ' colorways</dd><dt>Size</dt><dd>4K · 30 fps</dd><dt>Masters</dt><dd>ProRes 422</dd><dt>Also</dt><dd>4K MP4 + PNG stills</dd></dl>' +
            '<p class="lock">Need it for an LED wall or a vertical screen? <a href="/custom?pack=' + encodeURIComponent(p.slug) + '#size">Get it rendered at your size</a>.</p>' +
          "</aside>" +
        "</div>" +
        '<div class="files"><div class="section-head" style="margin-bottom:12px"><span class="label">Every file</span></div>' +
          '<div class="table-scroll"><table><thead><tr><th class="label">#</th><th class="label">Colorway</th><th class="label">Length</th><th class="label">Size</th><th></th></tr></thead><tbody>' + rows + "</tbody></table></div>" +
        "</div>" +
      "</div></section>";

    tune(root.querySelector(".tune-slot"), root.querySelector(".pack-view"));
    // Two stacked players: the next colorway loads behind the current one, then cross-fades in once it's playing.
    var vids = root.querySelectorAll(".stage-vid"), front = 0, label = $("#stage-label");
    function play(v) { var pr = v.play(); if (pr && pr.catch) pr.catch(function () {}); }
    function show(n) {
      if (n === current && vids[front].getAttribute("src")) return;
      current = n;
      var l = p.loops.filter(function (x) { return x.n === n; })[0];
      if (reduceMotion || !vids[front].getAttribute("src")) {
        $("#stage-img").src = poster(p.slug, n);
        vids[front].src = preview(p.slug, n);
        if (!reduceMotion) play(vids[front]);
      } else {
        var back = vids[1 - front], was = vids[front];
        back.src = preview(p.slug, n);
        back.addEventListener("playing", function swap() {
          back.removeEventListener("playing", swap);
          if (current !== n) return;
          back.classList.add("on"); was.classList.remove("on");
          $("#stage-img").src = poster(p.slug, n);
          setTimeout(function () { if (!was.classList.contains("on")) was.pause(); }, 800);
        });
        play(back);
        front = 1 - front;
      }
      label.textContent = nn(n) + " · " + l.label;
      root.querySelectorAll(".strip button").forEach(function (b) { b.setAttribute("aria-pressed", String(Number(b.dataset.n) === n)); });
    }
    var current = 0;
    show(1);
    root.querySelectorAll(".strip button").forEach(function (b) { b.addEventListener("click", function () { show(Number(b.dataset.n)); }); });
    var buyPack = $("[data-buy-pack]", root);
    if (buyPack) buyPack.addEventListener("click", function () { checkout("pack", { pack: p.slug }, buyPack); });
    root.querySelectorAll("[data-buy]").forEach(function (b) { b.addEventListener("click", function () { checkout(b.dataset.buy, {}, b); }); });
    root.querySelectorAll("[data-portal]").forEach(function (b) { b.addEventListener("click", function () { openPortal(b); }); });
  };

  pages.account = function (d) {
    var me = d.me, root = $("#account-root"), P = d.site.plans;
    if (!me.email) {
      location.replace("/signin?next=/account" + (qs.get("checkout") ? "&checkout=" + encodeURIComponent(qs.get("checkout")) : ""));
      return;
    }
    var PERS = (d.site.seats && d.site.seats.devicesPerSeat) || {}, PER = PERS.render || 2, PER_LIVE = PERS.live || 1;   // licences included with a Render plan / computers per Live room
    var APPNAME = { "render-mac": "Altar Render (Mac)", "render-win": "Altar Render (Windows)", "live-mac": "Altar Live (Mac)", "live-win": "Altar Live (Windows)" };
    var notice = "";
    if (me.verified === false) setTimeout(function () { var r = $("#account-root"); if (!r) return; var c = document.createElement("div"); c.className = "notice"; c.id = "verify-card";
      r.insertBefore(c, r.firstChild); verifyBox(c, false, function () { setTimeout(function () { c.remove(); }, 1200); }); }, 0);
    var thanks = qs.get("thanks");
    if (thanks && P[thanks] && P[thanks].product) notice = '<div class="notice">Welcome to ' + esc(P[thanks].name) + ". It's on your account now.</div>";
    if (thanks === "custom-size") notice = '<div class="notice">Your custom-size order is in. We\'ll email you when the files are rendered.</div>';
    if (qs.get("changed")) notice = '<div class="notice">Your change is confirmed. It can take a few seconds to show here; refresh if it hasn\'t yet.</div>';
    var inv = qs.get("invite");
    if (inv) notice = '<div class="notice">' + (inv === "ok" ? "You're in. Your invite gives you free access while Altar Loops is in private beta." :
      inv === "already" ? "This account already has a plan, so the invite wasn't used. It's still good for someone else." : "That invite code isn't valid or has already been used.") + "</div>";
    var when = function (t) { return new Date(t * 1000).toLocaleDateString("en-US", { month: "long", day: "numeric", year: "numeric" }); };
    function yearly(x) { return P[x.tier] ? seatTotal(P[x.tier], x.seats) : 0; }
    function status(x) {
      return x.beta ? "Free during the beta. Change it any time; at launch you'll be asked to " + "pay " + money(yearly(x)) + "/yr" + " to keep this setup." :
        x.comp ? "Lifetime access from your invite. Nothing to pay." : x.status === "past_due" ? '<span class="owned">Payment didn\'t go through.</span> Update your card to keep access.' :
        (x.cancelling ? "Ends " : "Renews ") + (x.renews ? when(x.renews) : "yearly") + ".";
    }
    // a tool's panel: plan, seats (with + / −), computers used, plan switch
    function seatsRow(product, x, unit) {
      var used = (me.devicesUsed || {})[product] || 0, limit = product === "live" ? x.seats * PER_LIVE : x.seats + PER - 1, shown = product === "live" ? x.seats : x.seats + 1;
      var plural = function (n) { return n + " " + unit + (n === 1 ? "" : "s"); };
      var pending = x.seatsNext && x.seatsNext < x.seats ? '<div class="seat-row"><span>' + (x.seats - x.seatsNext) + " " + unit + (x.seats - x.seatsNext === 1 ? "" : "s") + " cancelled: you keep " + (x.seats - x.seatsNext === 1 ? "it" : "them") + " until " + (x.seatsNextAt ? when(x.seatsNextAt) : "renewal") + ", then " + plural(x.seatsNext) + '.</span><button class="btn" type="button" data-keep="' + product + '">Keep ' + (x.seats - x.seatsNext === 1 ? "it" : "them") + "</button></div>" : "";
      return pending + '<div class="seat-row"><span class="mono">' + plural(shown) + " · computers " + used + " of " + limit + "</span>" +
        (x.comp && !x.beta ? "" : '<span class="seat-ctl"><button class="btn" type="button" data-seats="' + product + '" data-n="' + ((x.seatsNext && x.seatsNext < x.seats ? x.seatsNext : x.seats) - 1) + '"' + ((x.seatsNext && x.seatsNext < x.seats ? x.seatsNext : x.seats) <= 1 ? " disabled" : "") + ' title="Cancel one ' + unit + ' at the end of the paid year">− ' + unit + '</button><button class="btn" type="button" ' + (x.beta ? 'data-seats="' + product + '" data-n="' + (x.seats + 1) + '"' : 'data-addseat="' + product + '"') + ">+ " + unit + (x.beta || !P[x.tier] ? "" : " · " + money(P[x.tier].extraSeat) + "/yr") + "</button></span>") + "</div>";
    }
    // Cancel / Resume: two steps on the page (no browser dialogs). The plan runs to the end of the paid year.
    function cancelRow(product, x) {
      if (x.comp || x.beta || !x.subId) return "";
      var name = P[x.tier] ? P[x.tier].name : "your plan", date = x.renews ? when(x.renews) : "the end of your paid year";
      if (x.cancelling) return '<div class="seat-row"><span>' + esc(name) + " ends " + date + '.</span><button class="btn" type="button" data-resume="' + product + '">Resume</button></div>';
      var alsoLive = product === "render" && l && !l.blocked && !l.comp;
      return '<div class="seat-row cancel-row"><span class="mono">Cancel</span><span class="seat-ctl"><button class="btn" type="button" data-cancelask="' + product + '">Cancel ' + esc(name) + "</button></span>" +
        '<div class="cancel-confirm" hidden><p>Cancel ' + esc(name) + "? You keep it until " + date + ". Nothing more is charged." + (alsoLive ? " Altar Live ends then too, because it needs Pro or Max." : "") + "</p>" +
        '<span class="seat-ctl"><button class="btn primary" type="button" data-cancel="' + product + '">Yes, cancel</button><button class="btn" type="button" data-cancelno>Keep my plan</button></span></div></div>';
    }
    function switchRow(product, x, tiers) {
      if (x.comp && !x.beta) return "";
      return '<div class="seat-row"><span class="mono">Plan</span>' + (x.beta ? "" : '<label class="seat-n promo"><span>Code</span><input type="text" class="promo-in" autocomplete="off" spellcheck="false" placeholder="Optional"></label>') + '<span class="seat-ctl">' + tiers.map(function (t) {
        return '<button class="btn' + (t === x.tier ? " primary" : "") + '" type="button"' + (t === x.tier ? " disabled" : "") + ' data-tier="' + t + '" data-product="' + product + '">' + esc(P[t].name) + "</button>";
      }).join("") + "</span></div>";
    }
    var r = me.render, l = me.live;
    var renderPanel = '<div class="panel" id="render"><h2>Altar Render &amp; Studio</h2>' + (r
      ? '<p><b>' + esc(P[r.tier].name) + "</b> · renders up to " + esc((me.limits && me.limits.render && me.limits.render.label) || P[r.tier].render) + ". " + status(r) + "</p>" +
        '<div class="seat-row"><span class="mono">Render computers ' + ((me.devicesUsed || {}).render || 0) + " of " + ((me.limits && me.limits.devices && me.limits.devices.render) || P[r.tier].computers || 3) + "</span></div>" + switchRow("render", r, ["basic", "premium", "max"]) + cancelRow("render", r) +
        '<p style="color:var(--ash)">Your plan covers up to ' + (r.tier === "max" ? 5 : 3) + ' campuses. ' + (r.beta ? "Beta: changes are free until launch." : "More campuses? Email matthew@altarloops.com for a quote. Changing plan is prorated for the rest of your year, on a Stripe page where you confirm.") + "</p>" +
        '<div style="display:flex;gap:10px;flex-wrap:wrap"><a class="btn primary" href="/dl/apps/AltarRender-mac.zip">Altar Render for Mac</a><a class="btn primary" href="/dl/apps/AltarRender-Setup.exe">for Windows</a><a class="btn" href="/studio">Open the Studio</a>' + (PACKS ? '<a class="btn" href="/library">Library</a>' : '') + '</div>'
      : '<p style="color:var(--ash)">Basic, Pro or Max: the Studio, every pack, and Altar Render on your own computers.</p><div><a class="btn primary" href="/plans">See plans</a></div>') + "</div>";
    var liveOK = r && (r.tier === "premium" || r.tier === "max");
    var livePanel = '<div class="panel" id="live"><h2>Altar Live</h2>' + (l && !l.blocked
      ? '<p><b>' + esc(P[l.tier].name) + "</b> · " + (l.tier === "live" ? "up to 4K, ProPresenter control" : "any resolution, every control") + ". " + status(l) + "</p>" +
        seatsRow("live", l, "room") + switchRow("live", l, ["live", "livepro"]) + cancelRow("live", l) +
        (l.beta ? '<div class="seat-row"><span class="mono">Beta</span><button class="btn" type="button" data-removelive>Remove Live</button></div>' : "") +
        '<div style="display:flex;gap:10px;flex-wrap:wrap"><a class="btn primary" href="/dl/apps/AltarLive-mac.zip">Altar Live for Mac</a><a class="btn" href="/dl/apps/AltarLive-Setup.exe">for Windows (beta)</a><a class="btn" href="/live">How it works</a></div>'
      : l && l.blocked ? '<p><span class="owned">' + esc(l.blocked) + "</span></p>"
      : liveOK && r.beta ? '<p style="color:var(--ash)">Free during the beta. Live: up to 4K, follows ProPresenter. Live Pro: any resolution, plus Resolume/OSC, MIDI, hotkeys, DMX and timecode.</p>' +
          '<div class="acct-buy">' + ["live", "livepro"].map(function (k) { return '<div class="seat-buy beta-add" data-kind="' + k + '"><label class="seat-n"><span>rooms</span><input type="number" min="1" max="50" value="1" inputmode="numeric"></label><button class="btn' + (k === "livepro" ? " primary" : "") + '" type="button" data-betalive="' + k + '">Add ' + esc(P[k].name) + " · free in the beta</button></div>"; }).join("") + "</div>"
      : liveOK ? '<p style="color:var(--ash)">Play your Studio designs live in ProPresenter over NDI®. Live: up to 4K, follows ProPresenter. Live Pro: any resolution, plus Resolume/OSC, MIDI, hotkeys, DMX and timecode.</p>' +
          (SALES_OPEN || PAYING ? '<div class="acct-buy">' + seatBuy("live", P.live, false, "Add Live") + seatBuy("livepro", P.livepro, true, "Add Live Pro") + "</div>" : '<p style="color:var(--ash)">Available Monday, Nov 30.</p>')
      : '<p style="color:var(--ash)">Altar Live is an add-on for Pro and Max.' + (r ? " Switch your Render plan to Pro above to add it." : "") + "</p>") + "</div>";
    var owned = d.catalog.filter(function (p) { return me.packs.indexOf(p.slug) >= 0; });
    var packsPanel = !PACKS && !owned.length ? "" : '<div class="panel"><h2>Packs</h2>' + (r ? '<p style="color:var(--ash)">Every pack is included with ' + esc(P[r.tier].name) + '.</p><div><a class="btn" href="/library">Open the library</a></div>'
      : owned.length ? '<ul class="list">' + owned.map(function (p) { return '<li><a href="/pack?p=' + encodeURIComponent(p.slug) + '"><span>' + esc(p.name) + '</span><span class="mono">Download →</span></a></li>'; }).join("") + "</ul>"
      : '<p style="color:var(--ash)">Buy any pack for ' + money(P.pack.price) + '. It shows up here, yours to keep.</p><div><a class="btn" href="/library">Browse packs</a></div>') + "</div>";
    var devicesPanel = '<div class="panel"><h2>Your computers</h2><p style="color:var(--ash)">' + (LIVE_PUBLIC ? "Altar Render and Altar Live sign" : "Altar Render signs") + ' in with your account: click Sign in in the app and approve it in your browser. ' + (LIVE_PUBLIC ? "Render: " : "") + "your plan covers " + ((me.limits && me.limits.devices && me.limits.devices.render) || 3) + " computers. " + (LIVE_PUBLIC ? "Live: " + PER_LIVE + " computer per room. " : "") + "Remove one to sign it out.</p>" +
      '<ul class="devices" data-devices><li style="color:var(--ash)">Loading…</li></ul>' +
      '</div>';
    var bp = me.betaPending, payPanel = "";
    if (bp && (bp.render || bp.live)) {
      var line = function (x, unit) { var n = licOf(P[x.tier], x.seats); return esc(P[x.tier].name) + " · " + n + " " + unit + (n === 1 ? "" : "s") + " · " + money(seatTotal(P[x.tier], x.seats)) + "/yr"; };
      payPanel = '<div class="panel beta-pay"><h2>Keep your beta setup</h2><p>Thanks for testing Altar Loops. The beta has ended, so the setup you chose needs a plan to keep working:</p><ul class="list">' +
        (bp.render ? "<li><span>" + line(bp.render, "license") + "</span></li>" : "") + (bp.live ? "<li><span>" + line(bp.live, "room") + "</span></li>" : "") + "</ul>" +
        '<div style="display:flex;gap:10px;flex-wrap:wrap">' +
          (bp.render ? '<button class="btn primary" type="button" data-paybeta="' + bp.render.tier + '" data-n="' + bp.render.seats + '">Pay for ' + esc(P[bp.render.tier].name) + "</button>"
            : bp.live ? '<button class="btn primary" type="button" data-paybeta="' + bp.live.tier + '" data-n="' + bp.live.seats + '">Pay for ' + esc(P[bp.live.tier].name) + "</button>" : "") +
          '<a class="btn" href="/plans">Choose something else</a></div>' +
        (bp.render && bp.live ? '<p style="color:var(--ash)">Render first; Altar Live is offered right after.</p>' : "") + "</div>";
    }
    root.innerHTML = notice +
      '<div class="acct">' + payPanel + renderPanel + (LIVE_PUBLIC || l ? livePanel : "") + devicesPanel + packsPanel +
        '<div class="panel"><h2>Billing</h2><p style="color:var(--ash)">Update your card, download receipts or cancel.</p>' +
          '<label class="seat-n promo"><span>Discount code</span><input type="text" id="promo" autocomplete="off" autocapitalize="characters" spellcheck="false" placeholder="Optional"></label>' +
          '<p style="color:var(--ash);font-size:var(--step--1)">Used for the next plan change or add-on you check out.</p><div>' +
          (me.billing ? '<button class="btn" data-portal>Manage billing</button>' : '<span class="lock">Nothing billed to this email yet.</span>') + "</div></div>" +
        '<div class="panel"><h2>Signed in</h2><p>' + esc(me.email) + '</p><p style="color:var(--ash)">On a shared church computer, sign out when you\'re done.</p><div><button class="btn" data-logout>Sign out</button></div><details class="acct-del" style="margin-top:14px"><summary style="cursor:pointer;color:var(--ash)">Delete my account</summary><p style="color:var(--ash);margin:8px 0">This asks us to delete your account and everything saved in it: designs, colors, sizes and community posts. We do it within 30 days and email you when it\'s done. Cancel a membership first so it doesn\'t renew.</p><button class="btn" type="button" data-delete-account>Ask to delete my account</button><p class="fine-note" data-delete-msg role="status"></p></details></div>' +
      "</div>";
    wireSeatBuy(root, P);
    root.querySelectorAll("[data-portal]").forEach(function (b) { b.addEventListener("click", function () { openPortal(b); }); });
    // the code typed next to the button that was clicked, or the one in the Billing panel
    var promoVal = function (btn) {
      var row = btn && btn.closest && btn.closest(".panel"), near = row && row.querySelector(".promo-in");
      var v = near && near.value.trim(); if (v) return v;
      var el = $("#promo"); return el ? el.value.trim() : "";
    };
    function billing(body, btn) {
      if (!SALES_OPEN && !(r && r.beta) && !PAYING) { toast("Billing changes open when the full beta launches."); return; }
      btn.classList.add("busy");
      body.promo = promoVal(btn);
      post("/api/billing", body).then(function (j) {
        if (j.url) { location.href = j.url; return; }          // Stripe's page: review the charge, agree and pay
        if (j.checkout) { checkout(j.checkout.kind, { product: j.checkout.product, seats: 1, promo: body.promo }, btn); return; }
        if (j.scheduled) toast("Cancelled at the end of your paid year. You keep it until then.");
        location.reload();
      }).catch(function (e) { toast(e.message); btn.classList.remove("busy"); });
    }
    root.querySelectorAll("[data-addseat]").forEach(function (b) { b.addEventListener("click", function () {
      if (!SALES_OPEN && !PAYING) { toast("Plans open Monday, Nov 30."); return; }
      checkout("seat", { product: b.dataset.addseat, seats: 1, promo: promoVal(b) }, b);
    }); });
    root.querySelectorAll("[data-cancelask]").forEach(function (b) { b.addEventListener("click", function () { var c = b.closest(".cancel-row").querySelector(".cancel-confirm"); c.hidden = false; b.hidden = true; }); });
    root.querySelectorAll("[data-cancelno]").forEach(function (b) { b.addEventListener("click", function () { var row = b.closest(".cancel-row"); row.querySelector(".cancel-confirm").hidden = true; row.querySelector("[data-cancelask]").hidden = false; }); });
    root.querySelectorAll("[data-cancel]").forEach(function (b) { b.addEventListener("click", function () { billing({ action: "cancel", product: b.dataset.cancel }, b); }); });
    root.querySelectorAll("[data-resume]").forEach(function (b) { b.addEventListener("click", function () { billing({ action: "resume", product: b.dataset.resume }, b); }); });
    root.querySelectorAll("[data-keep]").forEach(function (b) { b.addEventListener("click", function () { billing({ action: "keepSeats", product: b.dataset.keep }, b); }); });
    root.querySelectorAll("[data-seats]").forEach(function (b) { b.addEventListener("click", function () { billing({ action: "seats", product: b.dataset.seats, seats: +b.dataset.n }, b); }); });
    root.querySelectorAll("[data-tier]").forEach(function (b) { b.addEventListener("click", function () { billing({ action: "plan", product: b.dataset.product, tier: b.dataset.tier }, b); }); });
    root.querySelectorAll("[data-betalive]").forEach(function (b) { b.addEventListener("click", function () { var n = +b.parentNode.querySelector("input").value | 0; billing({ action: "addLive", tier: b.dataset.betalive, seats: Math.max(1, Math.min(50, n)) }, b); }); });
    root.querySelectorAll("[data-removelive]").forEach(function (b) { b.addEventListener("click", function () { billing({ action: "removeLive" }, b); }); });
    root.querySelectorAll("[data-paybeta]").forEach(function (b) { b.addEventListener("click", function () { checkout(b.dataset.paybeta, { seats: +b.dataset.n }, b); }); });
    var devList = root.querySelector("[data-devices]");
    function loadDevices() {
      getJSON("/api/devices").then(function (j) {
        var ds = j.devices || [], lim = (me.limits && me.limits.devices) || {};
        var row = function (dv) {
          return '<li style="display:flex;gap:12px;align-items:center;justify-content:space-between;padding:8px 0;border-bottom:1px solid var(--line)"><span><b>' + esc(dv.name) + "</b> · " + esc(/win/.test(dv.app) ? "Windows" : "Mac") +
            '<br><span style="color:var(--ash);font-size:var(--step--1)">Last used ' + esc(new Date(dv.lastSeen).toLocaleDateString()) + '</span></span><button class="btn" type="button" data-rm="' + esc(dv.id) + '">Remove</button></li>';
        };
        // one group per app: Altar Render computers, then Altar Live computers, each with "used of allowed"
        devList.innerHTML = [["render", "Altar Render"], ["live", "Altar Live"]].map(function (g) {
          var mine = ds.filter(function (dv) { return (/^live/.test(dv.app) ? "live" : "render") === g[0]; });
          var allowed = lim[g[0]] || 0;
          if (!mine.length && (!allowed || (g[0] === "live" && !LIVE_PUBLIC))) return "";   // Live stays out of sight until it launches, unless a computer already signed in to it
          return '<li class="dev-group"><h3>' + g[1] + ' <span class="mono">' + mine.length + " of " + allowed + "</span></h3><ul>" +
            (mine.length ? mine.map(row).join("") : '<li style="color:var(--ash);padding:6px 0">No computers signed in yet.</li>') + "</ul></li>";
        }).join("") || '<li style="color:var(--ash)">No computers signed in yet.</li>';
        devList.querySelectorAll("[data-rm]").forEach(function (b) {
          b.addEventListener("click", function () { b.classList.add("busy"); post("/api/devices", { remove: b.dataset.rm }).then(function () { location.reload(); }).catch(function (e) { toast(e.message); b.classList.remove("busy"); }); });
        });
      }).catch(function () { devList.innerHTML = '<li style="color:var(--ash)">Couldn\'t load your computers. Refresh to try again.</li>'; });
    }
    loadDevices();
    if (location.hash) { var t = document.getElementById(location.hash.slice(1)); if (t) t.scrollIntoView(); }
  };

  pages.signin = function (d) {
    var root = $("#auth-root");
    var next = qs.get("next") || "/account";
    if (!/^\/(?![\/\\])/.test(next)) next = "/account";
    if (d.me && d.me.email) { location.replace(next); return; }
    silk($("#auth"), "auth-gl", 0.55);

    var notice = "";
    if (qs.get("expired")) notice = '<div class="notice">That sign-in link has expired. Send yourself a new one below.</div>';
    if (/^\/redeem\//.test(next)) notice = "";   // invites explain themselves in the heading (two steps: account, then church details)
    if (qs.get("checkout") === "pending") notice = '<div class="notice">We\'re confirming your payment. Sign in with the email you used at checkout to see your downloads.</div>';
    var email = "";
    try { email = localStorage.getItem("al_email") || ""; } catch (e) {}

    var invite = (next.match(/^\/redeem\/([A-Za-z0-9-]+)$/) || [])[1];
    // Invites (Matthew 2026-11-16): step 1 makes the account (Clerk sign-up), step 2 is the church form on /redeem. Someone who
    // already has an account follows "Sign in" (?have=1), which shows the sign-in box instead; both come back to the form.
    var have = !!qs.get("have"), upUrl = "/signin?next=" + encodeURIComponent(next), inUrl = upUrl + "&have=1", newUrl = upUrl + "&up=1";
    // Public launch (Matthew 2026-11-22): coming from the Studio, or ?up=1, starts on "create a free account"; ?have=1 on sign-in. Each links to the other.
    var up = !have && !invite && !!qs.get("up");   // 2026-11-25: the Studio no longer defaults to Create account; people who already had one went in circles
    if (!CLERK) { root.innerHTML = '<span class="label">Members</span><h1>Sign-in is <em>unavailable.</em></h1><p class="auth-sub">Refresh in a minute. If it keeps happening, email matthew@altarloops.com.</p>'; return; }
    return clerkSignIn();

    function clerkSignIn() {
      root.innerHTML =
        '<span class="label">' + (invite ? "Invite · Step 1 of 2" : "Members") + "</span>" +
        (invite ? (have ? "<h1>Sign in to <em>claim it.</em></h1>" : "<h1>Create your <em>account.</em></h1>") : (up ? "<h1>Create your <em>free account.</em></h1>" : /^\/studio/.test(next) ? "<h1>Sign in or create your <em>free account.</em></h1>" : "<h1>Welcome <em>back.</em></h1>")) +
        '<p class="auth-sub">' + (invite
          ? (have ? "Sign in with the email or Google account you already use with Altar Loops. Next, you'll tell us about your church and claim your free beta access."
                  : "You're invited to the Altar Loops beta. First make your free account with your email or Google (no card needed). Next, you'll tell us about your church and claim your beta access.")
          : (up ? "Your email or Google, no card needed. The Studio is free to use." : "Enter your email or use Google. Already have an account? This signs you in. New here? It makes your free account, no card needed.")) + "</p>" +
        notice +
        '<div id="clerk-signin" class="clerk-box"><p class="auth-sub">Loading sign-in…</p></div>' +
        '<p class="auth-msg" role="alert" id="clerk-msg"></p>' +
        (invite ? ""   // Clerk's own footer links between sign-up and sign-in (signInUrl / signUpUrl below)
                : (up ? '<p class="auth-foot">Already have an account? <a href="' + inUrl + '">Sign in</a>.</p>' : '<p class="auth-foot">New here? <a href="' + newUrl + '">Create a free account</a>. The Studio is free to use.</p>'));
      var box = $("#clerk-signin"), msg = $("#clerk-msg");
      function load(src, attrs) {
        return new Promise(function (ok, bad) {
          var sc = document.createElement("script"); sc.src = src; sc.async = true; sc.crossOrigin = "anonymous";
          Object.keys(attrs || {}).forEach(function (k) { sc.setAttribute(k, attrs[k]); });
          sc.onload = ok; sc.onerror = function () { bad(new Error("Sign-in couldn't load. Check your connection and refresh.")); };
          document.head.appendChild(sc);
        });
      }
      var base = "https://" + CLERK.fapi + "/npm/";
      // 2026-11-26: after a new sign-up Clerk used to send people to "/" before the site cookie was set, so the first page
      // they saw still said Sign in. Every finished Clerk step now comes back here, which swaps the Clerk session for the
      // site's and then opens `next`.
      var back = location.origin + "/signin?next=" + encodeURIComponent(next);
      var exchanging = false;
      function exchange(C, sess) {
        if (exchanging) return; exchanging = true;
        box.innerHTML = '<p class="auth-sub">Signing you in…</p>';
        (sess || C.session).getToken().then(function (token) { return post("/api/auth/clerk", { token: token }); })
          .then(function (r) {
            var sent = false; try { sent = !!sessionStorage.getItem("al_code_sent"); } catch (e) {}
            if (r && r.verified === false && !sent) {   // email the code now; the Studio opens without waiting for it
              try { sessionStorage.setItem("al_code_sent", "1"); } catch (e) {}
              return Promise.race([sendCode(C).catch(function () {}), new Promise(function (ok) { setTimeout(ok, 4000); })]).then(function () { location.replace(next); });
            }
            location.replace(next);
          })
          .catch(function (err) {
            if (err.data && err.data.verify) { exchanging = false; msg.textContent = err.message; verifyBox(box, true, function () { location.replace(next); }); return; }
            // Never a dead end: if the Clerk handoff fails (settings, keys, an outage), fall back to the emailed code
            // for the same address, which opens the same account.
            exchanging = false;
            console.error("Clerk handoff:", err.message);
            msg.textContent = err.message;
            box.innerHTML = '<div style="display:flex;gap:10px;flex-wrap:wrap"><button class="btn primary" type="button" id="clerk-again">Try again</button><button class="btn" type="button" id="clerk-retry">Use a different account</button></div>';
            $("#clerk-again").addEventListener("click", function () { msg.textContent = ""; exchange(C); });
            $("#clerk-retry").addEventListener("click", function () { C.signOut().then(function () { location.reload(); }); });
          });
      }
      load(base + "@clerk/ui@1.41.2/dist/ui.browser.js")
        .then(function () { return load(base + "@clerk/clerk-js@6.40.1/dist/clerk.browser.js", { "data-clerk-publishable-key": CLERK.pk }); })
        .then(function () {
          var C = window.Clerk;
          return C.load({
            ui: { ClerkUI: window.__internal_ClerkUICtor },
            signInForceRedirectUrl: back, signUpForceRedirectUrl: back,
            appearance: { variables: { colorBackground: "#0e0d10", colorText: "#ece5da", colorTextSecondary: "#9a929e", colorPrimary: "#ece5da",
              colorTextOnPrimaryBackground: "#050406", colorInputBackground: "#0a090c", colorInputText: "#ece5da", colorDanger: "#ff6a2c",
              fontFamily: '"Inter Tight", system-ui, sans-serif', borderRadius: "10px" },
              // the page already has its heading; Clerk's box sits flat inside the auth card
              elements: { formFieldInput: { border: "1px solid #6f6875", background: "#1c1920" }, otpCodeFieldInput: { border: "1px solid #b9b1bd", background: "#24202a", color: "#fff", fontSize: "20px" },
                header: { display: "none" }, rootBox: { width: "100%" }, cardBox: { width: "100%", boxShadow: "none", border: "none", background: "transparent" },
                card: { background: "transparent", boxShadow: "none", padding: "4px 0 0" }, footer: { background: "transparent" } } },
          }).then(function () { return C; });
        })
        .then(function (C) {
          if (qs.get("signout")) return C.signOut().then(function () { location.replace("/"); });
          if (C.session) return exchange(C);
          box.innerHTML = "";
          if ((invite || up) && !have) {
            C.mountSignUp(box, { signInUrl: inUrl, forceRedirectUrl: back, signInForceRedirectUrl: back });
            // Clerk's sign-up draws an empty box when this browser already holds a Clerk sign-in (for example one still waiting on
            // the Terms step): Matthew 2026-11-16, "confusing". Then show the sign-in box instead, which picks that sign-in up.
            setTimeout(function () {
              // only a visible field or button counts: an empty Clerk card still holds hidden markup
              var shown = [].some.call(box.querySelectorAll("input, button"), function (el) { return el.type !== "hidden" && el.offsetParent !== null; });
              if (exchanging || shown) return;
              var sess = C.client && C.client.sessions && C.client.sessions[0];
              var who = sess && sess.user && sess.user.primaryEmailAddress ? sess.user.primaryEmailAddress.emailAddress : "";
              var h = root.querySelector("h1"), sub = root.querySelector(".auth-sub");
              if (h) h.innerHTML = "Almost <em>there.</em>";
              if (sub) sub.textContent = who ? "This browser is already signed in as " + who + ". Continue with that account, or use a different email." : "This browser has an unfinished sign-in. Start over with your email or Google.";
              try { C.unmountSignUp(box); } catch (e) {}
              box.innerHTML = '<div style="display:flex;flex-direction:column;gap:10px">' +
                (sess ? '<button class="btn primary" type="button" id="inv-continue"></button>' : "") +
                '<button class="btn' + (sess ? "" : " primary") + '" type="button" id="inv-fresh">Use a different email</button></div>';
              var cont = document.getElementById("inv-continue");
              if (cont) { cont.textContent = who ? "Continue as " + who : "Continue"; cont.addEventListener("click", function () { exchange(C, sess); }); }
              document.getElementById("inv-fresh").addEventListener("click", function () { C.signOut().then(function () { location.reload(); }); });
            }, 2500);
          }
          else C.mountSignIn(box, { withSignUp: true, signUpUrl: invite ? upUrl : newUrl, forceRedirectUrl: back, signUpForceRedirectUrl: back });
          if (!document.getElementById("signin-terms")) { var tn = document.createElement("p"); tn.id = "signin-terms"; tn.className = "fine-note";
            tn.innerHTML = 'By signing in or creating an account you agree to our <a href="/legal#terms">Terms</a> and <a href="/legal#privacy">Privacy policy</a>.';
            box.parentNode.insertBefore(tn, box.nextSibling); }
          C.addListener(function (e) { if (e.session) exchange(C); });
        })
        .catch(function () {
          msg.textContent = "Sign-in couldn't load. Check your connection, then try again.";
          box.innerHTML = '<button class="btn primary" type="button" onclick="location.reload()">Try again</button>';
        });
      // and if it is merely slow, offer the code sign-in after 12 seconds
      setTimeout(function () {
        if (!exchanging && box.querySelector(".auth-sub")) {
          box.insertAdjacentHTML("beforeend", '<p class="auth-foot"><button type="button" class="linkish" onclick="location.reload()">Taking a while? Reload the page</button></p>');
        }
      }, 12000);
    }

  };

  // App sign-in: Altar Render / Altar Live open /activate?code=XXXX-XXXX; the signed-in member approves that computer.
  pages.activate = function (d) {
    var root = $("#auth-root");
    var code = (qs.get("code") || "").toUpperCase().replace(/[^A-Z0-9]/g, "").replace(/^(.{4})(.{4})$/, "$1-$2");
    if (!(d.me && d.me.email)) { location.replace("/signin?next=" + encodeURIComponent("/activate" + (code ? "?code=" + code : ""))); return; }
    silk($("#auth"), "auth-gl", 0.55);
    var APPNAME = { "render-mac": "Altar Render", "render-win": "Altar Render", "live-mac": "Altar Live", "live-win": "Altar Live" };
    function askCode(msg) {
      root.innerHTML = '<span class="label">Apps</span><h1>Sign in <em>an app.</em></h1><p class="auth-sub">Enter the code your app is showing.</p>' +
        '<form class="form" id="f-code" novalidate><div class="field"><label for="code">Code</label><input id="code" class="code-input" autocomplete="off" autocapitalize="characters" spellcheck="false" placeholder="XXXX-XXXX" maxlength="9"></div>' +
        '<button class="btn primary" type="submit">Continue</button><p class="auth-msg" role="alert">' + esc(msg || "") + "</p></form>";
      $("#f-code").addEventListener("submit", function (e) { e.preventDefault(); location.replace("/activate?code=" + encodeURIComponent($("#code").value.trim())); });
    }
    if (!/^[A-Z0-9]{4}-[A-Z0-9]{4}$/.test(code)) return askCode();
    root.innerHTML = '<span class="label">Apps</span><h1>Checking <em>the code…</em></h1>';
    getJSON("/api/device/approve?code=" + encodeURIComponent(code)).then(function (info) {
      root.innerHTML = '<span class="label">Apps</span><h1>Sign in <em>' + esc(APPNAME[info.app] || "the app") + '?</em></h1>' +
        '<p class="auth-sub">On <b>' + esc(info.name) + "</b>, as <b>" + esc(d.me.email) + "</b>. Check the app shows <b class=\"mono\">" + esc(code) + "</b>. If it doesn't, or you didn't just click Sign in in the app, choose Not me.</p>" +
        '<p class="auth-sub">By approving, you accept the <a href="/legal#apps" target="_blank" rel="noopener">app license and terms</a> for this computer.</p>' +
        '<div style="display:flex;gap:10px;flex-wrap:wrap"><button class="btn primary" type="button" id="dev-ok">Approve this computer</button><button class="btn" type="button" id="dev-no">Not me</button></div><p class="auth-msg" role="alert"></p>';
      function decide(ok, btn) {
        btn.classList.add("busy");
        post("/api/device/approve", { code: code, approve: ok }).then(function () {
          root.innerHTML = ok
            ? '<span class="label">Apps</span><h1>You\'re <em>signed in.</em></h1><p class="auth-sub">Go back to ' + esc(APPNAME[info.app] || "the app") + ". It finishes signing in by itself in a few seconds. You can remove this computer any time from <a href=\"/account#render\">your account</a>.</p>"
            : '<span class="label">Apps</span><h1>Turned <em>down.</em></h1><p class="auth-sub">That computer was not signed in. You can close this page.</p>';
        }).catch(function (e) { root.querySelector(".auth-msg").textContent = e.message; btn.classList.remove("busy"); });
      }
      $("#dev-ok").addEventListener("click", function () { decide(true, this); });
      $("#dev-no").addEventListener("click", function () { decide(false, this); });
    }).catch(function () { askCode("That code has expired or was already used. Click Sign in in the app again for a new one."); });
  };

  pages.custom = function (d) {
    var P = d.site.plans;
    $("#size-price").textContent = money(P.customSize.price);
    $("#visuals-price").textContent = money(P.customVisuals.price);
    if (qs.get("brief")) { var vb = $("#v-brief"); if (vb && !vb.value) vb.value = qs.get("brief"); }   // a design sent from /studio
    if (!PACKS) { var sz = $("#size"); if (sz) sz.remove(); return; }
    var sel = $("#size-pack");
    d.catalog.forEach(function (p) {
      var o = document.createElement("option");
      o.value = p.slug; o.textContent = p.name;
      if (qs.get("pack") === p.slug) o.selected = true;
      sel.appendChild(o);
    });
    document.querySelectorAll("[data-preset]").forEach(function (b) {
      b.addEventListener("click", function () {
        var wh = b.dataset.preset.split("x");
        $("#size-w").value = wh[0]; $("#size-h").value = wh[1];
      });
    });
    var sf = $("#size-form");
    if (!SALES_OPEN) {
      var sb = sf.querySelector("button[type=submit]");
      sb.textContent = "Available Monday, Nov 30"; sb.disabled = true;
      var pay = $("#size-pay"); if (pay) pay.textContent = "Custom sizes can be ordered when the full beta launches.";
    }
    sf.addEventListener("submit", function (e) {
      e.preventDefault();
      if (!sf.reportValidity()) return;
      checkout("custom-size", { pack: sel.value, width: sf.width.value, height: sf.height.value, notes: sf.notes.value }, sf.querySelector("button[type=submit]"));
    });
    var vf = $("#visuals-form");
    vf.addEventListener("submit", function (e) {
      e.preventDefault();
      if (!vf.reportValidity()) return;
      var btn = vf.querySelector("button[type=submit]"), msg = $("#visuals-msg");
      if (PREVIEW) { msg.textContent = "Preview only: requests open when the site launches."; return; }
      btn.classList.add("busy");
      var body = {};
      new FormData(vf).forEach(function (v, k) { body[k] = v; });
      post("/api/request", body)
        .then(function () { vf.reset(); msg.textContent = "Got it. We'll reply by email with next steps. A copy is on its way to your inbox."; })
        .catch(function (err) { msg.textContent = err.message; })
        .then(function () { btn.classList.remove("busy"); });
    });
  };

  document.addEventListener("click", function (e) {
    var b = e.target.closest && e.target.closest("[data-delete-account]"); if (!b) return;
    var m = b.parentNode.querySelector("[data-delete-msg]");
    if (b.dataset.sure !== "1") { b.dataset.sure = "1"; b.textContent = "Yes, ask to delete my account"; if (m) m.textContent = "Press again to confirm."; return; }
    b.classList.add("busy");
    post("/api/delete-request").then(function () { b.remove(); if (m) m.textContent = "Request sent. We'll email you to confirm, and again when it's done."; })
      .catch(function (er) { b.classList.remove("busy"); if (m) m.textContent = er.message; });
  });
  pages.legal = function () {};

  pages.beta = function () {
    var f = $("#beta-form"), msg = $("#beta-msg"), btn = f.querySelector("button[type=submit]");
    f.addEventListener("submit", function (e) {
      e.preventDefault();
      if (!f.reportValidity()) return;
      if (PREVIEW) { msg.textContent = "Preview only: signups open when the site launches."; return; }
      btn.classList.add("busy");
      var body = {};
      new FormData(f).forEach(function (v, k) { body[k] = v; });
      post("/api/beta-signup", body)
        .then(function () { if (window.fbq) fbq("track", "Lead"); else try { localStorage.setItem("al_lead", "1"); } catch (e) {} f.reset(); msg.textContent = "You're on the list. We'll email you when the full beta opens."; })
        .catch(function (err) { msg.textContent = err.message; })
        .then(function () { btn.classList.remove("busy"); });
    });
  };

  /* ---------- motion ---------- */
  var io = "IntersectionObserver" in window;

  // Hero headline: each word rises out of a mask, then the rest of the pane settles in.
  var introDone = Promise.resolve(), finishIntro = null;
  var silkWarm = Promise.resolve(), warmed = null;
  function heroIntro() {
    var h1 = $(".hero h1");
    if (!h1 || reduceMotion) return;
    introDone = new Promise(function (res) { finishIntro = res; });
    var i = 0;
    (function wrap(node) {
      Array.prototype.slice.call(node.childNodes).forEach(function (c) {
        if (c.nodeType === 3) {
          var frag = document.createDocumentFragment();
          c.textContent.split(/(\s+)/).forEach(function (w) {
            if (!w) return;
            if (/^\s+$/.test(w)) { frag.appendChild(document.createTextNode(w)); return; }
            var o = document.createElement("span"), inner = document.createElement("span");
            o.className = "w"; inner.textContent = w; inner.style.animationDelay = (0.15 + i++ * 0.07) + "s";
            o.appendChild(inner); frag.appendChild(o);
          });
          node.replaceChild(frag, c);
        } else if (c.nodeType === 1) wrap(c);
      });
    })(h1);
    h1.setAttribute("aria-label", h1.textContent.replace(/\s+/g, " ").trim());
    var root = document.documentElement, started = false;
    root.classList.add("pre-intro");
    function go() {
      if (started) return;
      started = true;
      requestAnimationFrame(function () { root.classList.remove("pre-intro"); root.classList.add("intro"); });
      setTimeout(finishIntro, 1900); // heavy page work waits until the words and the server have landed
    }
    // Safari resolves document.fonts.ready immediately if no font has been requested yet, then swaps every face
    // mid-animation. Ask for each face by name, and let the silk draw its first frames, before the words move.
    var faces = ['400 1em "Gloock"', 'italic 400 1em "Instrument Serif"', '400 1em "Inter Tight"', '500 1em "Inter Tight"', '400 1em "IBM Plex Mono"'];
    var fontsIn = document.fonts && document.fonts.load
      ? Promise.all(faces.map(function (f) { return document.fonts.load(f).catch(function () {}); }))
      : Promise.resolve();
    Promise.all([fontsIn, silkWarm]).then(go);
    setTimeout(go, 2000); // never hold the headline longer than this
  }

  // Sections and cards drift up out of a slight blur as they scroll in. Only things below the fold at load
  // get the pre-state, and it's never fully hidden, so the page reads even if this never runs.
  function reveals() {
    if (reduceMotion || !io) return;
    var els = document.querySelectorAll(".section-head, .card, .point, .plan, .panel, .pack .tree, .files, .rule, details, .foot-cta, .foot-grid");
    var fold = window.innerHeight;
    var ob = new IntersectionObserver(function (entries) {
      entries.forEach(function (e) {
        if (!e.isIntersecting) return;
        e.target.classList.remove("pre");
        ob.unobserve(e.target);
      });
    }, { rootMargin: "0px 0px -8% 0px" });
    els.forEach(function (el) {
      if (el.getBoundingClientRect().top < fold * 0.92) return;
      var sib = el.parentElement ? Array.prototype.indexOf.call(el.parentElement.children, el) : 0;
      el.style.transitionDelay = Math.min(sib % 4, 3) * 0.08 + "s";
      el.classList.add("rv", "pre");
      ob.observe(el);
    });
  }

  // Stat numbers count up from zero when they scroll into view; at rest they show the real figure.
  function countUps() {
    if (reduceMotion || !io) return;
    var ob = new IntersectionObserver(function (entries) {
      entries.forEach(function (e) {
        if (!e.isIntersecting) return;
        ob.unobserve(e.target);
        var el = e.target, to = parseInt(el.textContent, 10), t0 = performance.now();
        if (!(to > 0)) return;
        (function tick(t) {
          var k = Math.min(1, (t - t0) / 1400), ease = 1 - Math.pow(1 - k, 4);
          el.textContent = Math.round(to * ease);
          if (k < 1) requestAnimationFrame(tick);
        })(t0);
      });
    }, { threshold: 0.6 });
    document.querySelectorAll(".fact strong").forEach(function (el) { ob.observe(el); });
  }

  // The hero's reeded pane reacts to scroll: --sp runs 0 to 1 as the hero scrolls away (see .pane-reeds in styles.css).
  function scrollReeds() {
    var pane = $(".hero .pane"), hero = $(".hero");
    if (!pane || !hero || reduceMotion) return;
    var queued = false;
    function update() {
      queued = false;
      var p = Math.min(1, Math.max(0, window.scrollY / Math.max(1, hero.offsetHeight)));
      pane.style.setProperty("--sp", p.toFixed(4));
    }
    window.addEventListener("scroll", function () { if (!queued) { queued = true; requestAnimationFrame(update); } }, { passive: true });
    update();
  }

  // A soft light follows the pointer across glass surfaces.
  function pointerLight() {
    if (!canHover || reduceMotion) return;
    document.addEventListener("pointermove", function (e) {
      var el = e.target.closest && e.target.closest(".pane, .thumb, .plan, .stage, .side");
      if (!el) return;
      var r = el.getBoundingClientRect();
      el.style.setProperty("--mx", ((e.clientX - r.left) / r.width * 100).toFixed(1) + "%");
      el.style.setProperty("--my", ((e.clientY - r.top) / r.height * 100).toFixed(1) + "%");
    }, { passive: true });
  }

  // The hero loop drifts slower than the page.
  function parallax() {
    var v = $(".hero-gl") || $(".hero video");
    if (!v || reduceMotion) return;
    var ticking = false;
    window.addEventListener("scroll", function () {
      if (ticking) return;
      ticking = true;
      requestAnimationFrame(function () {
        var y = window.scrollY;
        if (y < window.innerHeight * 1.2) v.style.transform = "translate3d(0," + (y * 0.28).toFixed(1) + "px,0) scale(1.06)";
        ticking = false;
      });
    }, { passive: true });
  }

  // Hero background: a live, resolution-independent shader (domain-warped silk light in the brand's teal and ember),
  // drawn by the GPU at the screen's own resolution. Falls back to the hero video if WebGL is missing.
  var HERO_FRAG = [
    "precision highp float;",
    "uniform vec2 r; uniform float t; uniform vec2 m; uniform float k;",
    "float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}",
    "float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);",
    " return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}",
    "float fbm(vec2 p){float v=0.,a=.5;mat2 R=mat2(.8,.6,-.6,.8);",
    " for(int i=0;i<4;i++){v+=a*n(p);p=R*p*2.03;a*=.5;}return v/.9375;}",
    "void main(){",
    " vec2 uv=gl_FragCoord.xy/r, p=(gl_FragCoord.xy-.5*r)/r.y; float T=t*.045;",
    " vec2 q=vec2(fbm(p*1.3+vec2(0.,T)),fbm(p*1.3+vec2(5.2,1.3)-T));",
    " vec2 w=vec2(fbm(p*1.5+2.4*q+vec2(1.7,9.2)+T*1.3),fbm(p*1.5+2.4*q+vec2(8.3,2.8)-T*.8));",
    " float f=fbm(p*1.1+2.8*w+vec2(0.,-T*.5));",
    " float ridge=pow(1.-abs(sin(f*5.+w.x*2.2)),4.);",
    " vec3 ink=vec3(.03,.028,.04), deep=vec3(.03,.13,.19), teal=vec3(.10,.58,.72), ember=vec3(1.,.38,.12), soft=vec3(1.,.72,.52);",
    " vec3 c=mix(ink,deep,smoothstep(.2,.8,f));",
    " c+=teal*smoothstep(.45,.95,w.y)*.75*smoothstep(.3,.7,f);",
    " c+=ember*smoothstep(.36,.75,q.x*w.x*1.7)*.85;",
    " c+=soft*pow(smoothstep(.5,.85,f*w.x*1.55),2.)*.55;",
    " c+=mix(teal*1.8,soft,smoothstep(.4,.7,w.x))*ridge*.42*smoothstep(.3,.75,f);",
    " float d=length(p-m); c+=soft*.12*exp(-d*d*2.2);",
    " c*=mix(.3,1.,smoothstep(-.8,.35,p.x));",
    " c*=1.-.35*pow(length(uv-vec2(.62,.5))*1.3,2.4);",
    " c=1.-exp(-c*1.55*k);",
    " c+=(h(gl_FragCoord.xy+fract(t))-.5)/255.;",  // dither: no banding in the dark gradients
    " gl_FragColor=vec4(max(c,0.),1.);",
    "}"
  ].join("\n");

  // Draws the silk shader into a canvas at the back of `host`. Returns false if WebGL isn't available.
  function silk(host, cls, k) {
    var cv = document.createElement("canvas");
    cv.className = cls; cv.setAttribute("aria-hidden", "true");
    var gl = cv.getContext("webgl", { antialias: false, alpha: false, powerPreference: "low-power" });
    if (!gl) return false;
    function sh(type, src) { var o = gl.createShader(type); gl.shaderSource(o, src); gl.compileShader(o); return gl.getShaderParameter(o, gl.COMPILE_STATUS) ? o : null; }
    var vs = sh(gl.VERTEX_SHADER, "attribute vec2 a;void main(){gl_Position=vec4(a,0.,1.);}"), fs = sh(gl.FRAGMENT_SHADER, HERO_FRAG);
    if (!vs || !fs) return false;
    var pr = gl.createProgram(); gl.attachShader(pr, vs); gl.attachShader(pr, fs); gl.linkProgram(pr);
    if (!gl.getProgramParameter(pr, gl.LINK_STATUS)) return false;
    gl.useProgram(pr);
    gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
    gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);
    var uR = gl.getUniformLocation(pr, "r"), uT = gl.getUniformLocation(pr, "t"), uM = gl.getUniformLocation(pr, "m");
    gl.uniform1f(gl.getUniformLocation(pr, "k"), k);

    host.insertBefore(cv, host.firstChild);
    var scale = 0.5; // the field is soft, so half CSS resolution looks the same and costs a fraction (big win on Retina)
    var mx = 0.4, my = 0, tx = mx, ty = my, visible = false, t0 = performance.now() - 40000;
    function size() {
      // resizing a canvas wipes it, so skip no-op resizes (Safari fires them as its toolbar slides while scrolling)
      // and redraw at once, so there is never a blank frame
      var w = Math.max(2, Math.round(cv.clientWidth * scale)), h = Math.max(2, Math.round(cv.clientHeight * scale));
      if (w === cv.width && h === cv.height) return;
      cv.width = w; cv.height = h;
      gl.viewport(0, 0, w, h);
      draw(performance.now());
    }
    var frames = 0;
    function draw(now) {
      if (++frames === 3 && cls === "hero-gl" && warmed) warmed();
      mx += (tx - mx) * 0.04; my += (ty - my) * 0.04;
      gl.uniform2f(uR, cv.width, cv.height);
      gl.uniform1f(uT, (now - t0) / 1000);
      gl.uniform2f(uM, mx, my);
      gl.drawArrays(gl.TRIANGLES, 0, 3);
    }
    var last = 0;
    function loop(now) {
      if (visible && !document.hidden && now - last > 30) { last = now; draw(now); } // ~30 fps is plenty for slow silk
      requestAnimationFrame(loop);
    }
    size();
    window.addEventListener("resize", size);
    if (window.ResizeObserver) new ResizeObserver(size).observe(cv);
    if (io) new IntersectionObserver(function (e) { visible = e[0].isIntersecting; }).observe(cv); else visible = true;
    host.addEventListener("pointermove", function (e) {
      var b = cv.getBoundingClientRect();
      tx = (e.clientX - b.left - b.width / 2) / b.height;
      ty = -(e.clientY - b.top - b.height / 2) / b.height;
    }, { passive: true });
    draw(performance.now());
    // footer and sign-in fields fade in after their first frames instead of popping in (the hero has its own intro)
    if (cls !== "hero-gl") requestAnimationFrame(function () { requestAnimationFrame(function () { cv.classList.add("on"); }); });
    if (!reduceMotion) requestAnimationFrame(loop);
    return true;
  }

  function heroShader() {
    var hero = $(".hero"), video = hero && hero.querySelector("video");
    // a hero video marked data-keep is the background itself (Halftone Horizon 01 since 2026-10-30), so no shader
    if (video && video.hasAttribute("data-keep")) return;
    if (hero) silkWarm = new Promise(function (res) { warmed = res; setTimeout(res, 1200); });
    if (hero && silk(hero, "hero-gl", 0.88) && video) { video.pause(); video.remove(); }
  }

  var headGuess = cachedMe();
  header(headGuess);
  // confirm the remembered header as soon as /api/me answers (not after the home intro)
  data.then(function (d) {
    if (!d.me || d.me.offline) { if (SPECIAL) header(headGuess); return; }   // the launch-special bar needs site.json, so redraw once it's in
    var was = !!headGuess, now = !!d.me.email; rememberMe(d.me);
    if (was || now || SPECIAL) header(d.me);
  });
  heroShader();
  heroIntro();
  pointerLight();
  scrollReeds();
  parallax();

  // After the intro, the page is built one piece per idle moment: doing it all at once froze Safari for ~230 ms
  // right as the headline landed.
  var idleStep = window.requestIdleCallback ? function (f) { requestIdleCallback(f, { timeout: 400 }); } : function (f) { setTimeout(f, 30); };
  function inSteps(steps) {
    (function next() { var f = steps.shift(); if (!f) return; f(); if (steps.length) idleStep(next); })();
  }
  data.then(function (d) {
    return introDone.then(function () { return d; });
  }).then(function (d) {
    inSteps([
      function () { if (SALES_OPEN && !(d.me && d.me.email) && !headGuess) header(d.me); (pages[page] || function () {})(d); },
      reveals,
      countUps,
      function () { footer(d.catalog); }
    ]);
  }).catch(function () {
    footer([]);
    toast("Couldn't load the library. Refresh to try again.");
  });
})();

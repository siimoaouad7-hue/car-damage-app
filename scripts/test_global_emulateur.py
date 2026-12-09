"""Test global de MaScan avec l'émulateur Firebase : tout est local, comptes factices.

Usage : python scripts/test_global_emulateur.py <dossier_sortie> <photo.jpg>
Préparation : voir docs/firebase.md, section « Émulateur ».
App : http://localhost:8766 (construite avec FIREBASE_AUTH_EMULATOR), serveur :8001, émulateur :9099.
"""
import json, sys, time, pathlib, urllib.request
from playwright.sync_api import sync_playwright

URL = "http://localhost:8766/"
EMU = "http://127.0.0.1:9099"
PROJECT = "mascan-b1549"
OUT = pathlib.Path(sys.argv[1]); OUT.mkdir(parents=True, exist_ok=True)
PHOTO = sys.argv[2]
EMAIL = f"client{int(time.time())}@mascan.test"   # compte factice de l'émulateur
PASSWORD = "Essai-Emulateur-2026"                  # valeur de test, émulateur seulement
LOG = open(OUT / "journal.txt", "w", encoding="utf-8", buffering=1)
results = []


def log(msg):
    line = time.strftime("%H:%M:%S ") + msg
    print(line, flush=True); LOG.write(line + "\n")


def watch(resp):
    u = resp.url
    if any(h in u for h in (":8001", ":9099")) and "/emulator/" not in u:
        log(f"[réseau] {resp.status} {resp.request.method} {u.split('?')[0][-90:]}")


def semantics(page):
    # Bandeau « emulator mode » de Firebase : il cache la barre d'onglets.
    page.evaluate("document.querySelectorAll('#firebase-emulator-warning, body > p, body > div')"
                  ".forEach(e => { if ((e.textContent||'').includes('emulator mode')) e.remove(); })")
    ph = page.locator("flt-semantics-placeholder")
    if ph.count():
        ph.first.dispatch_event("click"); time.sleep(0.8)


def visible(page, text, timeout=15000):
    semantics(page)
    page.get_by_text(text, exact=False).first.wait_for(timeout=timeout)


def click(page, text, exact=False):
    page.get_by_text(text, exact=exact).first.click(timeout=10000); time.sleep(1.5); semantics(page)


def fill(page, label, value):
    box = page.get_by_role("textbox", name=label)
    if not box.count():
        box = page.get_by_label(label)
    box.first.click(timeout=8000); time.sleep(0.6)
    page.keyboard.type(value, delay=30); time.sleep(0.4)


def step(page, name, fn):
    try:
        fn(); results.append(("OK", name, ""))
    except Exception as e:
        results.append(("ECHEC", name, str(e).splitlines()[0][:200]))
    log(f"== {results[-1][0]} : {name} {results[-1][2]}")
    page.screenshot(path=str(OUT / f"{len(results):02d}.png"))


def open_verification_link():
    codes = json.load(urllib.request.urlopen(f"{EMU}/emulator/v1/projects/{PROJECT}/oobCodes"))["oobCodes"]
    link = [c for c in codes if c["email"] == EMAIL and c["requestType"] == "VERIFY_EMAIL"][-1]["oobLink"]
    urllib.request.urlopen(link).read()   # comme un clic sur le lien du mail
    log("[étape] lien de vérification ouvert (émulateur)")


with sync_playwright() as p:
    browser = p.chromium.launch(channel="msedge", headless=True)
    ctx = browser.new_context(viewport={"width": 430, "height": 900}, locale="fr-FR")
    page = ctx.new_page()
    page.on("console", lambda m: m.type in ("error", "warning") and log(f"[console {m.type}] {m.text[:300]}"))
    page.on("pageerror", lambda e: log(f"[erreur page] {str(e)[:300]}"))
    ctx.on("response", watch)

    page.goto(URL + "#/register", wait_until="networkidle"); time.sleep(3); semantics(page)

    def register():
        fill(page, "Nom complet", "Client Essai")
        fill(page, "Adresse email", EMAIL)
        fill(page, "Mot de passe", PASSWORD)
        page.get_by_role("checkbox").first.click(); time.sleep(0.5)
        click(page, "Créer mon compte")
        page.wait_for_url("**/verify-email**", timeout=20000)
    step(page, "Inscription e-mail → écran de vérification", register)

    def verify():
        open_verification_link()
        visible(page, "Galerie", 30000)
    step(page, "Lien ouvert → accueil (sondage toutes les 4 s)", verify)

    def scan():
        with page.expect_file_chooser(timeout=15000) as fc:
            click(page, "Galerie")
        fc.value.set_files(PHOTO)
        log("[étape] photo envoyée, analyse en cours")
        visible(page, "Pièces neuves", 120000)
        txt = " | ".join(t for t in page.locator("flt-semantics").all_inner_texts() if "DH" in t)[:300]
        log(f"[estimation neuf] {txt}")
    step(page, "Scan photo (galerie) → estimation", scan)

    def used():
        click(page, "Bonne occasion")
        txt = " | ".join(t for t in page.locator("flt-semantics").all_inner_texts() if "DH" in t)[:300]
        log(f"[estimation occasion] {txt}")
    step(page, "Estimation : neuf / occasion", used)

    def go_home():
        page.goto(URL + "#/home", wait_until="networkidle"); time.sleep(2); semantics(page)
    step(page, "Retour à l'accueil", go_home)

    def garages():
        click(page, "Garagistes", exact=True); visible(page, "Garagistes")
    step(page, "Onglet Garagistes", garages)

    def history():
        click(page, "Mes scans", exact=True); visible(page, "DH", 15000)
    step(page, "Onglet Mes scans (historique avec l'estimation)", history)

    def assistant():
        click(page, "Assistant", exact=True)
        click(page, "Neuf ou occasion : que choisir ?")
        page.get_by_text("L'expert écrit", exact=False).first.wait_for(state="detached", timeout=180000)
        time.sleep(1)
        log("[assistant] " + " | ".join(page.locator("flt-semantics").all_inner_texts())[-600:])
    step(page, "Assistant (Ollama) : question → réponse", assistant)

    def arabic():
        page.evaluate("localStorage.setItem('flutter.locale', JSON.stringify('ar'))")
        page.goto(URL + "#/home", wait_until="networkidle"); page.reload(wait_until="networkidle")
        time.sleep(4); semantics(page); time.sleep(1); semantics(page)
        d = page.evaluate("getComputedStyle(document.querySelector('flt-semantics-host, flutter-view') || document.body).direction")
        log(f"[arabe] direction de la page : {d}")
        visible(page, "المعرض", 15000)
    step(page, "Arabe : accueil connecté traduit", arabic)

    def arabic_chat():
        click(page, "المساعد", exact=True)
        box = page.get_by_role("textbox").first
        box.click(); page.keyboard.type("هل أصلح الصدام أم أغيره؟", delay=20)
        page.keyboard.press("Enter"); time.sleep(2)
        page.wait_for_timeout(1000)
        deadline = time.time() + 180
        before = len(" ".join(page.locator("flt-semantics").all_inner_texts()))
        while time.time() < deadline:
            time.sleep(3)
            txt = " | ".join(page.locator("flt-semantics").all_inner_texts())
            if len(txt) > before + 40 and "يكتب" not in txt:
                break
        log("[assistant arabe] " + txt[-500:])
    step(page, "Arabe : assistant répond", arabic_chat)

    def google():
        page.evaluate("localStorage.setItem('flutter.locale', JSON.stringify('fr'))")
        ctx2 = browser.new_context(viewport={"width": 430, "height": 900}, locale="fr-FR")
        p2 = ctx2.new_page(); ctx2.on("response", watch)
        p2.on("console", lambda m: m.type in ("error", "warning") and log(f"[console google {m.type}] {m.text[:300]}"))
        p2.goto(URL + "#/login", wait_until="networkidle"); time.sleep(3); semantics(p2)
        with ctx2.expect_page(timeout=15000) as pop:
            click(p2, "Google")
        w = pop.value; w.wait_for_load_state()
        log(f"[google] fenêtre : {w.url[:90]}")
        w.get_by_text("Add new account").click(timeout=15000)
        w.get_by_text("Auto-generate user information").click(timeout=10000)
        w.get_by_text("Sign in with Google.com").click(timeout=10000)
        visible(p2, "Galerie", 30000)
        p2.screenshot(path=str(OUT / "google.png"))
        ctx2.close()
    step(page, "Connexion Google (émulateur) → accueil", google)

    browser.close()

for r in results:
    log(" | ".join(r))

#!/usr/bin/env python3
"""The text of an act before its amendments, for the forward form of amendment.py: six cantonal constitutions (MH-2878), the
FBiH (MH-2835), state, RS and Brčko (MH-2836) criminal codes, criminal procedure, juvenile and execution of sanctions laws, the
misdemeanour laws of the FBiH, RS and Brčko with three cantonal laws on public order and assembly (MH-2842), the education acts
of Tuzlanski and Zeničko-dobojski kanton (MH-3022) and of Kanton 10, Hercegovačko-neretvanski, Srednjobosanski and
Zapadnohercegovački kanton (MH-3024, keys: BY_COMMAND), and fourteen FBiH and Kanton Sarajevo acts on social protection, families,
disability and veterans (MH-3065; keys: SOCIAL):

  python3 scripts/lint/constitution_base.py k10|bpk|zdk|usk|tk|ks|fbih-kz|fbih-zkp|fbih-zdm|fbih-ziks|state-kz|rs-kz|rs-zkp|rs-zdm|
                                            rs-ziks|brcko-kz|brcko-zkp|fbih-zop|rs-zop|brcko-zop|k10-zjrm|tk-zjrm|hnk-zjo|
                                            tk-istrazivaci|tk-organizacije|tk-nauka|tk-odrasli|tk-osnovna|tk-predskolski|tk-srednja|tk-untz|
                                            tk-visoko|zdk-unze|zdk-nauka|zdk-odrasli|zdk-visoko|<key of BY_COMMAND> OUT_DIR

amendment.py ACT_PATH rebuilds the text before by undoing the edits, which these acts do not allow: some edits do not record the
text they replaced. Their ingest recipes hold the first text anyway, so this runs the recipe up to the point where it applies the
edits and writes OUT_DIR/base.jsonl (the first text) and OUT_DIR/edits.json, after checking that the edits applied to the first text
give corpus/ word for word. It changes nothing in corpus/ but raw/ (not in git), where the recipe keeps the files it fetches. Then:

  python3 scripts/lint/amendment.py --base OUT_DIR/base.jsonl --meta corpus/ACT/meta.json --edits OUT_DIR/edits.json --rel ACT

An act path (canton-sarajevo/…) in place of a key takes an act whose edits can all be undone (amend.invert); it needs no recipe.

For the laws it also writes OUT_DIR/<n>-<amending act>/ with base.jsonl, edits.json and meta.json of each amending act alone, on
the text as it stood when that act came: a shift of paragraphs is found word for word, so it is seen best one amendment at a time.

Python 3 standard library (usk and tk: also pypdf, as their recipe).
"""
import copy
import importlib
import itertools
import json
import logging
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts" / "corpus"))
import amend  # noqa: E402
from amendment import meta_before  # noqa: E402

RECIPES = {
    "k10": ("k10_zp_constitutions", "canton-10/ustav-hercegbosanske-zupanije"),
    "bpk": ("zdk_bpk_constitutions", "canton-bosansko-podrinjski/ustav-bosansko-podrinjskog-kantona-gorazde"),
    "zdk": ("zdk_bpk_constitutions", "canton-zenicko-dobojski/ustav-zenicko-dobojskog-kantona"),
    "usk": ("usk_tk_constitutions", "canton-unsko-sanski/ustav-unsko-sanskog-kantona"),
    "tk": ("usk_tk_constitutions", "canton-tuzlanski/ustav-tuzlanskog-kantona"),
    "ks": ("ks_constitution_government", "canton-sarajevo/ustav-kantona-sarajevo"),
}
LAWS = {
    "fbih-kz": ("fbih_criminal_code", "fbih/krivicni-zakon-federacije-bosne-i-hercegovine"),
    "fbih-zkp": ("fbih_criminal_procedure", "fbih/zakon-o-krivicnom-postupku-federacije-bosne-i-hercegovine"),
    "fbih-zdm": ("fbih_juveniles", "fbih/zakon-o-zastiti-i-postupanju-sa-djecom-i-maloljetnicima-u-krivicnom-postupku"),
    "fbih-ziks": ("fbih_criminal_sanctions", "fbih/zakon-o-izvrsenju-krivicnih-sankcija-u-federaciji-bosne-i-hercegovine"),
    "state-kz": ("state_criminal_code", "state/krivicni-zakon-bosne-i-hercegovine"),
    "rs-kz": ("rs_criminal_code", "rs/krivicni-zakonik-republike-srpske"),
    "rs-zkp": ("criminal_procedure_laws", "rs/zakon-o-krivicnom-postupku-republike-srpske"),
    "rs-zdm": ("rs_juveniles", "rs/zakon-o-zastiti-i-postupanju-sa-djecom-i-maloljetnicima-u-krivicnom-postupku"),
    "rs-ziks": ("criminal_procedure_laws", "rs/zakon-o-izvrsenju-krivicnih-i-prekrsajnih-sankcija-republike-srpske"),
    "brcko-kz": ("brcko_criminal", "brcko/krivicni-zakon-brcko-distrikta-bosne-i-hercegovine"),
    "brcko-zkp": ("criminal_procedure_laws", "brcko/zakon-o-krivicnom-postupku-brcko-distrikta-bosne-i-hercegovine"),
    "fbih-zop": ("fbih_misdemeanours", "fbih/zakon-o-prekrsajima"),
    "rs-zop": ("rs_misdemeanours", "rs/zakon-o-prekrsajima-republike-srpske"),
    "brcko-zop": ("brcko_misdemeanours", "brcko/zakon-o-prekrsajima-brcko-distrikta-bih"),
    "k10-zjrm": ("cantonal_weapons_order_2", "canton-10/zakon-o-javnom-redu-i-miru"),
    "tk-zjrm": ("cantonal_weapons_order", "canton-tuzlanski/zakon-o-javnom-redu-i-miru"),
    "hnk-zjo": ("cantonal_gatherings_2", "canton-hercegovacko-neretvanski/zakon-o-javnom-okupljanju"),
    "fbih-czr-ostecenje": ("fbih_civilian_victims_bylaws", "fbih/pravilnik-o-ocjenjivanju-ostecenja-organizma-civilnih-zrtava-rata-i-"
                           "nesposobnosti-za-privredjivanje-clanova-porodice-civilnih-zrtava-rata"),
    "fbih-djeciji-dodatak": ("fbih_child_allowance_rulebook", "fbih/pravilnik-o-potrebnoj-dokumentaciji-za-ostvarivanje-prava-na-djeciji-dodatak"),
    "fbih-hraniteljstvo": ("fbih_foster_care", "fbih/zakon-o-hraniteljstvu-u-federaciji-bosne-i-hercegovine"),
    "fbih-invaliditet": ("fbih_disability_support", "fbih/zakon-o-jedinstvenim-nacelima-i-okviru-materijalne-podrske-licima-sa-"
                         "invaliditetom-u-federaciji-bosne-i-hercegovine"),
    "fbih-porodice": ("fbih_family_support", "fbih/zakon-o-materijalnoj-podrsci-porodicama-s-djecom"),
    "fbih-institut": ("fbih_medical_institute", "fbih/zakon-o-osnivanju-instituta-za-medicinsko-vjestacenje-zdravstvenog-stanja"),
    "fbih-socijalna": ("fbih_social_protection", "fbih/zakon-o-osnovama-socijalne-zastite-zastite-civilnih-zrtava-rata-i-zastite-porodice-sa-djecom"),
    "fbih-odlikovanja": ("fbih_veterans_pensions_honours", "fbih/zakon-o-posebnim-pravima-dobitnika-ratnih-priznanja-i-odlikovanja-i-"
                         "clanova-njihovih-porodica"),
    "fbih-branioci": ("fbih_veterans", "fbih/zakon-o-pravima-branilaca-i-clanova-njihovih-porodica"),
    "fbih-demobilizirani": ("fbih_veterans_laws", "fbih/zakon-o-pravima-demobiliziranih-branilaca-i-clanova-njihovih-porodica"),
    "fbih-penzionisanje": ("fbih_veterans_pensions_honours", "fbih/zakon-o-prijevremenom-povoljnijem-penzionisanju-branilaca-odbrambeno-"
                           "oslobodilackog-rata"),
    "fbih-kontrola": ("fbih_veterans_laws", "fbih/zakon-o-provodjenju-kontrole-zakonitosti-koristenja-prava-iz-oblasti-branilacko-"
                      "invalidske-zastite"),
    "ks-vrtici": ("ks_kindergartens", "canton-sarajevo/uredba-o-subvencioniranju-boravka-djece-u-predskolskim-ustanovama-na-podrucju-"
                  "kantona-sarajevo"),
    "ks-socijalna": ("ks_social_protection", "canton-sarajevo/zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodice-"
                     "sa-djecom"),
}
SOCIAL = ("fbih-czr-ostecenje", "fbih-djeciji-dodatak", "fbih-hraniteljstvo", "fbih-invaliditet", "fbih-porodice", "fbih-institut",
          "fbih-socijalna", "fbih-odlikovanja", "fbih-branioci", "fbih-demobilizirani", "fbih-penzionisanje", "fbih-kontrola", "ks-vrtici",
          "ks-socijalna")


def run_main(key: str):
    """The recipe's own main(), with only the act wanted left in its list of acts."""
    def build(recipe):
        slug = LAWS[key][1].split("/")[1]
        acts = getattr(recipe, "ACTS", None)
        if isinstance(acts, list):
            recipe.ACTS = [a for a in acts if a["slug"] == slug]
        elif acts:
            recipe.ACTS = {name: a for name, a in acts.items() if a["slug"] == slug}
        argv, sys.argv = sys.argv, [recipe.__name__]
        try:
            recipe.main()
        finally:
            sys.argv = argv
            if acts:
                recipe.ACTS = acts
    return build


BUILD = {   # how the recipe builds the act, where it is not procurement.build_act(recipe.ACT)
    "rs-kz": lambda recipe: recipe.rs_education.build(recipe.ACTS[0], False, False),
    "rs-zkp": lambda recipe: recipe.build("rs-zkp", False),
    "rs-ziks": lambda recipe: recipe.build("rs-ziks", False),
    "brcko-kz": lambda recipe: recipe.procurement.build_act(recipe.ACT_CODE, False),
    "brcko-zkp": lambda recipe: recipe.build("brcko-zkp", False),
    "rs-zop": lambda recipe: recipe.rs_education.build(recipe.ACTS[0], False, False),
    "k10-zjrm": lambda recipe: recipe.build("ho", False, None),
    "tk-zjrm": lambda recipe: recipe.build("to", False, False),
    "hnk-zjo": lambda recipe: recipe.build("no", False, False),
    **{key: run_main(key) for key in LAWS if key in SOCIAL},
}
K10, HNK, SBK, ZZH = "canton-10/", "canton-hercegovacko-neretvanski/", "canton-srednjobosanski/", "canton-zapadnohercegovacki/"
BY_COMMAND = {   # recipe, act, the recipe's arguments; each recipe passes its first text and the edit list to amend.apply
    "k10-recognition": ("hbz_education_other", K10 + "zakon-o-nostrifikaciji-i-ekvivalenciji-obrazovnih-isprava", "--only"),
    "k10-primary": ("hbz_education", K10 + "zakon-o-osnovnom-skolstvu", "--only"),
    "k10-inspection": ("hbz_education_other", K10 + "zakon-o-prosvjetnoj-inspekciji", "--only"),
    "k10-secondary": ("hbz_education", K10 + "zakon-o-srednjem-skolstvu", "--only"),
    "hnk-primary": ("hnk_primary_school", HNK + "zakon-o-osnovnom-odgoju-i-obrazovanju", ""),
    "hnk-inspection": ("hnk_education_other", HNK + "zakon-o-prosvjetnoj-inspekciji", ""),
    "sbk-teachers": ("sbk_teacher_assessment", SBK + "pravilnik-o-ocjenjivanju-napredovanju-i-stjecanju-statusa-ucitelja-nastavnika-"
                     "profesora-i-strucnih-saradnika-u-osnovnim-i-srednjim-skolama-u-srednjobosanskom-kantonu", ""),
    "sbk-pupils": ("sbk_primary_pupil_assessment", SBK + "pravilnik-o-pracenju-napredovanja-provjeravanju-i-ocjenjivanju-ucenika-u-"
                   "osnovnoj-skoli", ""),
    "sbk-adults": ("sbk_education_acts", SBK + "zakon-o-obrazovanju-odraslih-osoba", ""),
    "sbk-primary": ("sbk_primary_school", SBK + "zakon-o-osnovnoj-skoli", ""),
    "sbk-preschool": ("sbk_education_acts", SBK + "zakon-o-predskolskom-odgoju-i-obrazovanju", ""),
    "sbk-secondary": ("sbk_secondary_school", SBK + "zakon-o-srednjoj-skoli", ""),
    "zzh-primary": ("zzh_education", ZZH + "zakon-o-odgoju-i-obrazovanju-u-osnovnoj-skoli", "--only"),
    "zzh-secondary": ("zzh_education", ZZH + "zakon-o-odgoju-i-obrazovanju-u-srednjoj-skoli", "--only"),
    "zzh-textbooks": ("zzh_textbooks", ZZH + "zakon-o-udzbenicima-i-drugim-nastavnim-sredstvima-za-osnovne-i-srednje-skole-u-zupaniji-"
                      "zapadnohercegovackoj", ""),
    "zzh-institutions": ("zzh_institutions", ZZH + "zakon-o-ustanovama", ""),
}
EDUCATION = {
    "tk-istrazivaci": ("tk_research_bylaws", "canton-tuzlanski/pravilnik-o-uslovima-i-postupku-upisa-lica-u-registar-istrazivaca"),
    "tk-organizacije": ("tk_research_bylaws", "canton-tuzlanski/pravilnik-o-uslovima-i-postupku-upisa-naucnoistrazivackih-organizacija-"
                                              "u-registar-naucnoistrazivackih-organizacija"),
    "tk-nauka": ("tk_education", "canton-tuzlanski/zakon-o-naucnoistrazivackom-radu"),
    "tk-odrasli": ("tk_education", "canton-tuzlanski/zakon-o-obrazovanju-odraslih"),
    "tk-osnovna": ("tk_education", "canton-tuzlanski/zakon-o-osnovnom-odgoju-i-obrazovanju"),
    "tk-predskolski": ("tk_education", "canton-tuzlanski/zakon-o-predskolskom-odgoju-i-obrazovanju"),
    "tk-srednja": ("tk_education", "canton-tuzlanski/zakon-o-srednjem-obrazovanju-i-odgoju"),
    "tk-untz": ("tk_education", "canton-tuzlanski/zakon-o-univerzitetu-u-tuzli"),
    "tk-visoko": ("tk_education", "canton-tuzlanski/zakon-o-visokom-obrazovanju"),
    "zdk-unze": ("zdk_education", "canton-zenicko-dobojski/zakon-o-javnoj-ustanovi-univerzitet-u-zenici"),
    "zdk-nauka": ("zdk_education", "canton-zenicko-dobojski/zakon-o-naucnoistrazivackoj-djelatnosti"),
    "zdk-odrasli": ("zdk_education", "canton-zenicko-dobojski/zakon-o-obrazovanju-odraslih"),
    "zdk-visoko": ("zdk_education", "canton-zenicko-dobojski/zakon-o-visokom-obrazovanju"),
}


def education_first_text(rel: str):
    """The education recipes read the first text with act_articles; the research bylaws' recipe only inside its build."""
    slug = rel.split("/")[1]

    def build(recipe):
        act = recipe.ACTS[slug]
        if not hasattr(recipe, "act_articles"):
            return recipe.build(slug, act, False)
        raise Reached(recipe.act_articles(recipe.fetch(act["issue"], ROOT / "corpus" / rel, False), act)[0])
    return build


BUILD.update({key: education_first_text(rel) for key, (_, rel) in EDUCATION.items()})
LAWS.update(EDUCATION)
RECIPES.update(LAWS)
RECIPES.update({key: entry[:2] for key, entry in BY_COMMAND.items()})


class Reached(Exception):
    """The recipe has come to amend.apply."""


def law_before(key: str, recipe, rel: str) -> tuple[list[dict], list[dict]]:
    """Runs the recipe up to its amendments; procurement.build_act then has fetched only the first text. rs_education.build
    fetches all files and applies its corrections of the first text before the edit list, so the stop waits for that list."""
    import labour_bylaws
    import procurement
    edits = json.loads((ROOT / "scripts" / "corpus" / "amendments" / (rel.replace("/", "-") + ".json")).read_text(encoding="utf8"))
    saved = labour_bylaws.apply_amendments, amend.apply

    def stop(act, articles, offline, read):
        raise Reached(copy.deepcopy(articles))

    def stop_at_edits(articles, todo):
        if todo == edits:
            raise Reached(copy.deepcopy(articles))
        return saved[1](articles, todo)
    labour_bylaws.apply_amendments, amend.apply = stop, stop_at_edits
    try:
        BUILD.get(key, lambda recipe: procurement.build_act(recipe.ACT, False))(recipe)
    except Reached as r:
        return r.args[0], edits
    finally:
        labour_bylaws.apply_amendments, amend.apply = saved
    raise SystemExit(f"{rel}: the recipe applied no edits")


def before_by_command(key: str) -> tuple[list[dict], list[dict]]:
    """Runs the recipe's own command up to the act's edit list. hnk_education_other and sbk_education_acts build other acts first;
    articles.jsonl and meta.json of those are put back as they were."""
    name, rel, only = BY_COMMAND[key]
    recipe = importlib.import_module(name)
    edits = json.loads((ROOT / "scripts" / "corpus" / "amendments" / (rel.replace("/", "-") + ".json")).read_text(encoding="utf8"))
    corpus = ROOT / "corpus" / rel.split("/")[0]
    stored = {p: p.read_bytes() for kind in ("articles.jsonl", "meta.json") for p in corpus.glob(f"*/{kind}")}
    saved = amend.apply, sys.argv

    def stop_at_edits(articles, todo):
        if todo == edits:
            raise Reached(copy.deepcopy(articles))
        return saved[0](articles, todo)
    amend.apply, sys.argv = stop_at_edits, [name, *([only, rel.split("/")[1]] if only else [])]
    try:
        recipe.main()
    except Reached as r:
        return r.args[0], edits
    finally:
        amend.apply, sys.argv = saved
        for p, data in stored.items():
            if p.read_bytes() != data:
                p.write_bytes(data)
    raise SystemExit(f"{rel}: the recipe applied no edits")


def write(out: Path, base: list[dict], edits: list[dict]) -> None:
    out.mkdir(parents=True, exist_ok=True)
    (out / "base.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in base), encoding="utf8")
    (out / "edits.json").write_text(json.dumps(edits, ensure_ascii=False), encoding="utf8")


def write_steps(out: Path, rel: str, base: list[dict], edits: list[dict]) -> None:
    """One folder per run of edits of the same amending act ('58/25 čl. 59' is of 58/25), with the meta.json that fits its result:
    an article a later act repeals is not repealed yet."""
    text = copy.deepcopy(base)
    meta = json.loads((ROOT / "corpus" / rel / "meta.json").read_text(encoding="utf8"))
    runs = [(act, list(group)) for act, group in itertools.groupby(edits, key=lambda e: e["by"].split()[0].rstrip(","))]
    for n, (act, group) in enumerate(runs, 1):
        step = out / f"{n:02d}-{act.replace('/', '-')}"
        write(step, text, group)
        amend.apply(text, group)
        (step / "meta.json").write_text(json.dumps(meta_before(meta, text), ensure_ascii=False), encoding="utf8")


def before_and_edits(key: str) -> tuple[list[dict], list[dict]]:
    recipe = importlib.import_module(RECIPES[key][0])
    if key in LAWS:
        return law_before(key, recipe, RECIPES[key][1])
    if key in BY_COMMAND:
        return before_by_command(key)
    if key in ("k10", "bpk"):               # their first text and edits are in git (scripts/corpus/transcribed/): nothing to fetch
        act = recipe.ACTS[key]
        path = ROOT / "scripts" / "corpus" / "amendments" / (RECIPES[key][1].replace("/", "-") + ".json")
        base = recipe.split(recipe.base_lines(act, b""), act["titles"]) if key == "k10" else recipe.base_articles(act, {})
        return base, json.loads(path.read_text(encoding="utf8"))
    apply = amend.apply

    def stop(articles, edits):
        raise Reached(copy.deepcopy(articles), edits)
    amend.apply = stop
    try:
        if key == "ks":
            recipe.build("constitution", False, True)
        else:
            recipe.build(recipe.ACTS[key], False, True)
    except Reached as r:
        return r.args
    finally:
        amend.apply = apply
    raise SystemExit(f"{key}: the recipe applied no edits")


def main() -> int:
    if len(sys.argv) != 3 or (sys.argv[1] not in RECIPES and not (ROOT / "corpus" / sys.argv[1] / "articles.jsonl").is_file()):
        raise SystemExit(__doc__)
    logging.getLogger("pypdf").setLevel(logging.CRITICAL)      # it warns of every CFF font; only the text is used
    key, out = sys.argv[1], Path(sys.argv[2])
    rel = RECIPES[key][1] if key in RECIPES else key
    stored = [json.loads(t) for t in (ROOT / "corpus" / rel / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    if key in RECIPES:
        base, edits = before_and_edits(key)
    else:
        base = copy.deepcopy(stored)
        edits = json.loads((ROOT / "scripts" / "corpus" / "amendments" / (rel.replace("/", "-") + ".json")).read_text(encoding="utf8"))
        amend.invert(base, edits)
    after = copy.deepcopy(base)
    amend.apply(after, edits)
    words = [[(a["article"], a["paragraphs"]) for a in side] for side in (after, stored)]
    if words[0] != words[1]:
        raise SystemExit(f"{key}: the edits applied to the first text do not give corpus/")
    write(out, base, edits)
    if key in LAWS or key in BY_COMMAND or key == rel:
        write_steps(out, rel, base, edits)
    print(f"{rel}: {len(base)} entries before, {len(edits)} edits; applied they give corpus/ word for word")
    return 0


if __name__ == "__main__":
    sys.exit(main())

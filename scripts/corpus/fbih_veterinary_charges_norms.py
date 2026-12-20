"""Writes norms.jsonl and coverage.jsonl for the two FBiH veterinary charge rulebooks (MH-707).

python3 scripts/corpus/fbih_veterinary_charges_norms.py [REPO]

The tariffs are one norm per rate (corpus/conventions/tax.md), each quoting its row; the other provisions are written
here by hand. Run after scripts/corpus/fbih_veterinary_charges.py; it overwrites norms.jsonl and coverage.jsonl.
"""
import json
import re
import sys
from pathlib import Path

REPO = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[2]
E = "fbih/pravilnik-o-visini-naknade-i-nacinu-raspodjele-sredstava-za-obavljene-veterinarsko-zdravstvene-preglede-i-kontrolu-na-teritoriji-federacije-bosne-i-hercegovine"
C = "fbih/pravilnik-o-visini-i-nacinu-raspodjele-naknada-za-svjedodzbu-o-zdravstvenom-stanju-zivotinja"
ISSUE = "MH-707"
PAYER_E = "owner or user of the registered establishment (vlasnik ili korisnik registrovanog objekta)"
PAYER_C = "owner of the animals (vlasnik životinja)"
AMOUNT = re.compile(r"\s*(\d+(?:,\d+)?)(\s*KM)?\s*$")


def load(act):
    return {json.loads(l)["article"]: json.loads(l) for l in open(REPO / "corpus" / act / "articles.jsonl", encoding="utf8")}


class Norms:
    def __init__(self, act):
        self.act = act
        self.out = []
        self.count = {}
        self.records = []

    def add(self, article, modality, addressee, action, quote, conditions=(), values=None, refs=()):
        base = article.replace("čl. ", "cl-").replace(" st. ", "-").replace(" tač. ", "-t")
        n = self.count.get(base, 0) + 1
        self.count[base] = n
        ident = f"{self.act}#{base}" + (f".{n}" if n > 1 else "")
        self.out.append({"id": ident, "article": article, "modality": modality, "addressee": addressee,
                         "action": action, "conditions": list(conditions), "values": values or {},
                         "refs": list(refs), "quote": quote})
        return ident

    def record(self, provision, status, note, norms=()):
        r = {"provision": provision, "status": status}
        if norms:
            r["norms"] = list(norms)
        r["note"] = note
        r["issue"] = ISSUE
        self.records.append(r)

    def write(self):
        folder = REPO / "corpus" / self.act
        with open(folder / "norms.jsonl", "w", encoding="utf8") as f:
            for n in self.out:
                f.write(json.dumps(n, ensure_ascii=False) + "\n")
        path = folder / "coverage.jsonl"
        if self.records:
            with open(path, "w", encoding="utf8") as f:
                for r in self.records:
                    f.write(json.dumps(r, ensure_ascii=False) + "\n")
        elif path.exists():
            path.unlink()
        print(self.act, len(self.out), "norms", len(self.records), "records")


def rows(paragraph):
    """(row text, group label) for each line of a table paragraph that ends in an amount."""
    group = ""
    for line in paragraph.split("\n")[1:]:
        top = re.match(r"^\d{1,2}\.{0,2}\s", line)
        if top or (re.match(r"^[a-z]\)\s", line) and not AMOUNT.search(line)):
            group = "" if AMOUNT.search(line) else re.sub(r"\s*(Visina naknade)?\s*KM$", "", line.rstrip(":"))
        if AMOUNT.search(line):
            yield line, group


def tariff(N, article, paragraph, payer, what, unit_note="", conditions=()):
    for row, group in rows(paragraph):
        amount = AMOUNT.search(row).group(1)
        label = AMOUNT.sub("", row).strip()
        label = re.sub(r"^(\d{1,2}\.{0,2}\s*-?\s*|-\s*|[a-z]\)\s*|\d\s)", "", label).strip()
        where = f"{group}: " if group and not row.startswith(group) else ""
        extra = ["as printed, 'od 2,5 do t' without the upper bound (čl. 6 st. 1 tač. b prints 'od 2,5 do 5 t')"] \
            if row.startswith("3. od 2,5 do t") else []
        N.add(article, "obligation", payer,
              f"pay the charge for {what}{unit_note}: {amount} KM for {where}{label}",
              row, list(conditions) + extra, {"amount_km": float(amount.replace(",", "."))})


# ---------------------------------------------------------------- 51/11 (exams)
A = load(E)
N = Norms(E)
p = lambda a, i=0: A[a]["paragraphs"][i]
N.add("čl. 1", "definition", "any person",
      "subject of the rulebook: the amounts of the charges for the obligatory veterinary-health examinations and "
      "control in the Federation, how they are calculated, collected and paid, how the funds are distributed and used, "
      "the conduct of the veterinary inspector, of the veterinary organisation designated for this work in a "
      "registered establishment and of its owner or user, the printing and distribution of the forms and supervision",
      "Ovim pravilnikom određuju se visine naknada za obavezne veterinarsko-zdravstvene preglede i kontrolu na teritoriji "
      "Federacije Bosne i Hercegovine")
defs = [
    ("veterinary-health examination and control of animals for slaughter (veterinarsko-zdravstveni pregled i kontrola životinja za klanje)", "examination on arrival at the slaughterhouse lairage, before, on the line and after slaughter including cutting the carcass for dispatch, of the means of transport and the documents, keeping records and issuing, certifying and recording documents"),
    ("veterinary-health examination and control of meat and milk processing", "examination of raw materials arriving at the approved establishment, of the means of transport, supervision of additives and spices, of the hygiene of the process, of storage and dispatch of products and condemned material, records and documents"),
    ("veterinary-health examination and control of fish, crustaceans, shellfish, snails, cephalopods, frogs and other aquatic organisms", "examination after catch, on arrival at the landing place, before and after harvest in the farm, at transhipment, unloading, storage, cleaning or production, of the means of transport, records and documents"),
    ("veterinary-health examination and control of game", "examination of game after shooting, on arrival at the approved cutting establishment, of carcasses and organs, records and documents"),
    ("veterinary-health examination and control of eggs for consumption and honey", "examination of eggs and honey on dispatch to and arrival at the approved establishment and during the process, documents and records"),
    ("veterinary-health examination and control of products of animal origin in chilling, freezing and storage establishments", "supervision of storage and its process, of the means of transport, records and documents"),
    ("authorised veterinarian (ovlašteni veterinar)", "a doctor of veterinary medicine with the professional exam employed by the veterinary organisation the cantonal ministry competent for veterinary matters designated for this work in the registered establishment"),
    ("regular working hours of the establishment", "working hours of the approved establishment under the control of the authorised veterinarian or the competent veterinary inspector, one shift of 8 hours or several shifts reported to the veterinary organisation or the inspector"),
    ("examination in an establishment on call", "the prescribed examination in a small establishment or one with irregular production or a specific technology, announced at least 24 hours ahead"),
    ("work outside working hours", "work of the authorised veterinarian or the competent veterinary inspector in an establishment under permanent supervision longer than 8 hours a day without shifts, by day 6-22 h or by night 22-6 h"),
    ("calculation and payment order for the charge (obračun i nalog za plaćanje)", "the official form for collecting the charges, issued by the cantonal inspection body and filled in by the competent veterinary inspector on form no. 1"),
    ("receipt-invoice (račun-priznanica)", "the official serially numbered form for collecting the charges, issued and distributed by the printing house the Federal Ministry authorised and filled in by the authorised veterinarian on form no. 2"),
    ("craft establishment (obrtnička - zanatski objekat)", "an establishment slaughtering up to 10 animals a day or up to 1000 poultry an hour, or receiving up to 1000 litres of raw milk a day"),
    ("weight of the consignment", "net weight of the loaded consignment regardless of the vehicle's capacity"),
    ("consignment (pošiljka)", "animals, products and waste of animal origin dispatched in one means of transport, regardless of the number of senders or recipients"),
    ("piece consignment (denčana pošiljka)", "animals and products of animal origin dispatched in pieces (boxes, crates, cans, cages, PVC bags) in one means of transport"),
    ("registered establishment (registrovani objekat)", "an establishment entered in the register of approved establishments at the competent ministry"),
]
lines2 = p("čl. 2").split("\n")
assert len(lines2) - 1 == len(defs), (len(lines2), len(defs))
for (term, meaning), line in zip(defs, lines2[1:]):
    N.add("čl. 2", "definition", "any person", f"{term}, for the rulebook: {meaning}", line.rstrip(";.").lstrip("– "))
lines3 = p("čl. 3").split("\n")
for line, what in zip(lines3[1:], ["the Zakon o veterinarstvu u BiH (Službeni glasnik BiH 34/02)",
                                    "the Pravilnik o organizaciji službenih kontrola proizvoda životinjskog porijekla namijenjenih ishrani ljudi (Službeni glasnik BiH 103/12, 28/14), as 5/16 worded the indent",
                                    "the Zakon o veterinarstvu (Službene novine Federacije BiH 46/00)"]):
    N.add("čl. 3", "definition", "any person",
          f"charges are paid for the veterinary-health examinations and controls carried out that {what} prescribes",
          line.lstrip("–- ").rstrip(";."), refs=[what.split(" (")[0]])
N.add("čl. 4 st. 1", "obligation", PAYER_E,
      "pay the charge increased by 30% for examinations under the rulebook carried out outside working hours",
      p("čl. 4", 0), values={"percent_increase": 30})
N.add("čl. 4 st. 2", "obligation", PAYER_E,
      "pay, besides the charges, the transport costs from the veterinary organisation's seat to the place of the "
      "examination at the veterinary organisation's price list",
      p("čl. 4", 1), ["the veterinary organisation carries out the examination and control in the registered establishment"])
tariff(N, "čl. 5 st. 1", p("čl. 5", 0), PAYER_E, "the veterinary-health examination and control of animals for slaughter", ", per animal")
N.add("čl. 5 st. 2", "obligation", "registered slaughterhouse (registrovani objekat za klanje životinja)",
      "pay the charge of st. 1 for each animal", p("čl. 5", 1), refs=["čl. 5 st. 1"])
N.add("čl. 5 st. 3", "definition", "any person",
      "the charge of st. 1 tač. 1, 2, 3, 8 and 9 includes cutting the carcass into up to six basic parts",
      p("čl. 5", 2), refs=["čl. 5 st. 1"])
N.add("čl. 5 st. 4", "obligation", PAYER_E,
      "pay 25,00 KM for the first animal and the charge of st. 1 for each further animal",
      p("čl. 5", 3), ["small-capacity (craft) slaughterhouse"], {"amount_km": 25.0}, ["čl. 5 st. 1"])
N.add("čl. 5 st. 5", "obligation", PAYER_E,
      "pay an additional charge of 5,00 KM per animal for the examination for trichinella larvae",
      p("čl. 5", 4), ["small-capacity (craft) slaughterhouse for solipeds and pigs"], {"amount_km": 5.0})
tariff(N, "čl. 6", p("čl. 6"), PAYER_E,
       "issuing, certifying and recording the documents when raw hides, fur, wool and hair and animal waste are loaded in slaughterhouses", ", per kg")
N.add("čl. 7 st. 1", "obligation", PAYER_E,
      "pay 6,00 KM per started tonne of meat received for the examination of cutting carcasses into parts smaller than the basic parts",
      p("čl. 7", 0), ["the cutting is done in a meat-cutting establishment"], {"amount_km": 6.0})
N.add("čl. 7 st. 2", "obligation", PAYER_E,
      "pay 3,00 KM per started tonne of meat for the cutting of carcasses into parts smaller than the basic parts",
      p("čl. 7", 1), ["the cutting is done in an establishment with the same veterinary control number as the slaughterhouse"], {"amount_km": 3.0})
N.add("čl. 7 st. 3", "obligation", PAYER_E,
      "pay 15,00 KM for the first tonne of meat in a week and the charge of st. 1 for each further started tonne that week",
      p("čl. 7", 2), ["small-capacity (craft) cutting plant"], {"amount_km": 15.0}, ["čl. 7 st. 1"])
N.add("čl. 7 st. 4", "obligation", PAYER_E,
      "pay 10,00 KM for the first tonne of meat in a week and the charge of st. 1 for each further started tonne that week",
      p("čl. 7", 3), ["small-capacity cutting plant within a slaughterhouse"], {"amount_km": 10.0}, ["čl. 7 st. 1"])
N.add("čl. 7 st. 5", "definition", "any person", "st. 1 to 4 do not apply to retail establishments",
      p("čl. 7", 4), refs=["čl. 7 st. 1", "čl. 7 st. 2", "čl. 7 st. 3", "čl. 7 st. 4"])
tariff(N, "čl. 8", p("čl. 8"), PAYER_E, "the examination and control of meat processing", ", per tonne of product a day")
tariff(N, "čl. 9", p("čl. 9"), PAYER_E, "the examination and control of meat processing in small-capacity (craft) establishments", ", monthly")
tariff(N, "čl. 10", p("čl. 10"), PAYER_E, "the examination and control of foodstuffs of animal origin at the place of production", ", daily")
tariff(N, "čl. 11 st. 1", p("čl. 11", 0), PAYER_E, "the examination and control in milk handling and processing establishments", ", per litre of raw milk received in the day")
N.add("čl. 11 st. 2", "obligation", PAYER_E,
      "pay 10,00 KM for the first quantity of milk received in a week and the charge of st. 1 for each further one",
      p("čl. 11", 1), ["small-capacity (craft) milk establishment"], {"amount_km": 10.0}, ["čl. 11 st. 1"])
tariff(N, "čl. 12 st. 1", p("čl. 12", 0), "any person whose game was shot (the paragraph names no payer)",
       "the examination of shot game (organs and meat)")
N.add("čl. 12 st. 2", "obligation", "any person whose game was shot (the paragraph names no payer)",
      "pay the charge of st. 1 for each carcass of shot game", p("čl. 12", 1), refs=["čl. 12 st. 1"])
tariff(N, "čl. 13", p("čl. 13"), PAYER_E, "the examination and control in fish product establishments", ", monthly")
tariff(N, "čl. 14", p("čl. 14"), PAYER_E, "the examination and control in repacking and packaging establishments for products of animal origin", ", monthly")
tariff(N, "čl. 15", p("čl. 15"), PAYER_E, "the examination and control of aquaculture products", ", per kg")
tariff(N, "čl. 16", p("čl. 16"), PAYER_E, "the examination and control of establishments for collecting, preserving, storing and trading raw hides, fur, wool and hair", ", per kg of raw material received")
N.add("čl. 17 st. 1", "obligation", PAYER_E,
      "pay a monthly charge of 150,00 KM for the examination and control", p("čl. 17", 0),
      ["establishment registered for producing, storing and trading animal feed"], {"amount_km": 150.0})
N.add("čl. 17 st. 2", "obligation", "registered farm (registrovana farma)",
      "pay a charge of 240,00 KM a year", p("čl. 17", 1),
      ["the farm produces medicated feed or mixes feed with antibiotic, coccidiostat or growth-promoter additives or premixes for its own needs"], {"amount_km": 240.0})
tariff(N, "čl. 18", p("čl. 18"), PAYER_E, "the examinations and control in chilling, freezing and storage establishments in internal trade, by the total of consignments dispatched", ", monthly")
lines19 = p("čl. 19").split("\n")
groups = {}
for line in lines19[1:]:
    m = re.match(r"^([a-d])\)", line)
    if m:
        key = m.group(1)
        groups[key] = [line]
    else:
        groups[key].append(line)
for key in "abc":
    tariff(N, f"čl. 19 tač. {key}", "\n".join(groups[key]), PAYER_E,
           "the examinations and control of imported consignments on unloading in chilling, freezing and storage establishments, " + {
               "a": "meat, poultry meat, game meat, meat products, fish, shellfish, crustaceans, eggs and egg products and other products of animal origin",
               "b": "milk and milk products",
               "c": "animal feed, its raw materials and additives, products of animal origin for industrial use and waste"}[key])
N.add("čl. 19 tač. d", "obligation", PAYER_E,
      "pay 10,00 KM per consignment for the examination and control on unloading of imported consignments of veterinary "
      "medicines, medical aids and semen for artificial insemination", groups["d"][0], values={"amount_km": 10.0})
N.add("čl. 20", "obligation", "cantonal treasury (the article names no body; read as the budgets' revenue)",
      "the charges of čl. 5 to 19 are 80% revenue of the cantonal budget and 20% revenue of the Federation budget",
      p("čl. 20"), ["the competent cantonal veterinary inspectors carry out the examination and control"],
      {"percent_canton": 80, "percent_federation": 20}, ["čl. 5", "čl. 19"])
N.add("čl. 21 st. 1", "obligation", PAYER_E,
      "pay the charges of čl. 5 to 19 under the payment rulebook in force (Pravilnik o načinu naplate javnih prihoda "
      "budžeta i vanbudžetskih fondova, as 55/12 names it), on the calculation and payment order the competent veterinary "
      "inspector issues on form no. 1",
      p("čl. 21", 0), ["wording of 55/12 čl. 1"], refs=["čl. 5", "čl. 19", "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine"])
N.add("čl. 21 st. 2", "permission", PAYER_E,
      "the charges of čl. 5 to 11 and 13 (except 12) are reduced by 90%",
      p("čl. 21", 1), ["the establishment is registered for export", "HACCP or ISO standards are introduced in it",
                       "all measures they require are carried out"], {"percent_reduction": 90})
N.add("čl. 22", "definition", "veterinary organisation (veterinarska organizacija)",
      "the charges of čl. 5 to 18 are revenue of the veterinary organisation that carried out the examination and are paid to its account",
      p("čl. 22"), ["veterinarians of veterinary organisations carry out the examination and control", "wording of 55/12 čl. 2"],
      refs=["čl. 5", "čl. 18"])
N.add("čl. 24 st. 1", "definition", "Federal Ministry (Federalno ministarstvo)",
      "the revenue of čl. 20 that is revenue of the Federation budget is earmarked for the Federal Ministry, for programmes "
      "of veterinary public health, education and printing forms and educational material",
      p("čl. 24", 0), ["55/12 čl. 4 deleted ' i 22.'"], refs=["čl. 20"])
N.add("čl. 24 st. 2", "definition", "cantonal ministry (kantonalno ministarstvo)",
      "the revenue of čl. 20 that is revenue of the cantonal budget is earmarked for animal health protection and veterinary "
      "public health measures in the canton", p("čl. 24", 1), ["wording of 5/16 čl. 2"], refs=["čl. 20"])
N.add("čl. 24 st. 3", "obligation", "cantonal ministry (kantonalno ministarstvo)",
      "adopt a programme for spending the funds of st. 2 and send one copy to the Federal Ministry",
      p("čl. 24", 2), ["inserted by 5/16 čl. 2"], refs=["čl. 24 st. 2"])
N.add("čl. 25", "definition", "any person", "all charges of the rulebook are stated without value added tax (PDV)",
      p("čl. 25"), ["55/12 čl. 5 ended the article after '(PDV)'"])
N.add("čl. 26", "competence", "cantonal veterinary inspectors and veterinarians of veterinary organisations",
      "carry out the veterinary-health examination and control under the rulebook", p("čl. 26"))
l27 = p("čl. 27").split("\n")
N.add("čl. 27", "obligation", "competent veterinary inspector (nadležni veterinarski inspektor)",
      "send the Federal Ministry the monthly calculation of the charges on form 4 and a copy of the calculation and payment "
      "order on form 1", l27[0] + " … " + l27[1].lstrip("– "), ["62/21 čl. 1 deleted the indent on copies of health certificates"])
N.add("čl. 27", "obligation", "competent veterinary inspector (nadležni veterinarski inspektor)",
      "send the Federal Ministry proof of payment of the funds for the cantonal and federal budget, by the 10th of the month for the past month",
      l27[2].lstrip("– "), values={"deadline_day_of_month": 10})
N.add("čl. 28", "obligation", "director of the veterinary organisation (direktor veterinarske organizacije)",
      "send the Federal Ministry the monthly calculation of the charges by the 10th of the month for the past month (form 3)",
      p("čl. 28"), ["wording of 62/21 čl. 2"], {"deadline_day_of_month": 10})
N.add("čl. 29 st. 1", "obligation", PAYER_E + ", or the legal or natural person the examination concerns",
      "pay the invoices of the competent veterinary inspector and of the veterinarian of the veterinary organisation (forms 1 and 2)",
      p("čl. 29", 0), values={"deadline_days": 15, "deadline_from": "receipt of the invoice"})
N.add("čl. 29 st. 2", "obligation", "veterinary inspector or veterinary organisation (passive: 'obustaviće se')",
      "suspend the veterinary-health examinations and controls; the registered establishment bears the legal consequences",
      p("čl. 29", 1), ["the owner, user or person does not pay within the period of st. 1"], refs=["čl. 29 st. 1"])
N.add("čl. 30 st. 1", "obligation", "authorised printing house (ovlaštena štamparija)",
      "print the forms of the Odluka o veterinarskoj svjedodžbi used in internal trade only in the authorised printing house and only on the Federal Ministry's order",
      p("čl. 30", 0), refs=["Odluka o veterinarskoj svjedodžbi o zdravstvenom stanju životinja i pošiljaka životinjskog porijekla u unutrašnjem i međunarodnom prometu"])
N.add("čl. 30 st. 2", "obligation", "authorised printing house (ovlaštena štamparija)",
      "distribute the blocks of forms on the Federal Ministry's order with a delivery note", p("čl. 30", 1))
N.add("čl. 30 st. 3", "obligation", "authorised printing house (ovlaštena štamparija)",
      "state in the delivery note the veterinary organisation the forms go to, the series of the blocks and the numbers of the forms", p("čl. 30", 2))
N.add("čl. 30 st. 4", "obligation", "authorised printing house (ovlaštena štamparija)",
      "send one copy of the delivery note each to the veterinary organisation, the cantonal veterinary inspection and the Federal Ministry and keep one", p("čl. 30", 3))
N.add("čl. 30 st. 5", "obligation", "authorised veterinary organisation (ovlaštena veterinarska organizacija)",
      "keep a paginated and certified record of the blocks of forms received and issued with the elements of form no. 5", p("čl. 30", 4))
N.add("čl. 30 st. 6", "obligation", "authorised veterinary organisation (ovlaštena veterinarska organizacija)",
      "keep unfilled blocks of forms locked, with access only for responsible persons", p("čl. 30", 5))
N.add("čl. 31", "competence", "Federal Ministry and Federal Administration for Inspection Affairs (Federalna uprava za inspekcijske poslove)",
      "supervise the implementation of the rulebook, each within its competence", p("čl. 31"))
n32 = N.add("čl. 32", "definition", "any person",
            "the forms annexed are part of the rulebook: form 1 calculation and payment order, form 2 receipt-invoice, form 3 "
            "monthly calculation for veterinary organisations, form 4 monthly calculation for the veterinary inspection, form 5 "
            "record of blocks of forms received and issued", p("čl. 32").split("\n")[0])
N.record("čl. 32", "covered", "Read in MH-707: the five indents (forms 1 to 5) are each named in the norm's action; the forms themselves are not ingested (meta.json notes).", [n32])
N.add("čl. 33", "definition", "any person",
      "the Pravilnik o visini naknade i načinu raspodjele sredstava za obavljene veterinarsko-zdravstvene preglede i kontrolu "
      "(18/09, 57/09, 66/09, 5/10, 28/10) ceases to apply on this rulebook's entry into force", p("čl. 33"))
N.add("čl. 34", "definition", "any person", "the rulebook enters into force on the day after its publication",
      p("čl. 34"))
N.write()

# ---------------------------------------------------------------- 55/12 (certificate)
A = load(C)
N = Norms(C)
N.add("čl. 1", "definition", "any person",
      "subject of the rulebook: the charges for the animal health certificate in the Federation, how they are calculated, "
      "collected, paid, distributed and used, the charge for the examination of animals at loading for transport in internal "
      "trade and for health confirmations, the duties of the veterinary organisation and the owner, printing and "
      "distribution of certificates and supervision",
      "Ovim se Pravilnikom određuju visina naknada za izdavanje svjedodžbe o zdravstvenom stanju životinje na teritoriji Federacije Bosne i Hercegovine")
n2 = N.add("čl. 2", "definition", "any person",
           "charges are paid for the veterinary-health examinations and controls prescribed by the Zakon o veterinarstvu u BiH "
           "(34/02), the Zakon o veterinarstvu (Službene novine Federacije BiH 46/00) and the Odluka o veterinarskoj svjedodžbi "
           "(33/03, 14/04, 35/05)", A["čl. 2"]["paragraphs"][0].split("\n")[0],
           refs=["Zakon o veterinarstvu u BiH", "Zakon o veterinarstvu", "Odluka o veterinarskoj svjedodžbi o zdravstvenom stanju životinje i pošiljaka životinjskog porijekla u unutrašnjem i međunarodnom prometu"])
N.record("čl. 2", "covered", "Read in MH-707: the three indents (the two veterinary laws and the Odluka) are each named in the norm's action.", [n2])
q = lambda a, i=0: A[a]["paragraphs"][i]
tariff(N, "čl. 3 st. 1", q("čl. 3", 0), "person requesting the certificate (the paragraph names no payer; čl. 13: the owner of the animals)",
       "issuing the animal health certificate (svjedodžba)", ", per animal (čl. 3 st. 2)")
N.add("čl. 3 st. 2", "definition", "any person",
      "the charge of st. 1 is paid per animal, except for bees (tač. 7 a: per hive) and tač. 8 (per kg)", q("čl. 3", 1), refs=["čl. 3 st. 1"])
items4 = q("čl. 4").split("\n")
for line, what in zip(items4[1:], ["carnivores (mesojedi)", "cloven-hoofed game (papkari)", "rodents (glodari)", "feathered game (pernata divljač)"]):
    N.add("čl. 4 tač. " + line[0], "definition", "any person",
          f"furred and feathered game of čl. 3 st. 1 tač. 9 and 10 includes {what}: the species listed", line.rstrip(";."), refs=["čl. 3 st. 1"])
l5 = q("čl. 5").split("\n")
N.add("čl. 5", "competence", "cantonal veterinary inspection (kantonalna veterinarska inspekcija)",
      "carry out the veterinary-health examinations and controls of imported animals in slaughterhouses and quarantine establishments on unloading",
      "Veterinarsko-zdravstvene preglede i kontrole životinja iz uvoza obavlja kantonalna veterinarska inspekcija u objektima za klanje i objektima za obavljanje karantena uvezenih životinja prilikom istovara životinja")
g5 = {"a": [], "b": []}
for line in l5[1:]:
    if re.match(r"^[ab]\)", line):
        key = line[0]
    g5[key].append(line)
for key, what in (("a", "solipeds, cloven-hoofed animals, poultry, rabbits, game and birds"),
                  ("b", "fish, crustaceans, shellfish, turtles, snails, frogs, bees, silkworms, leeches, earthworms and laboratory animals")):
    tariff(N, f"čl. 5 tač. {key}", "\n".join(g5[key]), "importer or owner of the animals (the article names no payer; čl. 13: the owner)",
           f"the examination and control of imported animals on unloading ({what}), by consignment weight")
l6 = q("čl. 6", 0).split("\n")
N.add("čl. 6 st. 1", "obligation", PAYER_C,
      "present the animals loaded into a dedicated vehicle for the obligatory veterinary examination and control, and pay its charge",
      l6[0])
g6 = {"a": [], "b": []}
for line in l6[1:]:
    if re.match(r"^[ab]\)", line):
        key = line[0]
    g6[key].append(line)
for key, what in (("a", "solipeds, cloven-hoofed animals, poultry, rabbits, game and birds"),
                  ("b", "fish, crustaceans, shellfish, turtles, snails, frogs, bees, silkworms, leeches, earthworms and laboratory animals")):
    tariff(N, f"čl. 6 st. 1 tač. {key}", "\n".join(g6[key]), PAYER_C,
           f"the examination and control at loading ({what}), by consignment weight")
N.add("čl. 6 st. 2", "obligation", "veterinarian of the veterinary organisation (the provision is passive)",
      "enter the data on the examination, the vehicle, the place of loading and destination and the amount charged on the back of every animal health certificate",
      q("čl. 6", 1))
N.add("čl. 7 st. 1", "obligation", "veterinary organisation (veterinarska organizacija)",
      "issue a confirmation of the animals' health status for the owner's subsidies in primary agricultural production, for animals and bee hives that stay on the owner's holding",
      q("čl. 7", 0), ["the owner is entitled to subsidies"])
N.add("čl. 7 st. 2", "obligation", "veterinary organisation (veterinarska organizacija)",
      "issue the confirmation for a charge of 20 KM per confirmation, on the annexed form",
      q("čl. 7", 1), values={"amount_km": 20.0})
N.add("čl. 8 st. 1", "definition", "veterinary organisation (veterinarska organizacija)",
      "the charges of čl. 3, 6 and 7 are wholly revenue of the veterinary organisation that issued the certificates, examined at loading or issued the confirmation",
      q("čl. 8", 0), refs=["čl. 3", "čl. 6", "čl. 7"])
N.add("čl. 8 st. 2", "obligation", "importer or owner of the animals (passive: 'uplaćuju se')",
      "the charges of čl. 5 are revenue of the Federation budget and the cantonal budget, stated without VAT, and are paid under the payment rulebook in force",
      q("čl. 8", 1), refs=["čl. 5", "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine"])
l83 = q("čl. 8", 2).split("\n")
N.add("čl. 8 st. 3", "obligation", "importer or owner of the animals (passive: 'Uplata se vrši')",
      "pay on the calculation and payment order the competent veterinary inspector issues on form no. 3", l83[0])
N.add("čl. 8 st. 3", "definition", "Federal Ministry (Federalno ministarstvo)",
      "20% (of the charges of čl. 5) is revenue of the Federation budget, earmarked for the Federal Ministry for programmes of animal health protection, education and printing forms and educational material",
      l83[1].lstrip("- "), values={"percent_federation": 20}, refs=["čl. 5"])
N.add("čl. 8 st. 3", "definition", "canton",
      "80% (of the charges of čl. 5) is revenue of the cantonal budget, earmarked for animal health protection measures in the canton",
      l83[2].lstrip("- "), values={"percent_canton": 80}, refs=["čl. 5"])
N.add("čl. 9", "definition", "any person", "the charges of čl. 3, 6 and 7 are stated with value added tax (PDV)", q("čl. 9"), refs=["čl. 3", "čl. 6", "čl. 7"])
N.add("čl. 10", "competence", "cantonal veterinary inspectors (kantonalni veterinarski inspektori)",
      "carry out the veterinary-health examination and control of consignments of imported animals in slaughterhouses and quarantine establishments",
      "veterinarsko-zdravstveni pregled i kontrolu pošiljki životinja iz uvoza u objektima za klanje i objektima za obavljanje karantena uvezenih životinja obavljaju kantonalni veterinarski inspektori")
N.add("čl. 10", "competence", "veterinarians of veterinary organisations (veterinari iz veterinarskih organizacija)",
      "carry out the veterinary-health examination and control in all other cases", "a u svim drugim slučajevima veterinari iz veterinarskih organizacija")
l11 = q("čl. 11").split("\n")
for line, what in zip(l11[1:], ["copies of the calculations of the charges", "copies of the records (zapisnici) issued",
                                "proof of payment of the funds for the cantonal and federal budget, by the 10th of the month for the past month"]):
    N.add("čl. 11", "obligation", "competent veterinary inspector (nadležni veterinarski inspektor)",
          f"send the Federal Ministry the monthly calculation of the charges on form 3 and {what}",
          l11[0] + " … " + line.lstrip("- "), values={"deadline_day_of_month": 10} if "10." in line else None)
N.add("čl. 12", "obligation", "director of the veterinary organisation (direktor veterinarske organizacije)",
      "send the Federal Ministry monthly the copies of the certificates issued and a report on them, by the 10th of the month for the past month",
      q("čl. 12"), values={"deadline_day_of_month": 10})
N.add("čl. 13", "obligation", PAYER_C + ", or the legal or natural person the examination concerns",
      "pay the invoices of the competent veterinary inspector and of the veterinarian of the veterinary organisation",
      q("čl. 13"), values={"deadline_days": 15, "deadline_from": "receipt of the invoice"})
N.add("čl. 14 st. 1", "obligation", "authorised printing house (ovlaštena štamparija)",
      "print the forms of the Odluka o veterinarskoj svjedodžbi used in internal trade only in the authorised printing house and only on the Federal Ministry's order",
      q("čl. 14", 0))
N.add("čl. 14 st. 2", "obligation", "authorised printing house (ovlaštena štamparija)",
      "distribute the blocks of forms of all documents on the Federal Ministry's order with a delivery note", q("čl. 14", 1))
s3 = q("čl. 14", 2)
N.add("čl. 14 st. 3", "obligation", "authorised printing house (ovlaštena štamparija)",
      "state in the delivery note the veterinary organisation the forms go to, the series of the blocks and the numbers of the forms",
      s3.split(". Po jedan")[0] + ".")
N.add("čl. 14 st. 3", "obligation", "authorised printing house (ovlaštena štamparija)",
      "send one copy of the delivery note each to the veterinary organisation, the cantonal veterinary inspection and the Federal Ministry and keep one",
      "Po jedan" + s3.split(". Po jedan")[1])
N.add("čl. 14 st. 4", "obligation", "authorised veterinary organisation (ovlaštena veterinarska organizacija)",
      "keep a paginated and certified record of the blocks of forms received and issued", q("čl. 14", 3))
N.add("čl. 14 st. 5", "obligation", "authorised veterinary organisation (ovlaštena veterinarska organizacija)",
      "keep unfilled blocks of forms locked, with access only for responsible persons", q("čl. 14", 4))
N.add("čl. 15", "competence", "Federal Ministry and Federal Administration for Inspection Affairs (Federalna uprava za inspekcijske poslove)",
      "supervise the implementation of the rulebook, each within its competence", q("čl. 15"))
N.add("čl. 16", "definition", "any person",
      "the Pravilnik o visini i načinu raspodjele naknada za svjedodžbu o zdravstvenom stanju životinja (18/09, 57/09) ceases to apply on this rulebook's entry into force",
      q("čl. 16"))
N.add("čl. 17", "definition", "any person", "the rulebook enters into force on the day after its publication", q("čl. 17"))
N.write()

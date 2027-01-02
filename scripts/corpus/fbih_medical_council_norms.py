#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH rulebook on the medical consilium (55/13) (MH-3329).

  python3 scripts/corpus/fbih_medical_council_norms.py

The norms are written here by hand after reading each article. A quote left out is the whole provision, copied from
articles.jsonl. Run it again after a rebuild: it overwrites both files.
"""
import fbih_patients_rights_norms as base
from fbih_patients_rights_norms import DE, HCI, HEAD, OB, PASSIVE, PATREG, PE

COUNCIL = "council of doctors (liječnički konzilij)"
ATTENDING = "health worker (attending doctor; ordinirajući doktor)"
CHIEF = "health worker (head of ward or chief doctor on duty; šef odjela, glavni dežurni doktor)"
STAFF = "health worker and head of health care institution (ordinirajući doktor, voditelj odjela, direktor)"
PATIENT = "patient, or parent or guardian of a minor or a person deprived of legal capacity"
REGULAR, URGENT = "regular procedure", "urgent procedure (čl. 6)"


def rulebook(n):
    a = n.add
    a("1", DE, "this Rulebook", "sets the procedure for forming a council of doctors and the manner of its work", refs=f"{PATREG} čl. 20 st. 3")
    a("2", DE, COUNCIL, "is a team of doctors of medicine and/or dentistry, made up of the attending doctor and at least three more doctors, specialists of the relevant branch, who carry out a team examination",
      values={"count_min": 4, "specialists_count_min": 3})
    for i, (who, what) in enumerate(((ATTENDING, "attending doctor"), ("health worker (head of the ward where the patient is treated; voditelj odjela)", "head of ward"),
                                     (HEAD, "director"), (PATIENT, "patient, or the parent or guardian of a minor or a person deprived of legal capacity")), 1):
        a("3-1", PE, who, f"(item {i}) start the procedure for forming a council of doctors", refs="čl. 4" if i < 4 else "čl. 4 st. 3", quote=n.provision("čl. 3 st. 1").split("\n")[i])
    n.covered("3-1", "each of the four dashes has its norm.")
    a("3-2", DE, "procedure for forming a council of doctors", "(items 1, 2) can be started as a regular or as an urgent one", refs=["čl. 3 st. 1", "čl. 4", "čl. 6"])
    n.covered("3-2", "the norm names both dashes.")
    a("4-1", PE, "persons who may start the procedure (čl. 4 st. 2 and 3)", "start the regular procedure for forming a council of doctors",
      "one of: the diagnosis is unclear or not established; more opinions are needed to decide on the treatment and outcome of the illness; the outcomes of the measures taken are unsatisfactory", refs=["čl. 4 st. 2", "čl. 4 st. 3"])
    a("4-2", PE, STAFF, "start the regular procedure in the cases of st. 1", REGULAR, refs=["čl. 3 st. 1", "čl. 4 st. 1"])
    a("4-3", PE, PATIENT, "start the regular procedure, as an exception from st. 2", [REGULAR, "dissatisfied with the outcomes of the measures already taken"], refs=["čl. 3 st. 1", "čl. 4 st. 2"])
    a("5-1", OB, "persons who may start the procedure (čl. 3 and 4)", "start it by a written request to the director of the health care institution where the patient receives health care", REGULAR, refs=["čl. 3", "čl. 4"])
    a("5-2", OB, HEAD, "issue a decision (rješenje) forming the council of doctors", ["on a request under st. 1", "the text gives no ground for refusing the request"],
      {"deadline_hours": 48, "deadline_from": "submission of the request"}, "čl. 5 st. 1")
    a("5-3", OB, HEAD, "appoint to the council specialists of the relevant branch of medicine or dentistry with expertise in the field", [REGULAR, PASSIVE + "; st. 2 gives the decision to the director"], refs="čl. 5 st. 2")
    a("5-4", PE, "health worker (doctor appointed to the council)", "be employed in the institution where the patient is treated, in another institution of the Federation or of Bosnia and Herzegovina, or come from abroad", refs="čl. 5 st. 3")
    rows = n.provision("čl. 6 st. 1").split("\n")
    a("6-1", OB, ATTENDING, "(item 1) start the forming of a council of doctors by the urgent procedure", ["the parent, legal representative or guardian cannot be reached", "the patient is unconscious or for other reasons unable to express consent",
      "an urgent medical measure has to be taken on the patient", "not for emergency medical aid (st. 2)", PASSIVE + "; čl. 7 st. 1 does"], refs=["čl. 6 st. 2", "čl. 7 st. 1", f"{PATREG} čl. 20 st. 2"], quote=rows[1])
    a("6-1", OB, ATTENDING, "(item 2) start the forming of a council of doctors by the urgent procedure", ["the patient's health is exceptionally endangered", PASSIVE + "; čl. 7 st. 1 does"], refs="čl. 7 st. 1", quote=rows[2])
    n.covered("6-1", "each of the two dashes has its norm.")
    a("6-2", DE, "urgent medical measure of st. 1, first dash", "does not include out-of-hospital and hospital measures of emergency medical aid, that is, care of persons whose life, an organ or parts of the body are directly endangered by illness, accident or injury, "
      "or whose basic vital functions, breathing and heart could be endangered in a short time, meant to shorten as far as possible the time to full care or referral", refs="čl. 6 st. 1")
    a("7-1", OB, "health worker (attending doctor or doctor on duty; ordinirajući, odnosno dežurni doktor)", "start the urgent procedure at once, without delay", "cases of čl. 6 st. 1", refs="čl. 6 st. 1",
      quote="(1) Postupak iz člana 6. stav 1. al. 1. i 2. pokreće hitno, bez odlaganja ordinirajući doktor, odnosno dežurni doktor")
    a("7-1", OB, "health worker (attending doctor or doctor on duty; ordinirajući, odnosno dežurni doktor)", "inform the head of ward or the chief doctor on duty of it, giving the reasons", "cases of čl. 6 st. 1", refs="čl. 6 st. 1",
      quote="o čemu, navodeći razloge, obavještava šefa odjela, odnosno, glavnog dežurnog doktora")
    a("7-2", OB, CHIEF, "call the council of doctors at once, in writing or by telephone", URGENT, refs="čl. 7 st. 1", quote="(2) Šef odjela, odnosno glavni dežurni doktor odmah pismeno ili telefonski pozivaju liječnički konzilij")
    a("7-2", DE, "council of doctors (urgent procedure)", "consists of doctors on duty, specialists of the relevant branch of medicine or dentistry, in line with čl. 2", URGENT, refs="čl. 2",
      quote="koji se sastoji od dežurnih doktora, specijalista odgovarajuće grane medicine, odnosno stomatologije u skladu sa članom 2. ovog pravilnika")
    a("7-3", OB, CHIEF, "make an official note, which is part of the medical documentation", ["the council is called by telephone", PASSIVE + "; st. 2 gives the call to them"], refs="čl. 7 st. 2")
    a("8", OB, CHIEF, "deliver the official note on calling the council to the director of the health care institution", ["case of čl. 7", PASSIVE + "; čl. 7 st. 2 gives the call to them", "the provision does not say from when the time runs"],
      {"deadline_hours": 24}, ["čl. 7 st. 3"])
    a("9-1", OB, COUNCIL, "begin the council's examination at once", [REGULAR, "after receiving the decision of appointment"], refs=["čl. 4", "čl. 5"])
    a("9-2", OB, COUNCIL, "carry out the council's examination at once, on call and without delay", URGENT, refs=["čl. 6", "čl. 7"])
    a("10-1", OB, COUNCIL, "carry out the examination as a team, from the existing medical documentation and an examination of the person")
    a("10-2", OB, COUNCIL, "give an opinion and finding on the diagnosis and the therapeutic or rehabilitation procedure and an opinion on the prognosis", "on the basis of the examination of st. 1", refs="čl. 10 st. 1",
      quote="(2) Na osnovu pregleda iz stava 1. ovog člana liječnički konzilij daje mišljenje i nalaz o dijagnozi, terapijskom ili rehabilitacijskom postupku, kao i mišljenje o prognozi bolesti i stanja")
    a("10-2", OB, COUNCIL, "adopt a written conclusion, which is part of the medical documentation", refs="čl. 10 st. 1", quote="te donosi pismeni zaključak koji je dio medicinske dokumentacije")
    a("10-3", OB, COUNCIL, "deliver the conclusion to the director of the health care institution", PASSIVE, refs="čl. 10 st. 2")
    a("11", OB, HCI, "inform the parents or guardians of the forming of the council, its finding and the measures taken", ["cases of čl. 6 and 7", PASSIVE], refs=["čl. 6", "čl. 7"])
    a("12", OB, HCI, "bear the costs of the council's work", ["the request is well-founded", "the provision does not say who decides that"], quote="Troškove rada liječničkog konzilija ako je zahtjev osnovan snosi zdravstvena ustanova")
    a("12", OB, "person who made the request (podnositelj zahtjeva)", "bear the costs of the council's work", ["the request is unfounded", "the provision does not say who decides that"], refs="čl. 5 st. 1",
      quote="Troškove rada liječničkog konzilija … a ukoliko je zahtjev neosnovan podnositelj zahtjeva")
    a("13", DE, "Pravilnik o postupku i načinu rada liječničkog konzilija (Službene novine FBiH 41/99)", "ceases to apply on the day this Rulebook enters into force", "25. 7. 2013")
    a("14", DE, "this Rulebook", "enters into force on the eighth day after publication in the Službene novine Federacije BiH", "published on 17. 7. 2013, in force on 25. 7. 2013")


if __name__ == "__main__":
    base.ISSUE = "MH-3329"
    act = base.Act("pravilnik-o-postupku-i-nacinu-rada-lijecnickog-konzilija")
    rulebook(act)
    act.write()

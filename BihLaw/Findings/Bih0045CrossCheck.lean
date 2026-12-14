import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0045, cross-check (MH-278)

Second formalization, written without reading `BihLaw.Findings.Bih0045` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/state/zakon-o-radu-u-institucijama-bosne-i-hercegovine/articles.jsonl` and
`corpus/state/pravilnik-o-internom-premjestaju-i-rasporedjivanju-zaposlenika-u-institucijama-bosne-i-hercegovine/articles.jsonl`.

**The law.** Zakon o radu u institucijama Bosne i Hercegovine (Službeni glasnik BiH 26/04, 7/05,
48/05, 60/10, 32/13, 93/17, 59/22, 88/23; the Parliamentary Assembly's unofficial consolidated
text), čl. 83 (section "b) Zaštita prava iz radnog odnosa"):

* st. 4: "Zaposlenik može podnijeti tužbu pred Sudom Bosne i Hercegovine zbog povrede prava iz
  radnog odnosa, kao i u slučaju da poslodavac nije riješio zahtjev u roku iz stava 2. ovog člana."
* st. 5: "Zastarjelost nastupa u roku od jedne godine od dana dostave odluke kojom je povrijeđeno
  njegovo pravo, odnosno od dana saznanja za povredu prava iz radnog odnosa."

Read with čl. 1 st. 2-3 (the employees the law governs: those of the institutions of BiH who are
not civil servants, those expressly exempted from the civil-service law, and those of the public
enterprises, associations, foundations and other bodies of point c, "ako drugim zakonom nije
drugačije određeno"; civil servants only where not contrary to their own law), čl. 2 (zaposlenik,
poslodavac), čl. 83 st. 1-3 (a request to the employer first is optional: "Podnošenje zahtjeva …
ne sprečava zaposlenika da traži zaštitu povrijeđenog prava pred Sudom"), čl. 7 ("Odlukom Vijeća
ministara …, aktom poslodavca ili ugovorom o radu, ne mogu se propisati manja prava i nepovoljniji
uslovi rada od prava i uslova propisanih ovim zakonom") and čl. 9 st. 2 (internal transfer and
assignment "vrši se u skladu s odredbama ovog zakona i odredbama Pravilnika o internim
premještajima …, koji donosi Vijeće ministara").

**The bylaw.** Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne
i Hercegovine (Službeni glasnik BiH 19/12, Council of Ministers, under čl. 9 st. 2 of the law; no
amendment found), čl. 13:

* st. 1: "Konačne odluke o premještajima i raspoređivanjima, stavljanju na raspolaganje i prestanku
  radnog odnosa koje se donose primjenom odredbi ovog pravilnika mogu se osporiti podnošenjem tužbe
  Sudu Bosne i Hercegovine."
* st. 2: "Tužba se podnosi u roku 30 dana od dana prijema konačne odluke o premještaju, a ne može
  se podnijeti nakon isteka roka u trajanju jedne godine od dana donošenja odluke koja se
  osporava."

Read with čl. 1 and 2 (the transfers and the employees it covers: the same three categories as
čl. 1 st. 2 of the law), čl. 7 (the transfer decision of the head of the body, "obrazložena"; an
appeal to him within 15 days, st. 2; the appeal does not bar the court, st. 3; and st. 4:
"Zastarjelost podnošenja tužbe pred Sudom Bosne i Hercegovine nastupa u roku jedne godine od dana
dostave odluke", the same period as the law, inside the pravilnik itself).

**The collision.** An employee of an institution of BiH (not a civil servant) is transferred to
another post by a decision of the head of the body; the decision becomes final and is received.
Eighty days later, still within a year of the decision's adoption and of its delivery, the employee
sues in the Court of BiH, claiming that the transfer breached a right from the employment
relationship. The law (čl. 83 st. 4-5) allows that suit: the one-year period from delivery has not
run. Čl. 13 st. 2 of the pravilnik requires the suit within 30 days of receipt of the final
decision, so a suit on day 80 is out of time. The law allows what the bylaw rules out
(`conflict`). The norms have different ranks and neither yields to the other, so no reconciling
rule settles it; *lex superior* decides for the law (`law_prevails`), and čl. 7 of the law says
the same in words: a Council of Ministers act cannot set less favourable conditions than the law.

**Readings.**

* "dostave odluke kojom je povrijeđeno njegovo pravo" (law) and "prijema konačne odluke"
  (pravilnik) may name different decisions when there was an appeal: the first-instance transfer
  decision and the decision on appeal. The law's period is counted here from the **first**
  decision's delivery, the reading least favourable to the conflict: it starts no later than the
  pravilnik's. The witness has the first decision delivered 100 days before the suit and the final
  one 80 days before; under either reading the law's year has not run.
* "Zastarjelost" in čl. 83 st. 5 is read as the time limit for the suit of st. 4, as čl. 7 st. 4
  of the pravilnik reads the same words ("Zastarjelost podnošenja tužbe"). If it were only the
  extinction of the substantive claim, raised by the employer as a defence, the law would still
  allow the suit for the year and the result is the same.
* Only suits against a final transfer or assignment decision under the pravilnik are modelled: the
  situation type fixes it, so it restricts both norms alike.
-/

namespace BihLaw.Findings.Bih0045CrossCheck

open BihLaw

/-- A suit in the Court of BiH against a final decision on an internal transfer or assignment
taken under the pravilnik (čl. 13 st. 1 of the pravilnik; čl. 9 st. 2 of the law).

* `coveredEmployee`: the employee is one the law governs and the pravilnik covers (law čl. 1
  st. 2 a-c and čl. 2 b; pravilnik čl. 2 a-c: the same three categories, no other law providing
  otherwise for point c); not a civil servant under his own law.
* `allegesBreach`: the suit is brought "zbog povrede prava iz radnog odnosa" (law čl. 83 st. 4):
  the employee claims the transfer breached a right from the employment relationship.
* `daysSinceFirstDelivery`: days from the delivery of the first decision on the transfer (law čl. 83
  st. 5, "od dana dostave odluke kojom je povrijeđeno njegovo pravo", read as the earliest
  decision).
* `daysSinceFinalReceipt`: days from receipt of the final decision (pravilnik čl. 13 st. 2).
* `daysSinceAdoption`: days from the adoption of the decision contested (pravilnik čl. 13 st. 2,
  "od dana donošenja odluke koja se osporava").

Days are counted with the day of the event as day 0; a year is 365 days (a leap year changes no
case modelled). -/
structure Suit where
  coveredEmployee : Bool
  allegesBreach : Bool
  daysSinceFirstDelivery : Nat
  daysSinceFinalReceipt : Nat
  daysSinceAdoption : Nat
  deriving Repr, DecidableEq

/-- What the employee does on that day: file the suit or not. -/
abbrev Filing := Bool

def lawSource : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23",
    article := "čl. 83 st. 4-5" }

def rulebookSource : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 19/12",
    article := "čl. 13 st. 2" }

/-- Law čl. 83 st. 4-5. Conditions: a "zaposlenik" of the law (čl. 1 st. 2, čl. 2 b) who sues "zbog
povrede prava iz radnog odnosa" (st. 4). Permission: "Zaposlenik može podnijeti tužbu pred Sudom
Bosne i Hercegovine", until "Zastarjelost nastupa u roku od jedne godine od dana dostave odluke
kojom je povrijeđeno njegovo pravo" (st. 5): filing is allowed while at most a year has passed
since delivery. -/
def lawSuit : Norm Suit Filing :=
  { source := lawSource,
    scope := fun s => s.coveredEmployee = true ∧ s.allegesBreach = true,
    deontic := .permission fun s filed => filed = true ∧ s.daysSinceFirstDelivery ≤ 365 }

/-- Pravilnik čl. 13 st. 1-2. Conditions: a final decision on a transfer or assignment taken under
the pravilnik (fixed in `Suit`), concerning an employee it covers (čl. 2). Duty: "Tužba se
podnosi u roku 30 dana od dana prijema konačne odluke o premještaju, a ne može se podnijeti nakon
isteka roka u trajanju jedne godine od dana donošenja odluke koja se osporava": a suit filed is
lawful only within 30 days of receipt and within a year of adoption. -/
def rulebookSuit : Norm Suit Filing :=
  { source := rulebookSource,
    scope := fun s => s.coveredEmployee = true,
    deontic := .duty fun s filed =>
      filed = true → s.daysSinceFinalReceipt ≤ 30 ∧ s.daysSinceAdoption ≤ 365 }

/-- The witness: the first-instance transfer decision was adopted 105 days ago and delivered 100
days ago; the decision on appeal (the final decision) was received 80 days ago. The employee, of
an institution of BiH and not a civil servant, sues today claiming the transfer breached a right
from the employment relationship. The law allows the suit (a year has not passed since any
delivery); the pravilnik rules it out (more than 30 days since the final decision was received). -/
def witness : Suit :=
  { coveredEmployee := true, allegesBreach := true, daysSinceFirstDelivery := 100,
    daysSinceFinalReceipt := 80, daysSinceAdoption := 105 }

/-- Neither norm yields to the other: neither article has a clause giving way to another
regulation. -/
theorem unsettled : ¬ Settled lawSuit rulebookSuit ∧ ¬ Settled rulebookSuit lawSuit :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem collide : Collide lawSuit rulebookSuit witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl rfl,
    true, ⟨rfl, by decide⟩, fun h => by
      have := (h rfl).1
      simp [witness] at this⟩

/-- In the witness the employee may sue under the law and may not under the pravilnik, and the
two being of different ranks with no clause on priority, no reconciling rule settles it. -/
theorem conflict : GenuineConflict lawSuit rulebookSuit :=
  ⟨witness, collide, unsettled⟩

/-- *Lex superior* decides for the law: same legal order, the law above the bylaw, and the law
does not yield. (Law čl. 7 says the same in words.) It decides but does not reconcile: the bylaw's
30 days are unlawful where they shorten the year. -/
theorem law_prevails : Prevails lawSuit rulebookSuit witness :=
  (superior_beats_posterior (a := lawSuit) (b := rulebookSuit) rfl (by decide) (fun h => h) (fun h => h)
    collide.1 collide.2.1).2

/-- The collision is not confined to one day: any suit by a covered employee alleging breach,
filed after day 30 from receipt of the final decision and within a year of the first delivery,
falls under both. -/
theorem collide_of (s : Suit) (hc : s.coveredEmployee = true) (hb : s.allegesBreach = true)
    (hd : s.daysSinceFirstDelivery ≤ 365) (hr : 30 < s.daysSinceFinalReceipt) :
    Collide lawSuit rulebookSuit s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hc, hb⟩,
    Norm.applies_of_no_exceptions rfl hc,
    true, ⟨rfl, hd⟩, fun h => by
      have := (h rfl).1
      omega⟩

end BihLaw.Findings.Bih0045CrossCheck

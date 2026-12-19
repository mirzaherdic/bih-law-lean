import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0577, cross-check (MH-631)

Second formalization, written without reading `BihLaw.Findings.Bih0577` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-631 and the text in
`corpus/canton-posavski/zakon-o-zdravstvenoj-zastiti/` (Narodne novine Županije Posavske 6/03 with 1/13, 13/19 and
7/26 applied by the project; čl. 77a was inserted by 1/13) and
`corpus/canton-posavski/pravilnik-o-uvjetima-i-nacinu-priznavanja-vjezbenickog-staza-i-strucnog-ispita-zdravstvenih-djelatnika-sa-zavrsenom-visom-i-srednjom-strucnom-spremom-koji-je-obavljen-i-polozen-u-inozemstvu/`
(9/13).

**The texts.**

* Zakon čl. 76 st. 1: "Vježbenički staž zdravstvenih djelatnika sa završenim fakultetom zdravstvenoga usmjerenja,
  odnosno srednjom školom zdravstvenoga usmjerenja traje šest mjeseci."
* Zakon čl. 77a st. 1: "Županijski ministar zdravstva može vježbenički staž obavljen u inozemstvu priznati u
  cijelosti ili djelomice, ako program vježbeničkog staža proveden u inozemstvu bitno ne odstupa od programa koji je
  važeći na teritoriju Županije Posavske." st. 2: he decides by a "rješenje".
* Zakon čl. 77a st. 3: the minister "može priznati i položen stručni ispit u inozemstvu, izuzev osnova ustavnoga
  sustava Bosne i Hercegovine i Federacije, kao i organizacije zdravstvene zaštite i zdravstvenoga osiguranja u
  Federaciji, …". The law excepts those subjects from the recognition of the *exam*, not from the recognition of the
  *staž* in st. 1. st. 5: the minister regulates by rulebook "uvjete i način priznavanja vježbeničkog staža … zdravstvenih
  djelatnika sa završenom višom i srednjom stručnom spremom".
* Pravilnik čl. 1: it governs the recognition for health workers "sa završenom višom i srednjom stručnom spremom";
  čl. 2 (nostrified diploma), čl. 3 (residence in the Federation or a stay permit), čl. 5 (documented request), čl. 6
  (decision within 30 days).
* Pravilnik čl. 4: the staž abroad "može se priznati … ako plan i program obavljanja staža bitno ne odstupa od plana i
  programa propisanog Pravilnikom o vježbeničkom stažu i stručnom ispitu zdravstvenih djelatnika (… 04/04)".
* Pravilnik čl. 7 st. 1: "Zdravstvenom djelatniku može biti priznat cijeli, odnosno dio vježbeničkog staža iz
  stručnog dijela obavljenog u inozemstvu, pod uvjetima i na način propisan odredbama članka 5. i 6."
* Pravilnik čl. 7 st. 2: a worker recognised only part "obnovit će dio vježbeničkog staža koji nije priznat …, kao i
  opći dio vježbeničkog staža".
* Pravilnik čl. 7 st. 3: "Zdravstveni djelatnik koji je vježbenički staž obavio u inozemstvu, a plan i program
  obavljenog vježbeničkog staža bitno ne odstupa od plana i programa iz člana 4. Pravilnika, u obavezi je obnoviti
  samo opći dio staža koji se odnosi na "Osnove ustavnog sustava Bosne i Hercegovine i Federacije Bosne i
  Hercegovine, kao i organizacije zdravstvene zaštite i zdravstvenog osiguranja u Federaciji Bosne i Hercegovine"."

**Reading.** "priznati u cijelosti" (st. 1) recognises the whole vježbenički staž: the worker is treated as having
done it and has no part of it left to do (Pravilnik čl. 7 st. 2 shows that what is renewed is what was not
recognised). čl. 7 st. 3 obliges every worker whose programme does not substantially depart (exactly the law's
condition for any recognition) to renew the general part, so for that worker the staž is never recognised whole.
The conduct is the extent of the recognition the minister's decision gives; the Pravilnik's duty on the worker is
read as fixing that the general part stays unrecognised (the extent is not `whole`).

*The reading not taken.* "vježbenički staž obavljen u inozemstvu … u cijelosti" could be read as all of what was done
abroad, the general part on the Bosnian constitution never being part of a staž abroad; the Pravilnik's own words
support that view (čl. 7 st. 1 "cijeli … vježbeničkog staža iz stručnog dijela"; čl. 9 st. 2 speaks of a worker
"kojem je priznat cijeli vježbenički staž" while čl. 7 st. 3 still requires the general part). Against it: the law
makes the general subjects an exception only for the exam (st. 3: "izuzev osnova ustavnoga sustava …"), not for the
staž, and the staž the law knows is one six-month staž (čl. 76 st. 1). The collision rests on the plain reading.

**Dates.** The Pravilnik's comparison is with the programme of the Pravilnik 4/04, which was the programme valid in
the Županija until the Pravilnik 3/25 repealed it (from 19 March 2025, its čl. 28). The witness is a request decided
while both 9/13 and 4/04 applied (from 28 November 2013), when the two comparisons are the same; after that the
reference of čl. 4 and čl. 7 st. 3 goes to a repealed rulebook (if read as the programme now valid, the collision
remains). The model keeps the two comparisons apart (`departsFromValid`, `departsFrom404`).

**The collision.** A nurse with secondary education, a Bosnian citizen living in the Federation with a nostrified
certificate, asks for recognition of a staž done abroad whose programme does not substantially depart from the
Posavski one. The law lets the minister recognise it whole; the Pravilnik obliges the nurse to renew the general part.

**Priority.** A law against its bylaw; neither yields (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0577CrossCheck

open BihLaw

/-- A request for recognition of a staž done abroad. -/
structure Situation where
  /-- a health worker of higher (viša) or secondary education (Pravilnik čl. 1, Zakon čl. 77a st. 5) -/
  visaOrSrednja : Bool
  /-- the vježbenički staž was done abroad -/
  stazAbroad : Bool
  /-- the programme abroad substantially departs from the programme valid in the Županija (Zakon čl. 77a st. 1) -/
  departsFromValid : Bool
  /-- it substantially departs from the plan and programme of the Pravilnik 4/04 (Pravilnik čl. 4, čl. 7 st. 3) -/
  departsFrom404 : Bool
  /-- a nostrified diploma or certificate (Pravilnik čl. 2) -/
  nostrified : Bool
  /-- residence in the Federation, or for a foreigner a stay permit (Pravilnik čl. 3) -/
  residenceOk : Bool
  /-- a documented request filed with the Ministry (Pravilnik čl. 5) -/
  request : Bool
  deriving Repr, DecidableEq

/-- How much of the staž the minister's decision recognises. -/
inductive Extent where
  | whole
  | part
  | refused
  deriving Repr, DecidableEq

structure Conduct where
  extent : Extent
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw,
    act := "Pravilnik o uvjetima i načinu priznavanja vježbeničkog staža i stručnog ispita zdravstvenih djelatnika sa završenom višom i srednjom stručnom spremom koji je obavljen i položen u inozemstvu",
    gazette := "Narodne novine Županije Posavske 9/13", article }

/-- Zakon čl. 77a st. 1. Conditions: a vježbenički staž "obavljen u inozemstvu" whose programme "bitno ne odstupa
od programa koji je važeći na teritoriju Županije Posavske" (on a request, decided by "rješenje", st. 2).
Permission: the minister "može … priznati u cijelosti ili djelomice". -/
def lawRecognise : Norm Situation Conduct :=
  { source := zakon "čl. 77a st. 1"
    scope := fun s => s.stazAbroad = true ∧ s.departsFromValid = false ∧ s.request = true
    deontic := .permission fun _ c => c.extent = .whole ∨ c.extent = .part }

/-- Pravilnik čl. 7 st. 3 (with st. 1 and čl. 2, 3, 5). Conditions: a health worker of viša or srednja education
"koji je vježbenički staž obavio u inozemstvu, a plan i program obavljenog vježbeničkog staža bitno ne odstupa od plana
i programa iz člana 4.", meeting the conditions of recognition (nostrification, residence, documented request).
Duty: "u obavezi je obnoviti samo opći dio staža": the general part is not recognised, so the extent is not whole. -/
def bylawRenew : Norm Situation Conduct :=
  { source := pravilnik "čl. 7 st. 3"
    scope := fun s => s.visaOrSrednja = true ∧ s.stazAbroad = true ∧ s.departsFrom404 = false ∧
      s.nostrified = true ∧ s.residenceOk = true ∧ s.request = true
    deontic := .duty fun _ c => c.extent ≠ .whole }

/-- The witness: a nurse with secondary education, staž abroad not substantially departing from the Posavski
programme (that of 4/04, valid at the time), nostrified certificate, residence in the Federation, documented
request. -/
def witness : Situation :=
  { visaOrSrednja := true, stazAbroad := true, departsFromValid := false, departsFrom404 := false,
    nostrified := true, residenceOk := true, request := true }

theorem collide : Collide lawRecognise bylawRenew witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
    ⟨⟨.whole⟩, Or.inl rfl, fun h => h rfl⟩⟩

theorem unsettled : ¬ Settled lawRecognise bylawRenew ∧ ¬ Settled bylawRenew lawRecognise :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Control: a partial recognition (the professional part) is allowed by the law and meets the Pravilnik. -/
theorem partial_meets_both : (Extent.part = .whole ∨ Extent.part = .part) ∧ Extent.part ≠ .whole :=
  ⟨Or.inr rfl, by decide⟩

/-- A nurse with secondary education whose staž abroad does not substantially depart from the Posavski programme:
Zakon čl. 77a st. 1 lets the minister recognise the staž "u cijelosti", Pravilnik čl. 7 st. 3 obliges the nurse to
renew the general part, so the whole staž is never recognised. A bylaw against its law; neither yields. -/
theorem conflict : GenuineConflict lawRecognise bylawRenew :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0577CrossCheck

import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0074, cross-check (MH-312)

Second formalization, written without reading `BihLaw.Findings.Bih0074` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/state/zakon-o-javnim-nabavkama/` and
`corpus/state/pravilnik-o-formi-garancije-za-ozbiljnost-ponude-i-izvrsenje-ugovora/`.

**The law.** Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; čl. 61 and čl. 15
st. 2 tač. d unchanged since 39/14):

* čl. 2 st. 1 tač. t: "lot (grupa) je dio predmeta nabavke nastao kao rezultat dijeljenja predmeta
  nabavke u posebne, srodne cjeline, …"
* čl. 15 st. 2 tač. d: "Ako je javna nabavka robe, usluga ili radova podijeljena u nekoliko lotova,
  procijenjena vrijednost predstavlja zbir svih takvih lotova i ona se koristi za određivanje
  vrijednosnog razreda te nabavke;"
* čl. 61 st. 2: "Ugovorni organ može zahtijevati da se ponuda garantira odgovarajućom garancijom za
  ozbiljnost ponude. Garancija za ozbiljnost ponude ne može se zahtijevati ako je vrijednost nabavke
  manja od 100.000,00 KM."
* čl. 61 st. 3: where the value of the procurement is 100 000 KM or more, the guarantee "neće preći
  1,5% procijenjene vrijednosti ugovora".
* čl. 61 st. 6: "Forme garancije … definirat će se podzakonskim aktom koji donosi Agencija."

**The bylaw.** Pravilnik o formi garancije za ozbiljnost ponude i izvršenje ugovora (Službeni
glasnik BiH 90/14), adopted by the director of the Agency under ZJN čl. 61 st. 6:

* čl. 2 st. 2: "U slučaju da je predmet nabavke podijeljen u lotove, garancija za ozbiljnost ponude
  se dostavlja za svaki lot pojedinačno, ukoliko se zahtijeva, samo ako je vrijednost lota jednaka
  ili veća od 100.000,00 KM."

**The collision.** A procurement of goods divided into three lots of 50 000 KM: its value is
150 000 KM (čl. 15 st. 2 tač. d). The law allows the contracting authority to require a tender
guarantee (up to 1,5 % of the contract, 750 KM for a lot); the Pravilnik allows a guarantee for a lot
only if the lot is worth 100 000 KM or more, so none for these lots. Requiring 750 KM for lot 1 is
allowed by the law and forbidden by the Pravilnik. A bylaw against its law, neither yielding:
genuine (`conflict`).

**Readings.**

* "vrijednost nabavke" in čl. 61 st. 2 is the value of the procurement, which for a procurement in
  lots is the sum of the lots (čl. 15 st. 2 tač. d: "koristi se za određivanje vrijednosnog razreda
  te nabavke"); a lot is a "dio predmeta nabavke" (čl. 2 tač. t), not a procurement of its own. St. 3
  speaks of the "vrijednost ugovora" for the amount, so the law distinguishes the two. Read with
  "vrijednost nabavke" as the lot's value, the law and the Pravilnik would agree and there would be
  no conflict.
* The cap of st. 3 is applied to the lot's contract (the contract awarded for the lot); the witness's
  amount is within it on any reading (1,5 % of the lot).
* Pravilnik čl. 1 st. 2 ("u slučajevima i pod uslovima predviđenim u članu 61. Zakona") says when the
  forms are used; it is not a clause by which čl. 2 st. 2 yields to the law, so no `yields`.
* The Pravilnik is the rule of the "forme" (čl. 61 st. 6); whether it could set a threshold at all is
  a question of delegation, not modelled; the collision does not depend on it.
-/

namespace BihLaw.Findings.Bih0074CrossCheck

open BihLaw

/-- A procurement and the lot whose tender guarantee is in question. -/
structure Situation where
  /-- the estimated values of the lots (KM); one entry if the procurement is not divided -/
  lots : List Nat
  /-- the estimated value of the lot in question (KM) -/
  lotValue : Nat
  deriving Repr, DecidableEq

/-- The value of the procurement: the sum of its lots (ZJN čl. 15 st. 2 tač. d). -/
def Situation.procurementValue (s : Situation) : Nat := s.lots.foldr (· + ·) 0

/-- The procurement is divided into lots. -/
def Situation.divided (s : Situation) : Prop := 2 ≤ s.lots.length ∧ s.lotValue ∈ s.lots

/-- What the contracting authority requires for a tender for the lot. -/
structure Conduct where
  requiresGuarantee : Bool
  /-- the amount of the guarantee (KM) -/
  amount : Nat
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o formi garancije za ozbiljnost ponude i izvršenje ugovora",
    gazette := "Službeni glasnik BiH 90/14", article }

/-- ZJN čl. 61 st. 2, 3 with čl. 15 st. 2 tač. d. Condition: the "vrijednost nabavke" (the sum of
the lots) is not "manja od 100.000,00 KM". Permission: the authority "može zahtijevati" a tender
guarantee not exceeding "1,5% procijenjene vrijednosti ugovora" (here the lot's). -/
def mayRequire : Norm Situation Conduct :=
  { source := lawSrc "čl. 61 st. 2",
    scope := fun s => 100000 ≤ s.procurementValue,
    deontic := .permission fun s c =>
      c.requiresGuarantee = true ∧ 1000 * c.amount ≤ 15 * s.lotValue }

/-- Pravilnik čl. 2 st. 2. Conditions: "predmet nabavke podijeljen u lotove" and the lot's value
below 100 000 KM. Duty: no guarantee for that lot ("samo ako je vrijednost lota jednaka ili veća od
100.000,00 KM"). -/
def notBelowLotThreshold : Norm Situation Conduct :=
  { source := pravSrc "čl. 2 st. 2",
    scope := fun s => s.divided ∧ s.lotValue < 100000,
    deontic := .duty fun _ c => c.requiresGuarantee = false }

/-- The witness: three lots of 50 000 KM, lot 1 in question. -/
def witness : Situation := { lots := [50000, 50000, 50000], lotValue := 50000 }

/-- A guarantee of 750 KM (1,5 % of the lot). -/
def guarantee : Conduct := { requiresGuarantee := true, amount := 750 }

theorem collide : Collide mayRequire notBelowLotThreshold witness := by
  refine ⟨⟨show 100000 ≤ witness.procurementValue by decide, fun e he => by cases he⟩,
    ⟨⟨show witness.divided from ⟨by decide, by decide⟩, show witness.lotValue < 100000 by decide⟩, fun e he => by cases he⟩, guarantee, ⟨rfl, by decide⟩, ?_⟩
  show ¬ (true = false)
  decide

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled :
    ¬ Settled mayRequire notBelowLotThreshold ∧ ¬ Settled notBelowLotThreshold mayRequire :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails mayRequire notBelowLotThreshold witness :=
  (superior_beats_posterior (a := mayRequire) (b := notBelowLotThreshold) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- A procurement of 150 000 KM in three lots of 50 000 KM: the law lets the contracting authority
require a tender guarantee of 750 KM for a lot; the Pravilnik forbids any guarantee for a lot under
100 000 KM. -/
theorem conflict : GenuineConflict mayRequire notBelowLotThreshold :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0074CrossCheck

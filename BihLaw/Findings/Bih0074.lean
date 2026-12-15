import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0074: tender guarantee per lot: allowed when the procurement (the sum of the lots) is worth 100 000 KM or more (ZJN čl. 61 st. 2, 15 st. 2 tač. d) vs only for lots worth 100 000 KM or more (Pravilnik o formi garancije čl. 2 st. 2)

Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; the corpus's consolidation, no
official consolidated text; čl. 61 is unchanged since 39/14) and the Agency's Pravilnik o formi garancije
za ozbiljnost ponude i izvršenje ugovora (Službeni glasnik BiH 90/14), adopted under ZJN čl. 61 st. 6
('Forme garancije … definirat će se podzakonskim aktom koji donosi Agencija'). Formalized in MH-115.

The law lets the contracting authority require a tender guarantee, but not 'ako je vrijednost nabavke
manja od 100.000,00 KM' (čl. 61 st. 2); for a procurement divided into lots 'procijenjena vrijednost
predstavlja zbir svih takvih lotova' (čl. 15 st. 2 tač. d). The rulebook: with lots, the guarantee 'se
dostavlja za svaki lot pojedinačno, ukoliko se zahtijeva, samo ako je vrijednost lota jednaka ili veća od
100.000,00 KM' (čl. 2 st. 2).

Witness: a procurement of 300 000 KM in two lots, of 250 000 KM and 50 000 KM. The law allows a tender
guarantee for the tenders on the 50 000 KM lot (the procurement is worth 300 000 KM); the rulebook forbids
requiring one for that lot.

Modelling choices.
* 'vrijednost nabavke' in čl. 61 st. 2 is read as the value of the procurement, which čl. 15 st. 2 tač. d
  makes the sum of the lots. Where the law means a lot's value it says so: čl. 108 st. 3 bases the appeal
  fee on 'procijenjenoj vrijednosti lota na koji se žali' when the appeal concerns only some lots. The
  other reading (the lot's value) is the finding's doubt; on it the rulebook only repeats the law
  (`no_collision_if_per_lot`).
* The rulebook's čl. 1 st. 2 (forms to be used 'u slučajevima i pod uslovima predviđenim u članu 61.
  Zakona') is a statement of scope, not a clause yielding to the law; it is not encoded.
* Conduct: whether the authority requires a tender guarantee for the tenders on the lot.
-/

namespace BihLaw.Findings.Bih0074

/-- One lot of a procurement divided into lots (values in KM, without VAT). -/
structure Lot where
  /-- The estimated value of the procurement: the sum of its lots (čl. 15 st. 2 tač. d). -/
  procurementValue : Nat
  /-- The estimated value of this lot. -/
  lotValue : Nat
  deriving Repr

/-- Conduct: the authority requires a tender guarantee for the tenders on the lot. -/
abbrev Requires := Bool

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o formi garancije za ozbiljnost ponude i izvršenje ugovora",
    gazette := "Službeni glasnik BiH 90/14", article }

/-- ZJN čl. 61 st. 2: "Ugovorni organ može zahtijevati da se ponuda garantira odgovarajućom garancijom za
ozbiljnost ponude. Garancija za ozbiljnost ponude ne može se zahtijevati ako je vrijednost nabavke manja od
100.000,00 KM." Čl. 15 st. 2 tač. d: "Ako je javna nabavka robe, usluga ili radova podijeljena u nekoliko
lotova, procijenjena vrijednost predstavlja zbir svih takvih lotova i ona se koristi za određivanje
vrijednosnog razreda te nabavke;"

Conditions encoded: the procurement (sum of the lots, not less than the lot) worth 100 000 KM or more.
Allowed: requiring the guarantee. -/
def lawPermits : Norm Lot Requires :=
  { source := lawSource "čl. 61 st. 2, čl. 15 st. 2 tač. d"
    scope := fun l => l.lotValue ≤ l.procurementValue ∧ 100000 ≤ l.procurementValue
    deontic := .permission fun _ r => r = true }

/-- Pravilnik čl. 2 st. 2: "U slučaju da je predmet nabavke podijeljen u lotove, garancija za ozbiljnost
ponude se dostavlja za svaki lot pojedinačno, ukoliko se zahtijeva, samo ako je vrijednost lota jednaka ili
veća od 100.000,00 KM."

Conditions encoded: a procurement divided into lots (the lot not worth more than the sum). Compliant: no
guarantee required for the lot, or the lot worth 100 000 KM or more. -/
def rulebookLimit : Norm Lot Requires :=
  { source := rulebookSource "čl. 2 st. 2"
    scope := fun l => l.lotValue ≤ l.procurementValue
    deontic := .duty fun l r => r = false ∨ 100000 ≤ l.lotValue }

/-- Witness: the 50 000 KM lot of a 300 000 KM procurement. -/
def witness : Lot := { procurementValue := 300000, lotValue := 50000 }

theorem collide : Collide lawPermits rulebookLimit witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl (show witness.lotValue ≤ witness.procurementValue by decide),
    true, rfl, by simp [witness]⟩

/-- The witness in words: a procurement of 300 000 KM is divided into a lot of 250 000 KM and one of
50 000 KM. ZJN čl. 61 st. 2 with čl. 15 st. 2 tač. d allows a tender guarantee for the 50 000 KM lot (the
procurement is worth 300 000 KM); Pravilnik čl. 2 st. 2 forbids it (the lot is worth less than
100 000 KM). The rulebook is a bylaw of the law, neither yields to the other, and specialis and posterior do
not reach across ranks: the collision is genuine. -/
theorem conflict : GenuineConflict lawPermits rulebookLimit :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The other reading: 'vrijednost nabavke' in čl. 61 st. 2 as the value of the lot. -/
def lawPermitsPerLot : Norm Lot Requires :=
  { lawPermits with scope := fun l => l.lotValue ≤ l.procurementValue ∧ 100000 ≤ l.lotValue }

/-- On that reading the rulebook only repeats the law: no collision anywhere. -/
theorem no_collision_if_per_lot (l : Lot) : ¬ Collide lawPermitsPerLot rulebookLimit l := by
  intro ⟨⟨⟨_, hv⟩, _⟩, _, c, hc, hn⟩
  exact hn (Or.inr hv)

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (l : Lot) (ha : lawPermits.applies l) (hb : rulebookLimit.applies l) :
    Prevails lawPermits rulebookLimit l :=
  (superior_beats_posterior (a := lawPermits) (b := rulebookLimit) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0074

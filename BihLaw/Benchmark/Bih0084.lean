import BihLaw.Threshold
import BihLaw.Search

/-!
# BihLaw.Benchmark.Bih0084

MH-354 benchmark case 6 (a rejected finding with no Lean module): the procedures for low-value
contracts of the Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24, as rebuilt in
`corpus/state/zakon-o-javnim-nabavkama`), čl. 87 st. 2 and 3, encoded afresh into the threshold grid.

čl. 87 st. 2: "Ugovorni organ provodi postupak konkurentskog zahtjeva za dostavu ponuda u slučaju da
je procijenjena vrijednost nabavke robe ili usluge manja od iznosa od 50.000,00 KM, … pri čemu ni
ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije jednaka ili veća od
50.000,00 KM za robu ili usluge, …"

čl. 87 st. 3: "Ugovorni organ provodi postupak direktnog sporazuma za nabavku robe, usluga ili radova
čija je procijenjena vrijednost jednaka ili manja od iznosa od 6.000,00 KM, pri čemu ni ukupna
procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije veća od 10.000,00 KM."

Kept explicit:
* scope: purchases of goods or services, in both norms alike (works have the 80.000,00 KM bounds of
  st. 2 and are left out of the situation type, not out of one norm); two measures in fening, the
  value of the purchase and the annual value of purchases of the same kind. That the annual value
  includes the purchase is a constraint between two measures, which the grid does not support; the
  witness below happens to respect it.
* st. 4 (the authority "može" use a regular procedure instead) is a permission across both
  paragraphs and is not modelled; it does not choose between st. 2 and st. 3.
* one act and version: priority by specialis only.

Results: the grid finds the raw collision (both paragraphs fix a different procedure for a purchase
of 0 KM with 0 KM a year, and every purchase up to 6.000,00 KM), and *lex specialis* settles it
(st. 3 is strictly narrower): **no genuine conflict**, now proved where the finding was rejected in
prose. A false candidate of the search, removed by the priority layer.
-/

namespace BihLaw.Benchmark.Bih0084

open BihLaw.Threshold

def zjn (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- The procedure a paragraph makes the authority use. -/
inductive Procedure where
  | konkurentskiZahtjev
  | direktniSporazum
  deriving DecidableEq, Repr

def value : Measure := { name := "procijenjena vrijednost nabavke", unit := "fening" }
def annual : Measure :=
  { name := "ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou", unit := "fening" }

def lt (i k : Nat) : Condition := .atom (.cmp i .lt k "fening")
def le (i k : Nat) : Condition := .atom (.cmp i .le k "fening")

def st2When : Condition := .and (lt 0 5000000) (lt 1 5000000)
def st3When : Condition := .and (le 0 600000) (le 1 1000000)

/-- A purchase of goods or services. -/
structure Purchase where
  value : Nat
  annual : Nat
  deriving DecidableEq, Repr

def purchases : Reading Purchase where
  measures := [value, annual]
  read s i := if i = 0 then s.value else s.annual
  build x := ⟨x 0, x 1⟩
  read_build x i hi := by
    have : i = 0 ∨ i = 1 := by simp at hi; omega
    rcases this with rfl | rfl <;> rfl

abbrev ProcNorm := ThresholdNorm Purchase Procedure Procedure (Outcomes.exact Procedure) purchases

def plain (article : String) (when : Condition) (p : Procedure) : ProcNorm where
  norm := { source := zjn article, scope := fun s => when.Holds (purchases.read s),
            deontic := .duty fun _ c => c = p }
  when := when
  out := p
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

def st2 : ProcNorm := plain "čl. 87 st. 2" st2When .konkurentskiZahtjev
def st3 : ProcNorm := plain "čl. 87 st. 3" st3When .direktniSporazum

/-- The grid finds the raw collision at its lowest point. -/
theorem search : checkOverlaps (schedule _ purchases [st2, st3]) =
    .found [([0, 0], "čl. 87 st. 2", "čl. 87 st. 3"), ([0, 0], "čl. 87 st. 3", "čl. 87 st. 2")] := by
  decide

theorem collide : Collide st2.norm st3.norm ⟨0, 0⟩ :=
  (collide_iff st2 st3 _).2 ⟨by decide, by decide, rfl⟩

/-- St. 3 is strictly narrower than st. 2 (6.000,00 KM ≤ 50.000,00 KM, 10.000,00 KM a year < 50.000,00
KM), in one act: settled by *lex specialis*. -/
theorem settled : Settled st3.norm st2.norm := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun t h => ?_, ⟨⟨600001, 0⟩, ?_, ?_⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · have h' : t.value ≤ 600000 ∧ t.annual ≤ 1000000 := by
      simpa [st3, plain, st3When, le, purchases, Condition.Holds, Atom.Holds, Cmp.Holds] using h
    show st2When.Holds (purchases.read t)
    simp [st2When, lt, purchases, Condition.Holds, Atom.Holds, Cmp.Holds]
    omega
  · show st2When.Holds (purchases.read ⟨600001, 0⟩); decide
  · show ¬ st3When.Holds (purchases.read ⟨600001, 0⟩); decide

/-- However many collisions the search lists, none is a genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict st2.norm st3.norm :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled)

end BihLaw.Benchmark.Bih0084

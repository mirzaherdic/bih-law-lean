import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1866: the court that keeps the court register of institutions in Županija Posavska: the cantonal court (Zakon o ustanovama čl. 66 st. 2) and the Municipal Court in Orašje (FBiH Zakon o sudovima čl. 24)

Županija Posavska: Zakon o ustanovama (Narodne novine Županije Posavske 5/98, as published, no amending act found). Federation: Zakon o sudovima u
Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10, 7/13, 52/14, 85/21) and Zakon o
registraciji poslovnih subjekata u Federaciji Bosne i Hercegovine (27/05, 68/05, 43/09, 63/14, 32/19, 85/21), the amendments
applied in `corpus/`. Formalized in MH-1370.

* Zakon o ustanovama čl. 66 st. 1: "Ustanove, podružnice ustanova i zajednice ustanova upisuju se u sudski registar ustanova."
  St. 2: "Sudski registar ustanova vodi županijski sud, na čijem je području sjedište ustanove."
* Zakon o sudovima čl. 24: "Poslove upisa u registre pravnih lica vrše općinski sudovi u: … Orašju, Tuzli, …
  za područje cijelog kantona."
* Zakon o registraciji čl. 8 st. 1: "Registar vode sudovi određeni zakonom kojim se uređuje organizacija i nadležnost sudova u
  Federaciji". St. 2: "Subjekt upisa može biti registriran samo kod nadležnog registarskog suda."
* The registration law covers these entries: čl. 5 st. 2 lists "ustanove"; čl. 6 st. 2: "Odredbe ovog Zakona primjenjuju se i na
  upis u sudski registar pravnih lica za koje je zakonom kantona predviđeno da se upisuju u sudski registar."

**Both govern** an institution with its seat in the canton. It is a legal person (čl. 2 of the cantonal law), and so is a
community of institutions (čl. 61); a branch is not (čl. 9 st. 3), so it is left out of the federal norm here.

**The conduct** is which courts keep the entry of the institution in the court register. That it may be one court only comes
from čl. 8 st. 2 of the registration law ('samo'), not from the choice of type: `both_courts_meet_article24_alone` shows that
without it a double entry would honour both provisions.

**Priority.** Two legal orders. Zakon o sudovima čl. 80 st. 2: "U slučaju da je ovaj Zakon u suprotnosti sa drugim zakonima u
Federaciji primjenjivat će se ovaj Zakon", written as `overrides`. It names the law to apply. Across legal orders that is a finding of
subordinate illegality, not a settled pair (`docs/method/conflicts.md`, on the like clause of the misdemeanour law, MH-988);
st. 4 ordered the cantons to align their laws within 90 days. Between two laws of one order it would settle the pair
(`settled_if_one_order`). The cantonal čl. 66 has no clause by which it gives way.

**Readings not taken.** (1) Zakon o sudovima čl. 28 tač. 3 g) lets a cantonal court do "druge poslove određene zakonom". It does not
open čl. 24 to another law: čl. 24 has no reservation, and čl. 27 tač. 5 g), on the same work, has none either, where items a) to c)
beside it say "ako zakonom nije drugačije određeno". (2) Čl. 66 st. 3 of the cantonal law applies the rules on registering public
companies "na odgovarajući način" to the entry of institutions; it does not replace the court that st. 2 names.
-/

namespace BihLaw.Findings.Bih1866

open BihLaw

/-- What is entered in a court register. -/
inductive Subject where
  | institution
  /-- "zajednica ustanova", a legal person (cantonal law čl. 61) -/
  | community
  /-- "podružnica ustanove", not a legal person (cantonal law čl. 9 st. 3) -/
  | branch
  | company
  deriving DecidableEq

/-- An entry to be made in a court register. -/
structure Entry where
  subject : Subject
  /-- the seat is in Županija Posavska, which is the area of its cantonal court -/
  seatInCanton : Bool
  /-- an institution, branch or community under the cantonal law on institutions -/
  underCantonalLaw : Bool

inductive Court where
  /-- the cantonal court ("županijski sud") -/
  | cantonal
  /-- the Municipal Court in Orašje -/
  | municipalOrasje
  | other
  deriving DecidableEq

/-- Which courts keep the subject's entry in the court register. -/
abbrev Keeping := Court → Bool

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o ustanovama",
    gazette := "Narodne novine Županije Posavske 5/98", article }

def courtsSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o sudovima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article }

/-- Cantonal čl. 66 st. 2 with st. 1 (quoted above). Conditions encoded: an institution, a branch or a community of institutions
under the cantonal law; its seat in the area of the cantonal court. Compliant: the cantonal court keeps the entry. -/
def cantonalCourtKeeps : Norm Entry Keeping :=
  { source := cantonSrc "čl. 66 st. 2"
    enacted := 19980901
    scope := fun e => e.subject ≠ .company ∧ e.underCantonalLaw = true ∧ e.seatInCanton = true
    deontic := .duty fun _ keeps => keeps .cantonal = true }

/-- Zakon o sudovima čl. 24 with Zakon o registraciji čl. 5 st. 2, čl. 6 st. 2 and čl. 8 st. 1 and 2 (quoted above). Conditions encoded: the entry
of a legal person; its seat in the canton. Compliant: the Municipal Court in Orašje keeps the entry, and no other court does.
`overrides`: čl. 80 st. 2 (quoted above), over other laws. -/
def municipalCourtKeeps : Norm Entry Keeping :=
  { source := courtsSrc "čl. 24"
    enacted := 20050712
    scope := fun e => e.subject ≠ .branch ∧ e.seatInCanton = true
    overrides := fun src => src.rank = .law ∧ src.act ≠ "Zakon o sudovima u Federaciji Bosne i Hercegovine"
    deontic := .duty fun _ keeps => ∀ c, keeps c = true ↔ c = .municipalOrasje }

/-- An institution founded under the cantonal law, with its seat in Orašje. -/
def witness : Entry := { subject := .institution, seatInCanton := true, underCantonalLaw := true }

/-- The norms collide on every institution and community of institutions of the canton. -/
theorem collide_of (e : Entry) (hs : e.subject = .institution ∨ e.subject = .community)
    (hl : e.underCantonalLaw = true) (hc : e.seatInCanton = true) :
    Collide cantonalCourtKeeps municipalCourtKeeps e := by
  have h1 : e.subject ≠ .company := by rcases hs with h | h <;> rw [h] <;> decide
  have h2 : e.subject ≠ .branch := by rcases hs with h | h <;> rw [h] <;> decide
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨h1, hl, hc⟩, Norm.applies_of_no_exceptions rfl ⟨h2, hc⟩, ?_⟩
  intro keeps ⟨ha, hb⟩
  exact Court.noConfusion ((hb .cantonal).1 ha)

theorem unsettled : ¬ Settled cantonalCourtKeeps municipalCourtKeeps ∧ ¬ Settled municipalCourtKeeps cantonalCourtKeeps :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness in words: an institution founded under the cantonal law, with its seat in Orašje, is to be entered in the court
register. Čl. 66 st. 2 of the cantonal law has the cantonal court keep that register; čl. 24 of the federal law on courts gives
the registers of legal persons of the whole canton to the Municipal Court in Orašje, and the registration law lets the institution be
registered only there. Two legal orders; neither norm gives way to the other within one. -/
theorem conflict : GenuineConflict cantonalCourtKeeps municipalCourtKeeps :=
  ⟨witness, collide_of witness (Or.inl rfl) rfl rfl, unsettled⟩

/-- What the collision needs from the registration law: if čl. 24 asked only that the municipal court keep an entry, an entry in both
courts would honour both provisions. Čl. 8 st. 2 ('samo kod nadležnog registarskog suda') excludes it. -/
theorem both_courts_meet_article24_alone :
    ∃ keeps : Keeping, keeps .cantonal = true ∧ keeps .municipalOrasje = true :=
  ⟨fun _ => true, rfl, rfl⟩

/-- Control: a company is entered under the federal norm only. -/
theorem apart_if_company (e : Entry) (h : e.subject = .company) : ¬ Collide cantonalCourtKeeps municipalCourtKeeps e :=
  fun hc => hc.1.1.1 h

/-- Control: a seat outside the canton is under neither norm. -/
theorem apart_if_seat_elsewhere (e : Entry) (h : e.seatInCanton = false) :
    ¬ Collide cantonalCourtKeeps municipalCourtKeeps e :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2)

/-- The cantonal norm as if a law of the Federation contained it. -/
def asFederalLaw : Norm Entry Keeping :=
  { cantonalCourtKeeps with source := { cantonSrc "čl. 66 st. 2" with jurisdiction := .fbih } }

/-- Between two laws of one legal order čl. 80 st. 2 (and the later date) would settle the pair for the law on courts. The finding rests on
the cantonal law being of another legal order. -/
theorem settled_if_one_order : Settled municipalCourtKeeps asFederalLaw := by
  refine ⟨⟨.express, rfl, Or.inr ⟨⟨rfl, by decide⟩, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact not_moreSpecific_of (a := asFederalLaw) (b := municipalCourtKeeps)
      (t := { subject := .branch, seatInCanton := true, underCantonalLaw := true })
      ⟨by decide, rfl, rfl⟩ (fun h => h.1 rfl) hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih1866

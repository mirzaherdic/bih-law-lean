import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1504, cross-check (MH-1416)

Second formalization, written without reading `BihLaw.Findings.Bih1504` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1416 and the texts in `corpus/`.

**The texts.**

* Canton, čl. 170c (inserted by 12/25): "Kada se dostava pismena vrši putem operatera poštanskog prometa, smatrat će se da je
  dostava pismena, osim prekršajnog naloga i zahtjeva za pokretanje prekršajnog postupka, izvršena po isteku osam radnih dana od
  upućivanja pismena preporučeno na adresu sjedišta pravne osobe iz sudskog registra ili adresu registra prebivališta ili
  boravišta za odgovornu fizičku osobu."
* FBiH, čl. 135: "Kada se dostava pismena vrši putem pošte, smatrat će se da je dostavljanje izvršeno po isteku pet radnih dana po
  upućivanju pismena preporučeno na adresu sjedišta pravnog lica iz sudskog registra ili adresu registra prebivališta ili
  boravišta za fizičko lice."
* 'Pismeno' is every act an inspector issues in supervision (canton čl. 2 tač. h; FBiH čl. 2 tač. 5 f).

**Does part VII of the FBiH law bind a cantonal inspector?** Read: yes, at least when the inspector oversees federal or BiH
regulations.

* Čl. 1 names two subjects side by side: inspection "iz nadležnosti federalnih organa uprave" and "jedinstveni postupak
  inspekcijskog nadzora u Federaciji BiH". The second would add nothing if part VII were for federal inspectors only.
* Čl. 2 tač. 2 defines 'inspektor' without a level of government. Where the law means only the federal one it says so
  (čl. 136 st. 1, čl. 137 st. 1 'federalnog inspektora').
* Part VII itself reckons with cantonal inspectors: čl. 107 st. 2 "budžeta nivoa vlasti (Federacija, kanton) zavisno od nivoa
  postupajućeg inspektora"; čl. 137 st. 2 and čl. 139 the appeal against their decisions; čl. 147 st. 1 tač. 6 the seal "Federalne
  uprave, odnosno organa nadležnog za obavljanje inspekcijskih poslova".
* Against: čl. 2 tač. 1 defines 'inspekcijski organ' as a federal body. The articles used here speak of the 'inspektor'.

`binds` takes the narrower form (federal or BiH regulations); `conflict_any_regulation` gives the wider one, and
`no_collision_if_federal_only` shows that the finding falls if part VII is for federal inspectors only.

**Readings.** Both articles fix the moment service counts as made, from which the time for appeal runs. Both count working days from
dispatch by registered post. The canton's natural person is the 'odgovorna fizička osoba', the Federation's any natural person; the
witness uses a legal person's seat, which both name in the same words. The canton's exclusion of misdemeanour documents is an
exception of čl. 170c only.
-/

namespace BihLaw.Findings.Bih1504CrossCheck

open BihLaw

/-- Whose inspector carries out the supervision. -/
inductive Level where
  | federal
  | cantonal
  deriving Repr, DecidableEq

/-- Whose regulation the supervision enforces. -/
inductive Regulation where
  | federalOrState
  | cantonal
  deriving Repr, DecidableEq

/-- Part VII binds the inspector: a federal one always, a cantonal one when overseeing federal or BiH regulations. -/
def binds (l : Level) (r : Regulation) : Prop := l = .federal ∨ r = .federalOrState

/-- The wider reading: every inspector in the Federation ('jedinstveni postupak'). -/
def bindsAll (_ : Level) (_ : Regulation) : Prop := True

/-- The reading not taken: federal inspectors only. -/
def bindsFederal (l : Level) (_ : Regulation) : Prop := l = .federal

/-- To whose registered address the document was sent. -/
inductive Addressee where
  | legalPersonSeat
  | responsibleNaturalPerson
  | otherNaturalPerson
  deriving Repr, DecidableEq

/-- A document an inspector issued in supervision, sent by post. -/
structure Situation where
  inspector : Level
  regulation : Regulation
  addressee : Addressee
  registeredPost : Bool
  /-- a misdemeanour order or a request to start misdemeanour proceedings -/
  misdemeanourDocument : Bool
  deriving Repr, DecidableEq

/-- Conduct: the number of working days after dispatch on whose expiry the document is treated as served. -/
abbrev Moment := Patterns.Qty .workingDay

/-- Where the exception is written. -/
def exceptionSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o inspekcijama Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article := "čl. 170c" }

/-- Canton čl. 170c, with the misdemeanour documents as an exception. -/
def cantonal : Norm Situation Moment where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o inspekcijama Županije Zapadnohercegovačke"
      gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article := "čl. 170c" }
  enacted := 20250611
  scope s := s.inspector = .cantonal ∧ s.registeredPost = true ∧ s.addressee ≠ .otherNaturalPerson
  exceptions := [⟨exceptionSource, fun s => s.misdemeanourDocument = true⟩]
  deontic := .duty fun _ c => c = Patterns.workingDays 8

/-- FBiH čl. 135. `b`: whom part VII binds. -/
def federalFor (b : Level → Regulation → Prop) : Norm Situation Moment where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o inspekcijama Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article := "čl. 135" }
  enacted := 20140911
  scope s := b s.inspector s.regulation ∧ s.registeredPost = true
  deontic := .duty fun _ c => c = Patterns.workingDays 5

def federal : Norm Situation Moment := federalFor binds

/-- A cantonal inspector's decision under a federal law, sent by registered post to a company's registered seat. -/
def witness : Situation := ⟨.cantonal, .federalOrState, .legalPersonSeat, true, false⟩

theorem clash (b : Level → Regulation → Prop) (s : Situation) :
    Deontic.Clash cantonal.deontic (federalFor b).deontic s := by
  intro c h
  have h1 : c = Patterns.workingDays 8 := h.1
  have h2 : c = Patterns.workingDays 5 := h.2
  rw [h1] at h2
  exact absurd h2 (by decide)

/-- One document has one moment of service: the expiry of eight working days, or of five. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, by decide⟩, by simp [cantonal, witness]⟩,
      Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩, clash _ _⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The wider reading of part VII: the same under cantonal regulations. -/
theorem conflict_any_regulation : GenuineConflict cantonal (federalFor bindsAll) :=
  ⟨{ witness with regulation := .cantonal },
    ⟨⟨⟨rfl, rfl, by decide⟩, by simp [cantonal, witness]⟩,
      Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩, clash _ _⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: were part VII for federal inspectors only, nothing would collide. -/
theorem no_collision_if_federal_only (s : Situation) : ¬ Collide cantonal (federalFor bindsFederal) s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.inspector = .cantonal := ha.1.1
  have h2 : s.inspector = .federal := hb.1.1
  rw [h1] at h2
  cases h2

/-- Control: a misdemeanour order is outside čl. 170c, so nothing collides there. -/
theorem no_collision_misdemeanour (s : Situation) (h : s.misdemeanourDocument = true) : ¬ Collide cantonal federal s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih1504CrossCheck

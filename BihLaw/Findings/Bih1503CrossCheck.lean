import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1503, cross-check (MH-1416)

Second formalization, written without reading `BihLaw.Findings.Bih1503` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1416 and the texts in `corpus/`.

**The texts.**

* Canton, čl. 129 st. 2: "Primjedbe se stavljaju istovremeno sa sačinjavanjem zapisnika, ili u slučaju iz članka 128. ovog
  Zakona u roku od tri dana od dana prijema zapisnika."; st. 5: "Ako ovlaštena osoba ne stavi primjedbe na zapisnik u roku iz
  stavka (2) ovog članka, niti da pismenu izjavu da nema primjedbi, smatra se da nema primjedbi na zapisnik, a županijski
  inspektor tu činjenicu konstatira u zapisniku." Čl. 128 st. 2: a more complex record may be finished in the office.
* Canton, čl. 116 st. 2: the responsible person who was absent "se ima pravo izjasniti na njega u roku tri dana".
* FBiH, čl. 112 st. 2: "… a u slučaju iz člana 110. st. 2) i 3) ovog zakona u roku pet dana od dana prijema zapisnika."; čl. 114
  st. 2 and 3: "Inspektor će razmotriti primjedbe …", which are weighed and reasoned in the administrative act.
* FBiH, čl. 103 st. 2: the absent responsible person "se ima pravo izjasniti na njega u roku pet dana".

**The reference to čl. 110 st. 2 and 3.** As printed, st. 2 is about who draws up the record, and separate records of inspectors
of several areas; st. 3 is about its contents. Čl. 111 st. 2 and 3 (record finished in the office, copy handed over) would fit
better, and are what canton čl. 128 st. 2 and 3 say. `remarksLater` takes the narrowest: the record is one of several drawn by
inspectors of different areas **and** was finished in the office. The witness is thus a case on every reading. The absent
person's period (`absent_person_conflict`) does not depend on the reference.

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

**Readings.** Remarks 'smatra se da nema' are not weighed: the inspector records that there are none. Remarks in time must be
weighed. One inspector deciding one case cannot do both with the same remarks.
-/

namespace BihLaw.Findings.Bih1503CrossCheck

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

/-- Remarks on an inspection record. -/
structure Situation where
  inspector : Level
  regulation : Regulation
  /-- finished in the official premises (canton čl. 128 st. 2; FBiH čl. 111 st. 2) -/
  finishedInOffice : Bool
  /-- inspectors of several areas each drew up a record (canton čl. 127 st. 2; FBiH čl. 110 st. 2) -/
  severalAreas : Bool
  /-- the responsible person was absent and got the record from an employee (canton čl. 116 st. 2; FBiH čl. 103 st. 2) -/
  responsibleAbsent : Bool
  /-- the authorised person stated in writing that there are no remarks -/
  statedNone : Bool
  /-- calendar days from receipt of the record to the remarks -/
  day : Nat
  deriving Repr, DecidableEq

/-- How the inspector treats the remarks. -/
inductive Treatment where
  | recordedAsNone
  | considered
  deriving Repr, DecidableEq

/-- Canton čl. 129 st. 2 and 5: the record was finished later and the remarks came after the third day. -/
def cantonal : Norm Situation Treatment where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o inspekcijama Županije Zapadnohercegovačke"
      gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article := "čl. 129 st. 2 i 5" }
  enacted := 20090326
  scope s := s.inspector = .cantonal ∧ s.finishedInOffice = true ∧ s.statedNone = false ∧ 3 < s.day
  deontic := .duty fun _ c => c = .recordedAsNone

/-- The case in which FBiH čl. 112 st. 2 gives five days, read narrowly. -/
def remarksLater (s : Situation) : Prop := s.severalAreas = true ∧ s.finishedInOffice = true

/-- FBiH čl. 112 st. 2 with čl. 114 st. 2: remarks within five days are considered. `b`: whom part VII binds. -/
def federalFor (b : Level → Regulation → Prop) : Norm Situation Treatment where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o inspekcijama Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article := "čl. 112 st. 2; čl. 114 st. 2" }
  enacted := 20140911
  scope s := b s.inspector s.regulation ∧ remarksLater s ∧ s.statedNone = false ∧ s.day ≤ 5
  deontic := .duty fun _ c => c = .considered

def federal : Norm Situation Treatment := federalFor binds

/-- Cantonal inspectors of two areas oversee federal laws, finish their records in the office, and the supervised person, whose
responsible person was absent, sends remarks on the fourth day. -/
def witness : Situation := ⟨.cantonal, .federalOrState, true, true, true, false, 4⟩

theorem clash (b : Level → Regulation → Prop) (s : Situation) :
    Deontic.Clash cantonal.deontic (federalFor b).deontic s := by
  intro c h
  have h1 : c = Treatment.recordedAsNone := h.1
  have h2 : c = Treatment.considered := h.2
  rw [h1] at h2
  cases h2

/-- The fourth day is after the canton's three and within the Federation's five; both articles speak of the same remarks. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, ⟨rfl, rfl⟩, rfl, by decide⟩, clash _ _⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The wider reading of part VII: the same under cantonal regulations. -/
theorem conflict_any_regulation : GenuineConflict cantonal (federalFor bindsAll) :=
  ⟨{ witness with regulation := .cantonal },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨trivial, ⟨rfl, rfl⟩, rfl, by decide⟩, clash _ _⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: were part VII for federal inspectors only, nothing would collide. -/
theorem no_collision_if_federal_only (s : Situation) : ¬ Collide cantonal (federalFor bindsFederal) s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.inspector = .cantonal := ha.1.1
  have h2 : s.inspector = .federal := hb.1.1
  rw [h1] at h2
  cases h2

/-- Control: only the fourth and fifth day collide. -/
theorem collision_days (s : Situation) (h : Collide cantonal federal s) : s.day = 4 ∨ s.day = 5 := by
  have h1 : 3 < s.day := h.1.1.2.2.2
  have h2 : s.day ≤ 5 := h.2.1.1.2.2.2
  omega

/-! ## The absent responsible person's period -/

/-- Canton čl. 116 st. 2: the period, in days, to respond to the record. -/
def cantonalAbsent : Norm Situation Nat where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o inspekcijama Županije Zapadnohercegovačke"
      gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article := "čl. 116 st. 2" }
  enacted := 20250611
  scope s := s.inspector = .cantonal ∧ s.responsibleAbsent = true
  deontic := .duty fun _ c => c = 3

/-- FBiH čl. 103 st. 2: the same period. -/
def federalAbsent : Norm Situation Nat where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o inspekcijama Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article := "čl. 103 st. 2" }
  enacted := 20140911
  scope s := binds s.inspector s.regulation ∧ s.responsibleAbsent = true
  deontic := .duty fun _ c => c = 5

/-- The same right of the same person, three days against five, without the doubtful reference to čl. 110. -/
theorem absent_person_conflict : GenuineConflict cantonalAbsent federalAbsent :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩, by
      intro c h
      have h1 : c = 3 := h.1
      have h2 : c = 5 := h.2
      omega⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1503CrossCheck

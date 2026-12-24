import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1150, cross-check (MH-1234)

Second formalization, written without reading `BihLaw.Findings.Bih1150` or the finding's explanation
(docs/method/cross-check.md), from the claim in MH-1234 and the acts in `corpus/`.

**The situation.** A person asks a higher education institution of the Hercegovačko-neretvanski kanton to recognise
('nostrifikacija' or 'ekvivalencija') a foreign higher education document. **The conduct** is the number of days from
the day of the proper request to the day the decision is made and served.

* Canton, Zakon o nostrifikaciji i ekvivalenciji inozemnih obrazovnih isprava čl. 15 st. 1: "Visokoškolska ustanova dužna
  je nostrifikaciju, odnosno ekvivalenciju okončati u roku od šezdeset (60) dana od dana podnošenja zahtjeva."; st. 2:
  "U osobito složenim postupcima visokoškolska ustanova dužna je nostrifikaciju, odnosno ekvivalenciju okončati u roku
  od devedeset (90) dana od dana podnošenja zahtjeva." Against st. 1, st. 2 lengthens the time: it *allows* the
  institution to finish on any day up to the ninetieth. As two upper limits the texts would not clash
  (`no_clash_as_limits`): the conflict is that what st. 2 allows is unlawful under the federal law.
* FBiH, Zakon o upravnom postupku čl. 216 st. 2: "U ostalim slučajevima kad se postupak pokreće povodom zahtjeva stranke …
  nadležni organ je dužan donijeti rješenje i dostaviti ga stranci najkasnije u roku od 60 dana, ako posebnim propisom
  nije određen kraći rok."

**Why the federal rule governs.** Institutions with public powers that decide administrative matters act under it (čl. 1
st. 3), and the cantonal law applies it itself (čl. 14). It gives way only to a *shorter* time in a special regulation
(čl. 216 st. 2), and to a special *federal* law (čl. 2); cantonal rules of procedure must conform to it (čl. 1 st. 2).
The words "ako ovim Zakonom nije drugačije određeno" of the cantonal čl. 14 cannot bind the federal law.

**Still in force.** The canton's later Zakon o visokom obrazovanju (4/12) čl. 37 has institutions recognise foreign
documents "u skladu sa važećim propisima", sets no time, and repeals only the two old university laws (čl. 139).

**Conditions.** "osobito složeni postupci" is an open term the institution determines (`complex`), a hypothesis of the
theorem. A case so complex is not one of immediate decision (čl. 216 st. 1, 30 days, or st. 4, 15 days).
-/

namespace BihLaw.Findings.Bih1150CrossCheck

open BihLaw

/-- A request for recognition. -/
structure Situation where
  /-- "državljana Bosne i Hercegovine kojima je prebivalište na području Županije", or a foreigner with a legal interest
  there (čl. 5) -/
  entitledApplicant : Bool
  /-- a document on higher education, from abroad, recognised by a higher education institution (čl. 6 st. 2), not by
  the Ministry (čl. 6 st. 1) -/
  higherEducationDocument : Bool
  decidedByInstitution : Bool
  /-- the procedure starts on the party's request, which is proper ('uredan') -/
  properRequest : Bool
  /-- a special examination procedure is needed, so čl. 216 st. 1 and 4 do not govern ("u ostalim slučajevima") -/
  examinationNeeded : Bool

/-- Days from the request to the decision made and served. -/
abbrev Days := Nat

def zn : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o nostrifikaciji i ekvivalenciji inozemnih obrazovnih isprava",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/05", article := "čl. 15 st. 2" }

def zup : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 216 st. 2" }

/-- "U osobito složenim postupcima" -/
def complex : OpenTerm Situation :=
  { term := "U osobito složenim postupcima", source := zn
    decidedBy := "the higher education institution conducting the recognition"
    why := "the law gives no criterion for when a procedure is especially complex" }

/-- čl. 15 st. 2: in an especially complex procedure the institution may finish up to the 90th day. -/
def upToNinety : Norm Situation Days :=
  { source := zn
    scope := fun s => s.entitledApplicant = true ∧ s.higherEducationDocument = true ∧ s.decidedByInstitution = true ∧
      s.properRequest = true ∧ complex.Holds s
    deontic := .permission fun _ d => d ≤ 90 }

/-- čl. 216 st. 2 with čl. 1 st. 3: decide and serve within 60 days. The reservation for a shorter time is no reservation
for čl. 15 st. 2, which sets a longer one. -/
def withinSixty : Norm Situation Days :=
  { source := zup
    scope := fun s => s.decidedByInstitution = true ∧ s.properRequest = true ∧ s.examinationNeeded = true
    deontic := .duty fun _ d => d ≤ 60 }

/-- A citizen living in the canton asks a faculty in Mostar to recognise a foreign degree; the faculty has to compare the
curricula (čl. 10) and finds the procedure especially complex. -/
def witness : Situation :=
  { entitledApplicant := true, higherEducationDocument := true, decidedByInstitution := true, properRequest := true,
    examinationNeeded := true }

/-- If the institution determines the procedure to be especially complex, the cantonal law allows a decision on, say, the
85th day, which the federal law forbids. -/
theorem conflict (h : Determined [complex] witness) : GenuineConflict upToNinety withinSixty := by
  refine ⟨witness, ⟨?_, ?_, 85, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, h complex (List.mem_singleton.2 rfl)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩
  · show (85 : Nat) ≤ 90
    decide
  · show ¬ (85 : Nat) ≤ 60
    decide
  · exact unsettled_of_order_ne (by simp [upToNinety, withinSixty, zn, zup]) (fun h => h) (fun h => h)

/-- Read as two upper limits only, the provisions can both be met: a decision within 60 days honours both. -/
theorem no_clash_as_limits (s : Situation) :
    ¬ Deontic.Clash (.duty fun (_ : Situation) (d : Days) => d ≤ 90) withinSixty.deontic s :=
  fun h => h (0 : Nat) ⟨Nat.zero_le _, Nat.zero_le _⟩

end BihLaw.Findings.Bih1150CrossCheck

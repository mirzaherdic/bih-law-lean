import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1684 (rejected): trailer towed contrary to čl. 81, 50–250 KM (čl. 236 st. 1 tač. 12) vs 30 KM (čl. 239 st. 1 tač. 17)

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini (Službeni glasnik BiH 6/06 to 35/26, the Parliamentary Assembly's
unofficial consolidation of July 2026). Formalized in MH-1248.

Čl. 236 st. 1 tač. 12: 'vozač motornog vozila koji prilikom vuče priključnog vozila postupi protivno odredbama člana 81.;' (50 to 250 KM).
Čl. 239 st. 1 tač. 17: 'vozač motornog vozila koji svojim vozilom vuče drugo vozilo protivno odredbama člana 81. i člana 82.;' (30 KM).

**Why the finding is rejected.** Both points punish the breach of čl. 81, so there is one misdemeanour. Two readings of 'drugo vozilo':
* Any other vehicle. A trailer is a vehicle (čl. 9 tač. 52: 'priključno vozilo je vozilo namijenjeno da bude vučeno …'), and where the act means
  a motor vehicle it says 'drugo motorno vozilo' (čl. 81 st. 4, 82 st. 1, 236 tač. 17, 238 tač. 16). The points collide (`collide`), but each
  case of čl. 236 tač. 12 is a case of čl. 239 tač. 17, which also covers the towing of a broken-down car (čl. 81 st. 3, čl. 82). So čl. 236 is
  strictly narrower, *lex specialis*: 50 to 250 KM (`settled`).
* Only a vehicle that is no trailer. Then the points never meet (`no_collision_if_not_trailer`).
'Člana 81. i člana 82.' lists two articles, either of which may be broken: 48/10 added 'i člana 82.' to a point that until then named čl. 81
alone, and in the same words to čl. 233 st. 1 tač. 2, on trailers. Read as asking for a breach of both, the point would leave trailers out,
since čl. 82 is about towing motor vehicles and two-wheelers; that is the second case again.
The base amounts are for offences without an accident (čl. 236 st. 2, also without direct danger; čl. 239 st. 2).
-/

namespace BihLaw.Findings.Bih1684

open BihLaw

/-- A driver of a motor vehicle who tows. -/
structure Case where
  /-- What is towed is a trailer ('priključno vozilo'); otherwise another vehicle, such as a broken-down car. -/
  trailer : Bool
  contrary81 : Bool
  contrary82 : Bool
  /-- The offence put another participant in direct danger. -/
  danger : Bool
  /-- The offence caused a traffic accident. -/
  accident : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26", article }

/-- Čl. 236 st. 1 tač. 12 (quoted above). Conditions encoded: a trailer towed contrary to čl. 81, no danger, no accident. Allowed: 50 to 250 KM. -/
def trailerFine : Norm Case Nat :=
  { source := src "čl. 236 st. 1 tač. 12"
    scope := fun s => s.trailer = true ∧ s.contrary81 = true ∧ s.danger = false ∧ s.accident = false
    deontic := .permission fun _ c => 50 ≤ c ∧ c ≤ 250 }

/-- Čl. 239 st. 1 tač. 17 (quoted above). Conditions encoded: any other vehicle towed contrary to čl. 81 or čl. 82, no accident. Compliant: 30 KM. -/
def towingFine : Norm Case Nat :=
  { source := src "čl. 239 st. 1 tač. 17"
    scope := fun s => (s.contrary81 = true ∨ s.contrary82 = true) ∧ s.accident = false
    deontic := .duty fun _ c => c = 30 }

/-- A lorry with two trailers on a motorway (čl. 81 st. 1 allows one there). -/
def lorry : Case := { trailer := true, contrary81 := true, contrary82 := false, danger := false, accident := false }

/-- A car towing a broken-down car along a reserved road (čl. 81 st. 3): čl. 239 only. -/
def brokenDown : Case := { lorry with trailer := false }

theorem collide : Collide trailerFine towingFine lorry :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
    100, ⟨by decide, by decide⟩, fun h => absurd h (by decide)⟩

theorem more_specific : MoreSpecific trailerFine towingFine :=
  ⟨fun _ h => ⟨Or.inl h.2.1, h.2.2.2⟩, brokenDown, ⟨Or.inl rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩

/-- The rule on trailers prevails: 50 to 250 KM. -/
theorem settled : Settled trailerFine towingFine :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict trailerFine towingFine :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- Čl. 239 st. 1 tač. 17 on the other reading: 'drugo vozilo' is no trailer. -/
def towingFineOther : Norm Case Nat :=
  { towingFine with scope := fun s => s.trailer = false ∧ towingFine.scope s }

/-- On that reading the points never meet. -/
theorem no_collision_if_not_trailer (s : Case) : ¬ Collide trailerFine towingFineOther s :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.1.symm.trans hb.1.1)

end BihLaw.Findings.Bih1684

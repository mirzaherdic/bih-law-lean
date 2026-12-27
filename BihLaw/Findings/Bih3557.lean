import BihLaw.Findings.Bih3556

/-!
# BIH-3557 (rejected): a representative who is not an attorney in civil proceedings before the Court of BiH, allowed (Zakon o parničnom postupku pred Sudom BiH čl. 241 st. 1) or barred without leave (Zakon o Sudu BiH čl. 6 st. 1, 2)

Formalized in MH-2438. The civil procedure law is special and later: settled for it.

**Dates.** Čl. 6 st. 1 and 2 (first sentence) are čl. 12 st. 1 and 2 of 29/00 and 16/02, in nearly the same words; 16/02 (11. 7. 2002) entered into force on 19. 7. 2002. The
amending laws did not touch them; 61/04, čl. 2, only added the present st. 5, on attorneys before Sections I and II. Čl. 241 st. 1 is of 36/04, in force
11. 8. 2004; 58/13 later set the degrees of kinship.

Modelling choices.
* The Court's leave (čl. 6 st. 2) is an exception of čl. 6 st. 1.
* Čl. 241a (a law graduate with the bar exam for legal entities above 50.000 KM) and čl. 241b (an attorney for the revision) are exceptions of čl. 241 st. 1.
* Čl. 6 st. 3 (Rules of Procedure on the work of representatives) is not compared; the Rules are not in the corpus.
-/

namespace BihLaw.Findings.Bih3557

open BihLaw
open BihLaw.Findings.Bih3555 (courtLaw settled_of_later)
open BihLaw.Findings.Bih3556 (civilProcedureLaw)

/-- The representative. -/
inductive Representative where
  /-- An attorney or a law firm: entered in a recognised register of attorneys. -/
  | attorney
  | legalAidEmployee
  /-- An employee of the legal entity that is the party. -/
  | employeeOfParty
  | spouseOrPartner
  /-- A relative within the degrees of čl. 241 st. 1. -/
  | nearRelative
  | anyoneElse
  deriving DecidableEq, Repr

structure Case where
  /-- A property dispute under the civil procedure law (its čl. 1). -/
  civil : Bool
  representative : Representative
  /-- Leave of the Court in this case (čl. 6 st. 2). -/
  leave : Bool
  /-- Proceedings on the revision (čl. 241b). -/
  revision : Bool
  /-- A legal entity's claim above 50.000 KM and a representative without the bar exam (čl. 241a). -/
  barExamMissing : Bool
  deriving DecidableEq, Repr

inductive Act where
  | appear
  | stayAway
  deriving DecidableEq, Repr

/-- Čl. 241 st. 1: 'Punomoćnik može biti advokat, advokatsko društvo ili zaposlenik službe za besplatnu pravnu pomoć, kao i, za pravna lica, zaposlenik tog
pravnog lica, a za fizička lica bračni, odnosno vanbračni drug stranke ili srodnik stranke …'. -/
def mayRepresent : Norm Case Act :=
  { source := civilProcedureLaw "čl. 241 st. 1"
    enacted := 20040811
    scope := fun s => s.civil = true ∧ s.representative ≠ .anyoneElse
    exceptions := [
      { source := civilProcedureLaw "čl. 241a", holds := fun s => s.barExamMissing = true },
      { source := civilProcedureLaw "čl. 241b", holds := fun s => s.revision = true ∧ s.representative ≠ .attorney }]
    deontic := .permission fun _ a => a = .appear }

/-- Čl. 6 st. 1: 'Da bi se opunomoćenik pojavio, odnosno postupao pred Sudom, mora biti upisan u imenik advokata nadležnog organa u Bosni i Hercegovini
priznatog od Suda.' St. 2: 'Sud može u svakom pojedinačnom slučaju posebno dozvoliti postupanje pred Sudom opunomoćeniku koji ne ispunjava uslove'. -/
def mustBeAttorney : Norm Case Act :=
  { source := courtLaw "čl. 6 st. 1"
    enacted := 20020719
    scope := fun _ => True
    exceptions := [{ source := courtLaw "čl. 6 st. 2", holds := fun s => s.leave = true }]
    deontic := .duty fun s a => a = .appear → s.representative = .attorney }

/-- A claimant's spouse at first instance, without leave. -/
def spouse : Case := { civil := true, representative := .spouseOrPartner, leave := false, revision := false, barExamMissing := false }

theorem collide : Collide mayRepresent mustBeAttorney spouse := by
  refine ⟨⟨⟨rfl, by decide⟩, fun e he hs => ?_⟩, ⟨trivial, fun e he hs => ?_⟩, .appear, rfl, fun h => absurd (h rfl) (by decide)⟩
  · simp only [mayRepresent, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with he | he
    · subst he; exact absurd hs (by decide)
    · subst he; exact absurd hs.1 (by decide)
  · simp only [mustBeAttorney, List.mem_singleton] at he
    subst he
    exact absurd hs (by decide)

/-- The civil procedure law is also the special one. -/
theorem special : MoreSpecific mayRepresent mustBeAttorney :=
  ⟨fun _ _ => trivial, { spouse with civil := false }, trivial, fun h => Bool.noConfusion h.1⟩

theorem settled : Settled mayRepresent mustBeAttorney :=
  settled_of_later rfl rfl ⟨rfl, rfl, by decide, by decide, by decide⟩
    (fun h => Bool.noConfusion (h.1 { spouse with civil := false } trivial).1) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict mayRepresent mustBeAttorney :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

end BihLaw.Findings.Bih3557

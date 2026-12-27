import BihLaw.Findings.Bih3555

/-!
# BIH-3556 (rejected): request to reopen a property dispute finally decided by the Court of BiH, for a judge of the Appellate Division (Zakon o parničnom postupku pred Sudom BiH čl. 18 st. 4) or outside the appellate jurisdiction (Zakon o Sudu BiH čl. 8 st. 2 tač. d, čl. 9 st. 1 tač. c)

Formalized in MH-2438. The civil procedure law is later than both provisions of the law on the Court: settled for it.

**Dates.**
* Čl. 8 st. 2 tač. d is čl. 14 st. 2 tač. d of the numbering before the consolidated text 49/09, with the same content in 29/00 and 16/02 (published 11. 7. 2002, in force
  on the eighth day, čl. 67: 19. 7. 2002). No amending law touched it (3/03 and 42/03, čl. 3, add words to tač. c).
* Čl. 9 st. 1 tač. c is the old čl. 15 st. 1 tač. c: 3/03, čl. 4, in force 1. 2. 2003; adopted by 42/03 with the same day. 61/04 left čl. 15 alone.
* Zakon o parničnom postupku: 36/04 of 3. 8. 2004, in force 11. 8. 2004 (čl. 369). Its čl. 18 st. 4 and čl. 225 are of that law (84/07 changed st. 1 and deleted st. 5).

Modelling choices.
* Čl. 7 to 9 are read as dividing the cases among the divisions. Read as the jurisdiction of the Court as a whole, they leave the division open and nothing collides, so
  the rejection holds either way.
* Čl. 225 adds that the judge took no part in the appeal decision; that changes nothing here.
-/

namespace BihLaw.Findings.Bih3556

open BihLaw
open BihLaw.Findings.Bih3555 (courtLaw settled_of_later)

def civilProcedureLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o parničnom postupku pred Sudom Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 36/04, 84/07, 58/13, 94/16, 34/21", article }

/-- The dispute, finally decided by the Court, whose reopening is asked for. -/
inductive Dispute where
  /-- Property dispute between the state, the entities, the District or institutions of BiH (law on the Court čl. 8 st. 2 tač. b; ZPP čl. 1 st. 1). -/
  | propertyBetweenPublicBodies
  /-- Another property dispute before the Court (ZPP čl. 1 st. 2, 3). -/
  | otherProperty
  /-- Administrative dispute (law on the Court čl. 8 st. 1, st. 2 tač. a). -/
  | administrative
  deriving DecidableEq, Repr

inductive Decider where
  /-- 'sudija Apelacionog odjeljenja Suda, kao sudija pojedinac'. -/
  | appellateJudge
  | administrativeDivision
  deriving DecidableEq, Repr

/-- ZPP čl. 18 st. 4: 'U postupku po prijedlogu za ponavljanje postupka odlučuje sudija Apelacionog odjeljenja Suda, kao sudija pojedinac.' Scope: the property
disputes of čl. 1. -/
def appellateJudge : Norm Dispute Decider :=
  { source := civilProcedureLaw "čl. 18 st. 4"
    enacted := 20040811
    scope := fun s => s ≠ .administrative
    deontic := .duty fun _ d => d = .appellateJudge }

/-- Čl. 8 st. 2 tač. d ('Upravna nadležnost'): 'odlučuje o ponavljanju postupka u sporovima iz stava (1) i stava (2) tač. a) i b).' -/
def administrativeJurisdiction : Norm Dispute Decider :=
  { source := courtLaw "čl. 8 st. 2 tač. d"
    enacted := 20020719
    scope := fun s => s ≠ .otherProperty
    deontic := .duty fun _ d => d = .administrativeDivision }

/-- Čl. 9 st. 1 tač. c ('Apelaciona nadležnost'): 'vanrednim pravnim lijekovima protiv pravosnažnih odluka koje su donijela odjeljenja Suda, osim zahtjeva za
ponavljanje postupka.' Read as: no request for reopening goes to the Appellate Division. -/
def notAppellate : Norm Dispute Decider :=
  { source := courtLaw "čl. 9 st. 1 tač. c"
    enacted := 20030201
    scope := fun _ => True
    deontic := .duty fun _ d => d ≠ .appellateJudge }

theorem collide : Collide appellateJudge administrativeJurisdiction .propertyBetweenPublicBodies ∧
    Collide appellateJudge notAppellate .propertyBetweenPublicBodies :=
  ⟨⟨Norm.applies_of_no_exceptions rfl (by simp [appellateJudge]), Norm.applies_of_no_exceptions rfl (by simp [administrativeJurisdiction]), fun _ ⟨h, h'⟩ => absurd (h.symm.trans h') (by decide)⟩,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [appellateJudge]), Norm.applies_of_no_exceptions rfl trivial, fun _ ⟨h, h'⟩ => h' h⟩⟩

/-- The scopes of čl. 18 st. 4 and čl. 8 st. 2 tač. d cross; the later law prevails. -/
theorem settled : Settled appellateJudge administrativeJurisdiction :=
  settled_of_later rfl rfl ⟨rfl, rfl, by decide, by decide, by decide⟩
    (fun h => by simpa [appellateJudge, administrativeJurisdiction] using h.1 .administrative) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Against čl. 9 st. 1 tač. c the civil procedure law is later and special. -/
theorem settled_appellate : Settled appellateJudge notAppellate :=
  settled_of_later rfl rfl ⟨rfl, rfl, by decide, by decide, by decide⟩
    (fun h => by simpa [appellateJudge] using h.1 .administrative trivial) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict appellateJudge administrativeJurisdiction :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

theorem not_genuine_appellate : ¬ GenuineConflict appellateJudge notAppellate :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_appellate) h

end BihLaw.Findings.Bih3556

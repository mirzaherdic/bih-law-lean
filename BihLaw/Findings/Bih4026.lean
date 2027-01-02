import BihLaw.Patterns.Numeric

/-!
# BIH-4026 (rejected): free legal aid by poor means in Unsko-sanski kanton, and refusal of everyone outside čl. 13

Zakon o pružanju besplatne pravne pomoći (Službeni glasnik Unsko-sanskog kantona 22/12, 3/16, 7/24):

* Čl. 13 st. 1: 'Pravo na besplatnu pravnu pomoć na osnovu statusa ostvaruje: …' (a list of groups).
* Čl. 14 st. 1, under its own heading '(Ostvarivanje besplatne pravne pomoći po osnovu lošeg imovinskog stanja)': 'Pravo na besplatnu pravnu pomoć ostvaruje lice lošeg imovinskog
  stanja kada to utvrdi nadležni organ.'
* Čl. 16 st. 1: 'Besplatnu pravnu pomoć podnosiocu zahtjeva neće se pružiti ili će biti uskraćena: a) ako nisu ispunjeni kriteriji iz člana 13. ovog zakona b) ako se radi o
  neopravdanom vođenju postupka, c) ako se radi o zloupotrebi prava na besplatnu pravnu pomoć.' St. 2: the same for violent or insulting conduct towards the staff.
* Čl. 8 lists proceedings to which the right 'ne odnosi se'.

**Čl. 14 st. 1 is the special ground and prevails** (`settled`). A person with a status of čl. 13 has the right already, so čl. 14 adds something only for those without one, and each of them
is a case of čl. 16 st. 1 a). If that item shut them out too, čl. 14 would never give anyone aid (`never_usable_otherwise`). Read as the ground beside čl. 13, both keep a use: whoever has neither
a status nor poor means is still refused (`refusal_keeps_a_use`). The act also speaks of 'kriterija iz ovog zakona' (čl. 16 st. 6) and has an applicant's means checked (čl. 17, 18).
This is an inference: no clause says so, and the missing 'i 14.' is very probably a slip. Reading 'kriteriji iz člana 13.' as those of čl. 13 or 14 gives the same result
(`not_genuine_if_either`). `conflict_if_side_by_side` proves the reading not taken.
-/

namespace BihLaw.Findings.Bih4026

open BihLaw BihLaw.Patterns

/-- An application for free legal aid. -/
structure Application where
  /-- The applicant belongs to a group of čl. 13 st. 1. -/
  status : Bool
  /-- The Institute has found the applicant to be of poor means (čl. 14 st. 2 to 4). -/
  poorMeans : Bool
  /-- The proceedings are among those of čl. 8. -/
  excludedProceedings : Bool
  /-- Unjustified proceedings, abuse of the right, or violent or insulting conduct (čl. 16 st. 1 b and c, st. 2). -/
  otherRefusalGround : Bool
  deriving DecidableEq, Repr

inductive Outcome where
  | grants
  | refuses
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći"
    gazette := "Službeni glasnik Unsko-sanskog kantona 22/12, 3/16, 7/24", article := article }

/-- The written limits of the right: čl. 8, and čl. 16 st. 1 b), c) and st. 2. -/
def limits : List (Exception Application) :=
  [ { source := law "čl. 8", holds := fun s => s.excludedProceedings = true },
    { source := law "čl. 16 st. 1 tač. b, c, st. 2", holds := fun s => s.otherRefusalGround = true } ]

/-- Čl. 14 st. 1 (quoted above), where it adds to čl. 13: poor means found, no status. The Institute has to grant the aid. -/
def byMeans : Norm Application Outcome :=
  { source := law "čl. 14 st. 1"
    scope := fun s => s.poorMeans = true ∧ s.status = false
    exceptions := limits
    deontic := .duty fun _ c => c = .grants }

/-- Čl. 16 st. 1 a) by its words: no criterion of čl. 13 is met. The aid is refused. -/
def refusal : Norm Application Outcome :=
  { source := law "čl. 16 st. 1 tač. a"
    scope := fun s => s.status = false
    deontic := .duty fun _ c => c = .refuses }

/-- An unemployed person without income or property, in none of the groups of čl. 13, in a civil case over unpaid wages. -/
def unemployed : Application := { status := false, poorMeans := true, excludedProceedings := false, otherRefusalGround := false }

theorem narrower : MoreSpecific byMeans refusal :=
  ⟨fun _ h => h.2, { unemployed with poorMeans := false }, rfl, by simp [byMeans]⟩

/-- **The right by poor means prevails**: one act, the narrower rule, no clause the other way. -/
theorem settled : Settled byMeans refusal :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-4026 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict byMeans refusal :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The ground of the reading: wherever čl. 14 adds something, čl. 16 st. 1 a) taken alone would refuse the aid. -/
theorem never_usable_otherwise (s : Application) (h : byMeans.applies s) : Collide byMeans refusal s :=
  ⟨h, Norm.applies_of_no_exceptions rfl h.1.2, fun _ ⟨h1, h2⟩ => Outcome.noConfusion (h1.symm.trans h2)⟩

/-- With the poor left out, čl. 16 st. 1 a) still refuses whoever has neither a status nor poor means. -/
theorem refusal_keeps_a_use : ∃ s, refusal.applies s ∧ ¬ byMeans.applies s :=
  ⟨{ unemployed with poorMeans := false }, Norm.applies_of_no_exceptions rfl rfl, fun h => absurd h.1.1 (by simp [unemployed])⟩

/-- Čl. 14 st. 1 for everyone of poor means, also those with a status. -/
def byMeansAnyone : Norm Application Outcome := { byMeans with scope := fun s => s.poorMeans = true }

/-- Čl. 16 st. 1 a) read as 'the criteria of čl. 13 or 14'. -/
def refusalIfNeither : Norm Application Outcome :=
  { refusal with scope := fun s => s.status = false ∧ s.poorMeans = false }

/-- Control: read so, the two never meet in one situation. -/
theorem not_genuine_if_either : ¬ GenuineConflict byMeansAnyone refusalIfNeither := by
  rintro ⟨s, ⟨h1, h2, _⟩, _⟩
  exact Bool.noConfusion (h1.1.symm.trans h2.1.2)

/-- Control, the reading not taken: two rules side by side, whose conditions cross (a poor person with a status; a person with neither). -/
theorem conflict_if_side_by_side : GenuineConflict byMeansAnyone refusal :=
  genuine_of_one_act (s := unemployed)
    ⟨⟨rfl, by simp [byMeansAnyone, byMeans, limits, unemployed]⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨h1, h2⟩ => Outcome.noConfusion (h1.symm.trans h2)⟩ rfl
    (t₁ := { unemployed with status := true }) (t₂ := { unemployed with poorMeans := false })
    rfl (by simp [refusal]) rfl (by simp [byMeansAnyone])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4026

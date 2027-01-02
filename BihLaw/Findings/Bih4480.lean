import BihLaw.Defeasible

/-!
# BIH-4480: supplement for a younger child after the third child came of age and moved out, Zapadnohercegovački kanton

Law ("FL"): Zakon o zaštiti obitelji s djecom, 22/22, 14/23, 2/25. Instruction ("N"): Naputak o postupku ostvarivanja prava iz Zakona o zaštiti
obitelji s djecom, 24/22, 16/23.

* FL čl. 20 st. 1 tač. c: the right ends 'ako dijete ili netko od članova obitelji napusti zajedničko kućanstvo, osim iznimke iz članka 17. stavak (2)
  ili (3) ovoga Zakona'. Čl. 17 st. 2: 'na daljnje korištenje prava neće utjecati ukoliko je prvo ili drugo dijete napustilo zajedničko kućanstvo
  uslijed stjecanja punoljetstva, zaključenja braka ili drugih opravdanih okolnosti.' St. 3: on divorce only the household of the parent with custody counts.
* N čl. 8 st. 1 tač. c: the same ground, 'osim iznimki iz članka 5. stavak (3) ili (4), odnosno članka 6. stavak (3) ili (4) ovoga Naputka'. Čl. 6 st. 3:
  'korisnik prava nije dužan dostaviti dokaz o zajedničkom kućanstvu za dijete koje je napustilo zajedničko kućanstvo uslijed stjecanja punoljetstva,
  zaključenja braka ili drugih opravdanih okolnosti, već je dužan pružiti dokaz o predmetnim okolnostima.'

**Does N čl. 6 st. 3 stay within the law's exception?** On its words no: it speaks of any child, while N čl. 5 st. 4, on the first request, and FL čl. 17
st. 2 say 'prvo ili drugo dijete'. It is a rule on proof, but N čl. 8 st. 1 c makes it an exception from the end of the right, and where the September
papers are in order N čl. 21 st. 3 has payment go on. That reading is taken. Cut down to the first and second child, as a rule that executes the law,
it collides with nothing (`apart_if_instruction_narrow`).

**Does the law mean every member?** FL čl. 20 st. 1 c says 'netko od članova obitelji', and a grown child in the household is a member (čl. 7). That reading is
taken. But čl. 17 st. 1 a, whose exceptions it names, asks only that the first, the second and the supported child live with the parents; if the
ground reached only these persons, the third child's leaving would end nothing (`apart_if_law_narrow`). No words decide either question for certain.

The other justified circumstances ('druge opravdane okolnosti', for a body to weigh) are left out of the situation type, for both norms alike.
-/

namespace BihLaw.Findings.Bih4480

open BihLaw

/-- Who left the common household. -/
inductive Leaver where
  | firstChild
  | secondChild
  /-- An older child after the second, for whom the supplement is not paid. -/
  | laterOlderChild
  /-- The child for whom the supplement is paid (under seven). -/
  | supportedChild
  /-- The parent without custody, after a divorce (FL čl. 17 st. 3; N čl. 6 st. 4). -/
  | divorcedParent
  | otherMember
  deriving Repr, DecidableEq

/-- A family that draws the supplement, after someone left. -/
structure Family where
  leaver : Leaver
  /-- The leaver left on coming of age or on marriage. -/
  ageOrMarriage : Bool
  /-- No other ground of FL čl. 20 st. 1 (N čl. 8 st. 1) is present: the supported child is under seven, alive and not placed in care. -/
  noOtherGround : Bool
  /-- The papers of N čl. 6 st. 2 and 3 were delivered from 1 to 30 September (FL čl. 18 st. 1). -/
  papersInTime : Bool
  deriving Repr

/-- What the centre does about the right. -/
structure Outcome where
  ends : Bool
  deriving Repr

def lawSource (art : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zaštiti obitelji s djecom",
    gazette := "Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25", article := art }

def instructionSource (art : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Naputak o postupku ostvarivanja prava iz Zakona o zaštiti obitelji s djecom",
    gazette := "Narodne novine Županije Zapadnohercegovačke 24/22, 16/23", article := art }

/-- FL čl. 20 st. 1 tač. c (quoted above): any member has left. Exceptions: čl. 17 st. 2 (first or second child) and st. 3 (divorce). Compliant: the
centre ends the right (čl. 41 st. 2). -/
def lawEnds : Norm Family Outcome :=
  { source := lawSource "čl. 20 st. 1 tač. c"
    scope := fun _ => True
    exceptions :=
      [{ source := lawSource "čl. 17 st. 2", holds := fun f => (f.leaver = .firstChild ∨ f.leaver = .secondChild) ∧ f.ageOrMarriage = true },
       { source := lawSource "čl. 17 st. 3", holds := fun f => f.leaver = .divorcedParent }]
    deontic := .duty fun _ o => o.ends = true }

/-- A child of the family. -/
def IsChild : Leaver → Prop
  | .firstChild | .secondChild | .laterOlderChild | .supportedChild => True
  | _ => False

/-- N čl. 8 st. 1 tač. c with čl. 6 st. 3 and 21 st. 3 (quoted above). Conditions: a child has left on coming of age or marriage, no other ground is
present and the papers are in time. Compliant: the right does not end. -/
def instructionContinues : Norm Family Outcome :=
  { source := instructionSource "čl. 8 st. 1 tač. c, čl. 6 st. 3"
    scope := fun f => IsChild f.leaver ∧ f.ageOrMarriage = true ∧ f.noOtherGround = true ∧ f.papersInTime = true
    deontic := .duty fun _ o => o.ends = false }

def witness : Family := { leaver := .laterOlderChild, ageOrMarriage := true, noOtherGround := true, papersInTime := true }

theorem collide : Collide lawEnds instructionContinues witness := by
  refine ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl, rfl, rfl⟩, fun o ⟨h1, h2⟩ => Bool.noConfusion (h1.symm.trans h2)⟩
  intro e he
  simp only [lawEnds, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with h | h <;> subst h <;> simp [witness]

/-- The witness in words: the children are 23, 21, 18 and 5, and the supplement is paid for the youngest. The third moves out on coming of age, and the
September papers show it. FL ends the right, since a member has left who is neither the first nor the second child; N lets it go on. A bylaw against
the law it executes, and no clause makes either give way. -/
theorem conflict : GenuineConflict lawEnds instructionContinues :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails lawEnds instructionContinues witness :=
  (superior_beats_posterior (a := lawEnds) (b := instructionContinues) rfl (by decide) (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- N čl. 6 st. 3 under a reading **not** taken: only the first and the second child, as in the law and in N čl. 5 st. 4. -/
def instructionNarrow : Norm Family Outcome :=
  { instructionContinues with
    scope := fun f => (f.leaver = .firstChild ∨ f.leaver = .secondChild) ∧ f.ageOrMarriage = true ∧ f.noOtherGround = true ∧ f.papersInTime = true }

/-- Control: then every case of the instruction is an exception of the law too. -/
theorem apart_if_instruction_narrow (f : Family) : ¬ Collide lawEnds instructionNarrow f := by
  intro ⟨ha, hb, _⟩
  exact ha.2 _ (List.mem_cons_self ..) ⟨hb.1.1, hb.1.2.1⟩

/-- FL čl. 20 st. 1 tač. c under a reading **not** taken: only the persons whose common household čl. 17 st. 1 tač. a asks for. -/
def lawNarrow : Norm Family Outcome :=
  { lawEnds with scope := fun f => f.leaver ≠ .laterOlderChild ∧ f.leaver ≠ .otherMember }

/-- Control: then the third child's leaving ends nothing under the law. -/
theorem apart_if_law_narrow (f : Family) (h : f.leaver = .laterOlderChild) : ¬ Collide lawNarrow instructionContinues f :=
  fun ⟨ha, _, _⟩ => ha.1.1 h

end BihLaw.Findings.Bih4480

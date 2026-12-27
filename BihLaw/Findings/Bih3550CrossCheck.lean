import BihLaw.Defeasible

/-!
# BIH-3550, second formalization (MH-2528)

Written from the claim and the articles alone. By čl. 71 st. 1 of its Rules the Constitutional Court of BiH decides, with
each decision, on its publication in the official gazettes, and čl. 67 st. 4 speaks of decisions 'koji se ne objavljuju', which
only the parties get. By čl. VI st. 2 tač. b of the Constitution the Court 'će … svoje odluke … objavljivati'.

Čl. 71 st. 1 alone is about the gazettes, and the Constitution does not say where to publish: a decision put on the Court's
website only could satisfy both. The conflict therefore rests on čl. 67 st. 4 read with it: the Rules accept decisions that
are not published at all. `no_conflict_if_choice_of_gazette_only` shows the other reading.
-/

namespace BihLaw.Findings.Bih3550CrossCheck

/-- The Constitutional Court of BiH has made a decision of čl. 57 st. 2 of its Rules. -/
structure Situation where
  /-- A judge attached a separate opinion (čl. 43 st. 4). -/
  separateOpinion : Bool
  /-- The decision annuls a general act or ends its validity, which takes effect after publication in Službeni glasnik BiH
  (čl. 61 st. 3 and 6). -/
  endsGeneralAct : Bool
  deriving Repr, DecidableEq

/-- What the Court does with the decision. -/
structure Conduct where
  /-- Publishes it in the official gazettes. -/
  inGazettes : Bool
  /-- Publishes it in another way open to the public (website, bulletin). -/
  otherwisePublic : Bool
  deriving Repr, DecidableEq

def rulesSource : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravila Ustavnog suda Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 94/14 (prečišćeni tekst), 47/23, 41/24"
    article := "čl. 71 st. 1; čl. 67 st. 4" }

def constitutionSource : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine"
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09"
    article := "čl. VI st. 2 tač. b" }

/-- Čl. 43 st. 4: "Odluka se objavljuje u službenim glasilima i publikaciji Ustavnog suda zajedno sa izdvojenim mišljenjem."
Read as an order to publish, it leaves no choice for such a decision. -/
def separateOpinionPublished : Exception Situation :=
  { source := { rulesSource with article := "čl. 43 st. 4" }, holds := fun s => s.separateOpinion = true }

/-- Čl. 61 st. 3: "Ukinuti opći akt … prestaju važiti narednog dana od dana objavljivanja odluke Ustavnog suda u "Službenom
glasniku BiH"." (st. 6 alike): such a decision has to be published to have its effect. -/
def generalActPublished : Exception Situation :=
  { source := { rulesSource with article := "čl. 61 st. 3, 6" }, holds := fun s => s.endsGeneralAct = true }

/-- Čl. 71 st. 1: "Ustavni sud prilikom donošenja odluka odlučuje o njihovom objavljivanju u "Službenom glasniku BiH" i u
službenim glasilima entitetā i Brčko distrikta Bosne i Hercegovine."; čl. 67 st. 4: "Odluke i rješenja koji se ne objavljuju
dostavljaju se strankama na jednom od službenih jezika …". Every choice is open, also no publication at all. Čl. 1 of the Rules says that they regulate the procedure "u skladu sa Ustavom": that states
their duty to conform and names no norm that gives way, so `yields` stays empty. -/
def choosesPublication : Norm Situation Conduct :=
  { source := rulesSource
    scope := fun _ => True
    exceptions := [separateOpinionPublished, generalActPublished]
    deontic := .permission fun _ _ => True }

/-- The other reading: čl. 71 st. 1 leaves open only the gazettes; the decision is made public in some way in any case
(čl. 13 st. 2 tač. f, "objavljivanjem donesenih odluka"). -/
def choosesGazette : Norm Situation Conduct :=
  { choosesPublication with deontic := .permission fun _ c => c.inGazettes = false → c.otherwisePublic = true }

/-- Čl. VI st. 2 tač. b: "Sud će voditi javne rasprave, a svoje odluke će javno obrazlagati i objavljivati." All its decisions,
with no exception; the means is not named, so any publication open to the public is enough. -/
def publishes : Norm Situation Conduct :=
  { source := constitutionSource
    enacted := 19951214
    scope := fun _ => True
    deontic := .duty fun _ c => c.inGazettes = true ∨ c.otherwisePublic = true }

/-- A decision that dismisses an appeal, unanimous and without a separate opinion. -/
def witness : Situation := { separateOpinion := false, endsGeneralAct := false }

/-- It is sent to the parties and published nowhere. -/
def unpublished : Conduct := { inGazettes := false, otherwisePublic := false }

theorem choice_applies : choosesPublication.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  cases he with
  | head => intro h; cases h
  | tail _ h =>
    cases h with
    | head => intro h; cases h
    | tail _ h => cases h

theorem publishes_applies : publishes.applies witness := Norm.applies_of_no_exceptions rfl trivial

/-- **BIH-3550.** The Rules let the Court leave the decision of the witness unpublished; the Constitution orders it to
publish its decisions. The Rules rank below the Constitution, so nothing settles it. -/
theorem conflict : GenuineConflict choosesPublication publishes := by
  refine ⟨witness, ⟨choice_applies, publishes_applies, unpublished, trivial, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro h
  rcases h with h | h <;> cases h

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails : Prevails publishes choosesPublication witness :=
  (superior_beats_posterior (a := publishes) (b := choosesPublication) rfl (by decide) (fun h => h) (fun h => h)
    publishes_applies choice_applies).2

/-- Control: nothing collides if the Rules left open only whether to use the gazettes. -/
theorem no_conflict_if_choice_of_gazette_only : ¬ GenuineConflict choosesGazette publishes := by
  intro ⟨_, hc, _⟩
  obtain ⟨c, hp, hn⟩ := hc.2.2
  apply hn
  by_cases hg : c.inGazettes = true
  · exact Or.inl hg
  · exact Or.inr (hp (Bool.eq_false_iff.2 hg))

end BihLaw.Findings.Bih3550CrossCheck

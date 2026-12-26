import BihLaw.Defeasible

/-!
# BIH-2352, cross-check (MH-2170)

Second formalization, written from the claim and the articles in `corpus/` only.

A person of special benefit to BiH (law čl. 15) is refused by the Council of Ministers. The Council's rulebook says that its
decision needs no reasons (čl. 3 st. 4). The law says that decisions refusing an application for acquisition must hold reasons
in writing (čl. 34 st. 1, second sentence).

**Whom the second sentence binds.** The first sentence sets 60 days for 'Nadležni organi iz člana 31. st. (1) i (2)', which leaves
out the Council (čl. 31 st. 3). The second has its own subject, 'Odluke o odbijanju prijave za sticanje ili otpust ili odluke da se
oduzme državljanstvo BiH', with no limit to those bodies, and acquisition under čl. 15 is acquisition under the law (čl. 5 tač. d).
`conflict` takes it as written; `no_conflict_if_council_outside` is the reading by which the first sentence limits the second.

**The law on administrative procedure.** Čl. 200 st. 3 lets reasons of a discretionary decision be left out 'kad je to u javnom
interesu zakonom ili drugim propisom izričito predviđeno'. That could carry the rulebook against čl. 200 itself. It is no exception to
čl. 34 st. 1: by its čl. 3 that law steps in only for questions a special law does not regulate, and čl. 34 regulates this one.
-/

namespace BihLaw.Findings.Bih2352CrossCheck

/-- Who decides (law čl. 31). -/
inductive Body where
  /-- St. 1. -/
  | ministry
  /-- St. 2. -/
  | entityAuthority
  /-- St. 3: 'Odluke prema članu 15. donosi konsenzusom Vijeće ministara Bosne i Hercegovine'. -/
  | councilOfMinisters
  deriving DecidableEq

inductive Matter where
  | acquisition
  | release
  | deprivation
  deriving DecidableEq

structure Situation where
  body : Body
  matter : Matter
  /-- The application rests on čl. 15, a person 'od naročite koristi'. -/
  specialBenefit : Bool
  /-- The application is refused. -/
  refused : Bool

/-- The written decision. -/
structure Conduct where
  givesReasonsInWriting : Bool

/-- Čl. 3 st. 4: 'Bez obzira na ispunjenje uvjeta za stjecanje državljanstva po osnovu ovog Pravilnika, odluka Vijeće ministara
Bosne i Hercegovine je diskrecionog karaktera i ne podliježe posebnom obrazloženju.' It covers every decision, so also a refusal,
of which st. 5 only has the ministry inform the applicant. 'Bez obzira na' is on the conditions of the rulebook, not on other
norms: no `overrides`. -/
def rulebook : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state
        rank := .bylaw
        act := "Pravilnik o postupku prijema u državljanstvo Bosne i Hercegovine lica koja se smatraju od naročite koristi za Bosnu i Hercegovinu"
        gazette := "Službeni glasnik BiH 67/09"
        article := "čl. 3 st. 4, čl. 3 st. 5" }
    enacted := 20090826
    scope := fun s => s.body = .councilOfMinisters ∧ s.matter = .acquisition ∧ s.specialBenefit = true
    deontic := .permission fun _ c => c.givesReasonsInWriting = false }

/-- Čl. 34 st. 1, second sentence: 'Odluke o odbijanju prijave za sticanje ili otpust ili odluke da se oduzme državljanstvo BiH,
moraju sadržavati razloge u pisanoj formi.' With `onlyFirstSentenceBodies`, limited to the bodies of čl. 31 st. 1 and 2. -/
def law (onlyFirstSentenceBodies : Prop) : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state
        rank := .law
        act := "Zakon o državljanstvu Bosne i Hercegovine"
        gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
        article := "čl. 34 st. 1" }
    scope := fun s =>
      (((s.matter = .acquisition ∨ s.matter = .release) ∧ s.refused = true) ∨ s.matter = .deprivation) ∧
        (onlyFirstSentenceBodies → s.body ≠ .councilOfMinisters)
    deontic := .duty fun _ c => c.givesReasonsInWriting = true }

/-- The Council refuses a person of special benefit. -/
def witness : Situation :=
  { body := .councilOfMinisters
    matter := .acquisition
    specialBenefit := true
    refused := true }

/-- The Council of Ministers refuses the application of a scientist who asks for citizenship under čl. 15. The rulebook lets it
decide without reasons; the law requires reasons in writing in every decision that refuses an application for acquisition. A bylaw
against the law: nothing settles the pair. -/
theorem conflict : GenuineConflict rulebook (law False) := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨Or.inl ⟨Or.inl rfl, rfl⟩, fun h => h.elim⟩, ?_⟩, ⟨false⟩, rfl, ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro h; cases h
  · exact unsettled_of_rank_ne (by simp [rulebook, law]) (fun h => h) (fun h => h)

/-- Control: if the second sentence bound only the bodies the first names, no decision of the Council would fall under it. -/
theorem no_conflict_if_council_outside : ¬ GenuineConflict rulebook (law True) := by
  rintro ⟨_, ⟨hr, hl, _⟩, _⟩
  exact hl.1.2 trivial hr.1.1

end BihLaw.Findings.Bih2352CrossCheck

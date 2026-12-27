import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3479: destroying an object of special cultural or historical significance: six months to five years (čl. 244 st. 2) vs one to eight years (čl. 244 st. 4)

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, the text is composed in
corpus/rs/krivicni-zakonik-republike-srpske). Formalized in MH-2470.

The law: 'Kaznom iz stava 1. ovog člana kazniće se i ko protivpravno uništi ili ošteti spomenik kulture, zaštićeni objekat prirode ili drugi predmet koji je od posebnog kulturnog ili istorijskog
značaja, ili stvar koja predstavlja javno dobro.' (čl. 244 st. 2; st. 1: 'kaznom zatvora od šest mjeseci do pet godina'). 'Ako su djela iz st. 1, 2. i 3. ovog člana izvršena prema predmetu ili spomeniku
posebnog istorijskog ili kulturnog značaja, ili je tim djelima prouzrokovana velika šteta, učinilac će se kazniti kaznom zatvora od jedne do osam godina.' (st. 4).

Modelling choices.
* St. 2 lists different things: a monument, a protected natural object, another object of special significance, a public good. They are different facts and are compared one by one, as in BIH-2251
  (`docs/method/conflicts.md`, "Which conditions to compare"). For a monument st. 4 adds the special significance and is the special rule (`settled_monument`); so it does for 'velika šteta'
  (`settled_damage`). For another object st. 2 already asks for the significance that st. 4 asks for: the same words, the same conditions.
* Compared as whole paragraphs st. 4 is the narrower (`settled_whole_paragraphs`). Not taken: what st. 4 adds for monuments says nothing about other objects.
* Usually the graver form takes its cases from the basic one. Here it would take every 'drugi predmet' of st. 2, and those words would never apply (`object_words_idle_if_graver_takes`). St. 4 keeps a field without them:
  finds and archives of st. 1, where 'kulturni ili istorijski značaj' is enough, monuments, and great damage.
* 'Poseban' is an open term. Both paragraphs use it, so it is one term. If st. 4 meant a still higher significance, an object below it would fall under st. 2 alone (`no_collision_if_higher_grade`); the text has
  no second grade. Čl. 52 st. 2 does not let an element of the offence count again against the offender, except beyond the measure the offence needs; it speaks of choosing a sentence within a band, not of the band.
* Conduct: the main punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in BIH-0096, one band is the permission to choose within it, the other
  the duty to stay within it. As two duties only, overlapping bands would not collide.
* Mitigation (čl. 53, 54) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it. One act, so čl. 57 st. 5 (a continued offence, half
  above the ceiling) does not reach it.
-/

namespace BihLaw.Findings.Bih3479

/-- Conduct: the main punishment determined for the act; prison in months. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …', in months. -/
def prisonBand (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- The things of st. 2. -/
inductive Thing where
  | monument
  | protectedNature
  | otherObject
  | publicGood
  deriving DecidableEq, Repr

/-- Someone destroys or damages a thing. -/
structure Case where
  /-- Destroyed or damaged unlawfully ('protivpravno uništi ili ošteti'). -/
  unlawfulHarm : Bool
  thing : Thing
  /-- Great damage is done ('velika šteta', st. 4). -/
  greatDamage : Bool

/-- 'Posebnog kulturnog ili istorijskog značaja' (st. 2), 'posebnog istorijskog ili kulturnog značaja' (st. 4). -/
def special : OpenTerm Case :=
  { term := "posebnog kulturnog ili istorijskog značaja", source := kzSource "čl. 244 st. 2, 4", decidedBy := "the court trying the case"
    why := "the code does not say when the significance is special, nor that st. 4 means more by it than st. 2" }

/-- St. 2, 'drugi predmet koji je od posebnog kulturnog ili istorijskog značaja': the court must stay within six months to five years. -/
def basic : Norm Case Punishment :=
  { source := kzSource "čl. 244 st. 2"
    scope := fun s => s.unlawfulHarm = true ∧ s.thing = .otherObject ∧ special.Holds s
    deontic := .duty fun _ p => prisonBand 6 60 p }

/-- St. 4, the act of st. 2 against a 'predmet posebnog istorijskog ili kulturnog značaja': the court may impose one to eight years. -/
def graver : Norm Case Punishment :=
  { source := kzSource "čl. 244 st. 4"
    scope := fun s => s.unlawfulHarm = true ∧ s.thing = .otherObject ∧ special.Holds s
    deontic := .permission fun _ p => prisonBand 12 96 p }

/-- Witness: a person burns another's old manuscript of special historical significance that is no monument; the damage in money is small. -/
def witness : Case := { unlawfulHarm := true, thing := .otherObject, greatDamage := false }

/-- The witness in words: a person burns an old manuscript that has not been declared a monument. If the court finds its historical significance special, it is the 'drugi predmet' of st. 2 and the 'predmet' of
st. 4. Seven years are within the band of st. 4 and above the ceiling of st. 2, five years. -/
theorem conflict (h : Determined [special] witness) : GenuineConflict graver basic :=
  have hc : witness.unlawfulHarm = true ∧ witness.thing = .otherObject ∧ special.Holds witness := ⟨rfl, rfl, h _ (by simp)⟩
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl hc,
      .prison 84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Monuments and great damage: graded, no conflict -/

/-- St. 2 for a monument of any significance. -/
def monumentBasic : Norm Case Punishment :=
  { basic with scope := fun s => s.unlawfulHarm = true ∧ s.thing = .monument }

/-- St. 4 for a monument of special significance. -/
def monumentGraver : Norm Case Punishment :=
  { graver with scope := fun s => s.unlawfulHarm = true ∧ s.thing = .monument ∧ special.Holds s }

/-- A monument. -/
def monumentCase : Case := { witness with thing := .monument }

/-- If the monument's significance is not special, st. 2 alone governs it: st. 4 is the special rule. -/
theorem settled_monument (h : ¬ special.Holds monumentCase) : Settled monumentGraver monumentBasic :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, monumentCase, ⟨rfl, rfl⟩, fun hs => h hs.2.2⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 4 for an object of st. 2 by the great damage. -/
def damageGraver : Norm Case Punishment :=
  { graver with scope := fun s => basic.scope s ∧ s.greatDamage = true }

theorem settled_damage (h : special.Holds witness) : Settled damageGraver basic :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, witness, ⟨rfl, rfl, h⟩, fun h => Bool.noConfusion h.2⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## The readings not taken -/

/-- St. 2 as one whole. -/
def wholeBasic : Norm Case Punishment :=
  { basic with scope := fun s => s.unlawfulHarm = true ∧ (s.thing = .otherObject → special.Holds s) }

/-- St. 4 as one whole, for the acts of st. 2. -/
def wholeGraver : Norm Case Punishment :=
  { graver with scope := fun s => wholeBasic.scope s ∧
      (((s.thing = .otherObject ∨ s.thing = .monument) ∧ special.Holds s) ∨ s.greatDamage = true) }

/-- A public good, with small damage: st. 2 only. -/
def publicGoodCase : Case := { witness with thing := .publicGood }

/-- Compared as wholes st. 4 is the narrower paragraph and would prevail. -/
theorem settled_whole_paragraphs : Settled wholeGraver wholeBasic :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, publicGoodCase, ⟨rfl, fun h => Thing.noConfusion h⟩,
      fun h => h.2.elim (fun h => h.1.elim (fun h => Thing.noConfusion h) (fun h => Thing.noConfusion h)) (fun h => Bool.noConfusion h)⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 2 if st. 4 took its cases from it. -/
def basicIfGraverTakes : Norm Case Punishment :=
  { wholeBasic with exceptions := [{ source := kzSource "čl. 244 st. 4", holds := wholeGraver.scope }] }

/-- Then st. 2 would govern no 'drugi predmet', although it names one. -/
theorem object_words_idle_if_graver_takes (s : Case) (h : s.thing = .otherObject) : ¬ basicIfGraverTakes.applies s :=
  fun ha => ha.2 _ (List.mem_singleton.2 rfl) ⟨ha.1, Or.inl ⟨Or.inl h, ha.1.2 h⟩⟩

/-- St. 4 if it meant a higher grade of significance than st. 2. -/
def graverIfHigher (higher : Case → Prop) : Norm Case Punishment :=
  { graver with scope := fun s => graver.scope s ∧ higher s }

/-- Then an object below that grade would fall under st. 2 alone. -/
theorem no_collision_if_higher_grade (higher : Case → Prop) (s : Case) (h : ¬ higher s) : ¬ Collide (graverIfHigher higher) basic s :=
  fun hc => h hc.1.1.2

end BihLaw.Findings.Bih3479

import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0224 (rejected): ending a real servitude by non-use: it ceases after 10 years of non-exercise (RS Zakon o stvarnim pravima čl. 262 st. 1) vs it does not cease by non-exercise while a device built for it stands on the servient land, and otherwise only after 20 years (čl. 257 st. 4, st. 1)

Закон о стварним правима (RS; Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16
(Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26; not an official
consolidated text, the corpus's consolidation). čl. 257 and 262 are the 124/08 text (95/11 changed only the register
term in čl. 257 st. 5); item в) of čl. 262 st. 1 is missing as printed. Formalized in MH-466.

čl. 262 st. 1 (heading 'Престанак стварне службености'): 'Стварна службеност престаје: а) ако се власник послужне
непокретности противи њеном вршењу, а власник повласне непокретности три узастопне године није вршио своје право,
б) ако исто лице постане власник послужне и повласне непокретности, г) ако пропадне повласна или послужна
непокретност, д) невршењем у периоду од 10 година.'

čl. 257 (heading 'Неизвршавање', in the section '4. Заштита и престанак права службености', for every servitude):
'(1) Право службености престаје застаром ако се није извршавало кроз 20 година. (2) Право службености које се по својој
природи може само ријетко извршавати не престаје застаром док три пута не наступи прилика у којој треба да изврши њен
садржај, а овлашћеник то не учини. (3) Право службености престаје ако се власник послужне ствари противио његовом
извршавању, а овлашћеник га због тога није извршавао непрекидно три године. (4) Застара не наступа, нити право
службености престаје неизвршавањем, док на послужној ствари постоји направа намијењена управо извршавању тога права.
(5) Службеност уписана у јавној евиденцији престаће брисањем из јавне евиденције.'

The decision (the candidate's doubt 1): čl. 257 st. 4, st. 2 and st. 5 are exceptions to čl. 262 st. 1 tač. д).
* St. 4 says so in its own words. Its second clause, 'нити право службености престаје неизвршавањем', would add
  nothing if it meant only the prescription of st. 1 (its first clause, 'Застара не наступа', already says that); it
  reaches every way a servitude ends by not being exercised, and 'право службености' covers real servitudes. Ending
  'невршењем у периоду од 10 година' is ending by non-exercise ('невршење' and 'неизвршавање' name the same thing;
  čl. 257 is headed 'Неизвршавање'). The candidate's doubt 2 points the same way: read as the closed rule for real
  servitudes, čl. 262 would leave the device rule of st. 4 protecting nothing for them.
* St. 2 qualifies when prescription by non-exercise ends a rarely exercisable servitude. čl. 262 st. 1 tač. д) is that
  prescription for real servitudes, with a shorter period: čl. 262 st. 1 restates for real servitudes the grounds of
  the general articles (tač. а) is čl. 257 st. 3, tač. б) čl. 254 st. 1, tač. г) čl. 253 st. 1), so tač. д) is the
  real-servitude form of čl. 257 st. 1. On the other reading, that tač. д) is not 'застара', st. 2 does not speak of
  it at all and the two never meet: either way there is no collision.
* čl. 262 is not a closed code that shuts out the general articles: nobody reads its silence as letting a registered
  real servitude end without deletion (čl. 257 st. 5, čl. 261 st. 4), and the same silence cannot shut out st. 4 and
  st. 2. St. 5 is encoded as an exception too, for the same reason.
So čl. 262 st. 1 tač. д), read with its exceptions, is defeated wherever st. 4 or st. 2 governs, and the pair never
collides (`not_genuine_device`, `not_genuine_rare`). Read without its exceptions, it collides (`literal_collides`), and
that collision would be genuine (`literal_genuine`): the reading, which the text settles, decides the finding. The
difference of periods against st. 1 (10 against 20 years) is settled by specialis for real servitudes (`settled_st1`),
as the candidate already noted. čl. 248 st. 2 (the holder's claim ends ten years after he stopped exercising) agrees
with čl. 262 and is not a partner.

Modelling choices.
* Situation: an unexercised servitude, with the facts the provisions test: it is a real servitude; the years it has
  gone unexercised; a device meant for exercising it is on the servient thing; it can by its nature be exercised only
  rarely, and how many occasions passed unused; it is registered in the public records. Other grounds of ending
  (protest and three years, merger, loss of the thing, renunciation, lapse of time or condition, abolition) are not in
  issue and are left out of the situation type, for every norm alike.
* Conduct: what the court holds when asked whether the servitude has ceased: that it has ceased, or that it subsists,
  as the candidate recorded the pair (`duty_conflict`).
-/

namespace BihLaw.Findings.Bih0224

/-- An unexercised servitude on a servient immovable. -/
structure Servitude where
  /-- It is a real servitude ('стварна службеност'), held by the owner of a dominant immovable. -/
  real : Bool
  /-- Whole years for which it has not been exercised. -/
  yearsUnexercised : Nat
  /-- A device meant for exercising that very right is on the servient thing ('на послужној ствари постоји направа
  намијењена управо извршавању тога права'). -/
  device : Bool
  /-- By its nature it can be exercised only rarely ('које се по својој природи може само ријетко извршавати'). -/
  rarelyExercisable : Bool
  /-- How many occasions to exercise it passed with the holder not doing so. -/
  missedOccasions : Nat
  /-- It is registered in the public records ('уписана у јавној евиденцији'). -/
  registered : Bool
  deriving Repr

/-- What the court holds. -/
inductive Holding where
  | ceased
  | subsists
  deriving Repr, DecidableEq

def act : String := "Закон о стварним правима"

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act,
    gazette := "Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16 (Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26",
    article }

/-- čl. 257 st. 4: "Застара не наступа, нити право службености престаје неизвршавањем, док на послужној ствари постоји
направа намијењена управо извршавању тога права." -/
def deviceException : Exception Servitude := { source := src "čl. 257 st. 4", holds := fun s => s.device = true }

/-- čl. 257 st. 2: "Право службености које се по својој природи може само ријетко извршавати не престаје застаром док
три пута не наступи прилика у којој треба да изврши њен садржај, а овлашћеник то не учини." -/
def rareException : Exception Servitude :=
  { source := src "čl. 257 st. 2", holds := fun s => s.rarelyExercisable = true ∧ s.missedOccasions < 3 }

/-- čl. 257 st. 5: "Службеност уписана у јавној евиденцији престаће брисањем из јавне евиденције." -/
def registeredException : Exception Servitude :=
  { source := src "čl. 257 st. 5", holds := fun s => s.registered = true }

/-- čl. 262 st. 1 tač. д): "Стварна службеност престаје: … д) невршењем у периоду од 10 година."

Conditions encoded: a real servitude; not exercised for 10 years. Exceptions: čl. 257 st. 4 (a device), st. 2 (a rarely
exercisable servitude with fewer than three missed occasions), st. 5 (registered: it ceases on deletion). Compliant:
holding that it has ceased. -/
def ceasesAfterTen : Norm Servitude Holding :=
  { source := src "čl. 262 st. 1 tač. д"
    scope := fun s => s.real = true ∧ 10 ≤ s.yearsUnexercised
    exceptions := [deviceException, rareException, registeredException]
    deontic := .duty fun _ h => h = .ceased }

/-- čl. 257 st. 4: while the device is on the servient thing the servitude does not cease by non-exercise.

Conditions encoded: a device meant for exercising the right is on the servient thing. Compliant: holding that it
subsists. -/
def deviceKeeps : Norm Servitude Holding :=
  { source := src "čl. 257 st. 4"
    scope := fun s => s.device = true
    deontic := .duty fun _ h => h = .subsists }

/-- čl. 257 st. 2: a rarely exercisable servitude does not cease by prescription before three occasions have passed
unused.

Conditions encoded: rarely exercisable by its nature; fewer than three occasions missed. Compliant: holding that it
subsists. -/
def rareKeeps : Norm Servitude Holding :=
  { source := src "čl. 257 st. 2"
    scope := fun s => s.rarelyExercisable = true ∧ s.missedOccasions < 3
    deontic := .duty fun _ h => h = .subsists }

/-- Wherever čl. 257 st. 4 governs, čl. 262 st. 1 tač. д) is defeated by it: no collision, so no genuine conflict, in
any situation. -/
theorem not_genuine_device : ∀ s, ¬ GenuineConflictAt ceasesAfterTen deviceKeeps s := by
  intro s hg
  exact not_collide_of_defeated_left ⟨deviceException, List.Mem.head _, hg.1.2.1.1⟩ hg.1

/-- Wherever čl. 257 st. 2 governs, čl. 262 st. 1 tač. д) is defeated by it. -/
theorem not_genuine_rare : ∀ s, ¬ GenuineConflictAt ceasesAfterTen rareKeeps s := by
  intro s hg
  exact not_collide_of_defeated_left
    ⟨rareException, List.Mem.tail _ (List.Mem.head _), hg.1.2.1.1⟩ hg.1

/-- Both exception partners of the finding at once: the theorem the rejection names (with `settled_st1` for st. 1). -/
theorem not_genuine :
    (∀ s, ¬ GenuineConflictAt ceasesAfterTen deviceKeeps s) ∧ (∀ s, ¬ GenuineConflictAt ceasesAfterTen rareKeeps s) :=
  ⟨not_genuine_device, not_genuine_rare⟩

/-! ### The candidate's reading: čl. 262 st. 1 tač. д) without exceptions -/

/-- čl. 262 st. 1 tač. д) read as a closed rule for real servitudes, the general articles not reaching it. -/
def ceasesAfterTenLiteral : Norm Servitude Holding := { ceasesAfterTen with exceptions := [] }

/-- The candidate's witness: an unregistered water-pipe servitude acquired by prescription, the pipe still in the
servient land, no water drawn for twelve years. -/
def witnessPipe : Servitude :=
  { real := true, yearsUnexercised := 12, device := true, rarelyExercisable := false, missedOccasions := 0,
    registered := false }

/-- The candidate's second witness: a rarely exercisable real servitude unused for ten years, fewer than three
occasions having passed. -/
def witnessRare : Servitude :=
  { real := true, yearsUnexercised := 10, device := false, rarelyExercisable := true, missedOccasions := 2,
    registered := false }

theorem literal_collides : Collide ceasesAfterTenLiteral deviceKeeps witnessPipe :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h₁, h₂⟩ => Holding.noConfusion (h₁.symm.trans h₂)⟩

/-- On that reading the collision would be genuine: one act, and the conditions cross. -/
theorem literal_genuine : GenuineConflictAt ceasesAfterTenLiteral deviceKeeps witnessPipe := by
  refine ⟨literal_collides, unsettled_within_act_of_incomparable rfl ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact not_moreSpecific_of (t := { witnessPipe with device := false }) ⟨rfl, by decide⟩
      (fun h => Bool.noConfusion h)
  · exact not_moreSpecific_of (t := { witnessPipe with yearsUnexercised := 1 }) rfl
      (fun h => by have := h.2; simp at this)

theorem literal_collides_rare : Collide ceasesAfterTenLiteral rareKeeps witnessRare :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    fun _ ⟨h₁, h₂⟩ => Holding.noConfusion (h₁.symm.trans h₂)⟩

/-- With the exceptions the act writes, the same witnesses fall outside čl. 262 st. 1 tač. д). -/
theorem witnesses_defeated : ceasesAfterTen.Defeated witnessPipe ∧ ceasesAfterTen.Defeated witnessRare :=
  ⟨⟨deviceException, List.Mem.head _, rfl⟩,
    ⟨rareException, List.Mem.tail _ (List.Mem.head _), ⟨rfl, by decide⟩⟩⟩

/-! ### Ten years against twenty -/

/-- čl. 257 st. 1: "Право службености престаје застаром ако се није извршавало кроз 20 година.", read as the finding's
title reads it: a servitude ceases by non-exercise when, and only when, twenty years have passed.

Conditions encoded: an unexercised servitude of any kind. Compliant: holding it ceased exactly when twenty years have
passed. -/
def twentyYears : Norm Servitude Holding :=
  { source := src "čl. 257 st. 1"
    scope := fun _ => True
    deontic := .duty fun s h => (h = .ceased ↔ 20 ≤ s.yearsUnexercised) }

/-- The two do collide on that reading: a real servitude without a device, unused for twelve years. -/
theorem collide_st1 : Collide ceasesAfterTen twentyYears { witnessPipe with device := false } := by
  refine ⟨⟨⟨rfl, by decide⟩, ?_⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  · intro e he
    simp [ceasesAfterTen, deviceException, rareException, registeredException] at he
    rcases he with rfl | rfl | rfl <;> simp [witnessPipe]
  · intro h ⟨h₁, h₂⟩
    have h₁ : h = Holding.ceased := h₁
    subst h₁
    have := h₂.1 rfl
    simp [witnessPipe] at this

/-- čl. 262 st. 1 tač. д) is the special rule for real servitudes (strictly narrower conditions, one act, no clause on
priority): the 10-against-20-years difference is settled. -/
theorem settled_st1 : Settled ceasesAfterTen twentyYears :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨{ witnessPipe with real := false }, trivial, fun h => Bool.noConfusion h.1⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0224

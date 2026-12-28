import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3639: inducing a juvenile to suicide: one to ten years (Brčko Krivični zakon čl. 167 st. 2) vs at least five years where the victim is a child, now everyone under 18 (čl. 167 st. 3, čl. 2 st. 13)

The Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2645.

Modelling choices.
* 'Dijete' is everyone under 18 since 14/24 (čl. 2 st. 13; before, under 14). 'Maloljetnik' stands in čl. 167 st. 2 and has no definition in
  this law any more: 14/24 čl. 1 put the definition of the younger adult in its place (čl. 2 st. 14).
* Reading of `conflict`: a 'maloljetnik' is everyone under 18. So the code itself defined the word when čl. 167 st. 2 was written (19/20 čl. 2
  st. 14: 'Maloljetnik je, u smislu ovog zakona, lice koje nije navršilo 18 godina života.'; corpus/notes/brcko.md), and 14/24 left the
  paragraph as it was. St. 3, for children under 14, was then the narrower rule. With the new child the two reach the same victims.
* The main doubt. The District's law on children and juveniles in criminal proceedings, to which čl. 10 sends for juvenile offenders, calls
  'maloljetnik' a child of 14 to 17 (its čl. 2 st. 3) and speaks of 'dijete ili mlađi maloljetnik' also as victims (čl. 186 st. 2). On that
  reading st. 2 is the narrower rule for 14 to 17 and prevails (`settled_if_from_fourteen`). No text says which meaning the word has now, so
  the finding rests on an open reading.
* A third way: a court may take every child out of st. 2 because st. 3 is the graver form (`no_collision_if_graver_form_takes_children`). The
  word 'maloljetniku' would then have no case left; the text does not say so.
* Each paragraph has a second ground, the victim's lessened (st. 2) or missing (st. 3) capacity. These are other facts, so the grounds are
  compared one by one, that of age here. The whole paragraphs cross on every reading (`conflict_if_compared_whole`).
* A range is read as a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1). Mitigation (čl. 50, 51) needs
  a ground; the witness has none. It does not touch `conflict_reverse`, which breaks the ceiling of st. 2.
* One offence: one act against one victim, in one article.
* Priority: one act, so *posterior* does not order the paragraphs, though 14/24 wrote the new definition of the child.
-/

namespace BihLaw.Findings.Bih3639

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- Conduct: the punishment the court fixes for the one act; prison in months (čl. 43 st. 2). -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- Capacity of the victim to understand the act or control it (čl. 167 st. 2, 3). -/
inductive Capacity where
  | full
  /-- 'bitno smanjena' (st. 2) -/
  | lessened
  /-- 'nije moglo shvatiti … ili upravljati' (st. 3) -/
  | missing
  deriving DecidableEq, Repr

/-- Someone with intent induces another to suicide or helps them, and it happens (čl. 167 st. 1). -/
structure Case where
  /-- The victim's completed years of age. -/
  years : Nat
  capacity : Capacity

/-- The lowest age of a 'maloljetnik': 0 (everyone under 18, the reading of `conflict`) or 14. -/
abbrev LowestAge := Nat

/-- 'maloljetnik', from the lowest age `a`. -/
def juvenile (a : LowestAge) (s : Case) : Prop := a ≤ s.years ∧ s.years < 18

/-- Čl. 2 st. 13: 'Dijete je lice koje nije navršilo 18 godina života.' -/
def child (s : Case) : Prop := s.years < 18

/-- Čl. 167 st. 2, on the ground of age: "Ko djelo iz stava 1 ovoga člana učini prema maloljetniku ili prema licu čija je sposobnost da
shvati značaj svog djela ili da upravlja svojim postupcima bila bitno smanjena, kaznit će se kaznom zatvora od jedne do deset godina." -/
def juvenileVictim (a : LowestAge) : Norm Case Punishment :=
  { source := kzSource "čl. 167 st. 1, st. 2"
    scope := juvenile a
    deontic := .permission fun _ c => match c with
      | .fine => False
      | .prison m => 12 ≤ m ∧ m ≤ 120 }

/-- Čl. 167 st. 3, on the ground of age: "Ko djelo iz stava 1 ovoga člana učini prema djetetu ili prema licu koje nije moglo shvatiti značaj
svog djela ili upravljati svojim postupcima, kaznit će se po članu 163 (Ubistvo) stavu 1 ovoga zakona." Čl. 163 st. 1: "… kaznom zatvora
najmanje pet godina"; čl. 43 st. 1: at most twenty. -/
def childVictim : Norm Case Punishment :=
  { source := kzSource "čl. 167 st. 1, st. 3, čl. 163 st. 1"
    scope := child
    deontic := .duty fun _ c => match c with
      | .fine => False
      | .prison m => 60 ≤ m ∧ m ≤ 240 }

/-- Someone talks a healthy 16-year-old into suicide. -/
def sixteen : Case := { years := 16, capacity := .full }

/-- The victim is ten: a child; a 'maloljetnik' only on the wide reading. -/
def ten : Case := { years := 10, capacity := .full }

theorem collide (a : LowestAge) (h : a ≤ 16) : Collide (juvenileVictim a) childVictim sixteen :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨h, by decide⟩, Norm.applies_of_no_exceptions rfl (by decide : 16 < 18),
    .prison 24, by simp [juvenileVictim], by simp [childVictim]⟩

/-- The witness in words: someone talks a healthy 16-year-old into suicide. The victim is a juvenile, so st. 2 lets the court impose two years,
and a child, so st. 3 forbids less than five. The two grounds reach the same victims, those under 18, and nothing orders them. -/
theorem conflict : GenuineConflict (juvenileVictim 0) childVictim :=
  ⟨sixteen, collide 0 (by decide),
    unsettled_within_act rfl rfl (fun _ => ⟨fun h => h.2, fun h => ⟨Nat.zero_le _, h⟩⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 167 st. 3 as a permission. -/
def mayChild : Norm Case Punishment :=
  { childVictim with deontic := .permission fun _ c => match c with
      | .fine => False
      | .prison m => 60 ≤ m ∧ m ≤ 240 }

/-- Čl. 167 st. 2 as a duty. -/
def mustJuvenile : Norm Case Punishment :=
  { juvenileVictim 0 with deontic := .duty fun _ c => match c with
      | .fine => False
      | .prison m => 12 ≤ m ∧ m ≤ 120 }

/-- The other direction: st. 3 allows 15 years, st. 2 ends at ten. -/
theorem conflict_reverse : GenuineConflict mayChild mustJuvenile :=
  ⟨sixteen,
    ⟨Norm.applies_of_no_exceptions rfl (by decide : 16 < 18), Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩,
      .prison 180, by simp [mayChild], by simp [mustJuvenile]⟩,
    unsettled_within_act rfl rfl (fun _ => ⟨fun h => ⟨Nat.zero_le _, h⟩, fun h => h.2⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other readings -/

/-- Were a 'maloljetnik' only someone of 14 to 17, st. 2 would be the narrower rule and prevail; st. 3 would keep the children under 14. -/
theorem settled_if_from_fourteen : Settled (juvenileVictim 14) childVictim :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, ten, (by decide : 10 < 18), fun h => absurd h.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 2 with an exception for every victim of st. 3 that the text does not state. -/
def juvenileVictimIfGraver : Norm Case Punishment :=
  { juvenileVictim 0 with exceptions := [{ source := kzSource "čl. 167 st. 3", holds := child }] }

/-- Were the graver form to take every child out of st. 2, nothing would collide, and that ground of st. 2 would never apply. -/
theorem no_collision_if_graver_form_takes_children (s : Case) :
    ¬ juvenileVictimIfGraver.applies s ∧ ¬ GenuineConflictAt juvenileVictimIfGraver childVictim s := by
  have h : ¬ juvenileVictimIfGraver.applies s := fun ha => ha.2 _ (List.Mem.head _) ha.1.2
  exact ⟨h, fun hg => h hg.1.1⟩

/-- St. 2 whole, with the ground of lessened capacity. -/
def paragraphTwo (a : LowestAge) : Norm Case Punishment :=
  { juvenileVictim a with scope := fun s => juvenile a s ∨ s.capacity = .lessened }

/-- St. 3 whole, with the ground of missing capacity. -/
def paragraphThree : Norm Case Punishment :=
  { childVictim with scope := fun s => child s ∨ s.capacity = .missing }

/-- Compared whole the paragraphs cross on every reading, by an adult of lessened and one of missing capacity. That turns the case of a healthy
16-year-old on facts it does not have, so the finding does not rest on it. -/
theorem conflict_if_compared_whole (a : LowestAge) (h : a ≤ 16) : GenuineConflict (paragraphTwo a) paragraphThree :=
  ⟨sixteen,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl ⟨h, by decide⟩),
      Norm.applies_of_no_exceptions rfl (Or.inl (by decide : 16 < 18)),
      .prison 24, by simp [paragraphTwo, juvenileVictim], by simp [paragraphThree, childVictim]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { years := 40, capacity := .lessened }) (Or.inr rfl) (by simp [paragraphThree, child]))
      (not_moreSpecific_of (t := { years := 40, capacity := .missing }) (Or.inr rfl) (by simp [paragraphTwo, juvenile]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3639

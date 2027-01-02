import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2762: who pays for the ten-year hunting plan: half and half (FBiH Zakon o lovstvu čl. 45 st. 5) or the user of the ground (čl. 46 st. 4)

Formalized in MH-1989. Text: Službene novine Federacije BiH 4/06, 8/10, 81/14. Čl. 46 was replaced by 81/14 čl. 23; 81/14 čl. 22 deleted another paragraph of čl. 45 and left st. 5 as it was.
* čl. 45 st. 5: 'U finansiranju izrade lovno-gospodarske osnove sudjeluje 50% korisnik lovišta i 50% kantonalno ministarstvo, a ako se lovište daje pod koncesiju koncesionar finansira ukupan iznos izrade lovno-gospodarske osnove.'
* čl. 46 st. 4: 'Izradu lovno-privrednih osnova finansira korisnik lovišta, a izrada lovno-privrednih osnova za posebna lovišta finansira se iz Budžeta Federacije.'

**How the words are read.**
* 'Lovno-gospodarska' and 'lovno-privredna osnova' are one document: čl. 2 st. 9 and čl. 45 st. 2 describe the same ten-year plan, and čl. 82 st. 1 tač. 12 cites čl. 45 and 46 for one plan.
* A ground without a concession exists: a 'sportsko-privredno' ground is leased (čl. 37a), and čl. 43 st. 2 gives a ground for a time without a tender.
* Each paragraph is a rule on who bears the cost; its first half leaves out the case its second half names. The two first halves then cross: čl. 45 st. 5 leaves out concessions, čl. 46 st. 4 special grounds.

**The open doubts.**
* If the special grounds are left out of both rules, the half-and-half rule is the narrower one and prevails (`settled_if_special_grounds_left_out`). Against it: čl. 46 st. 4 would then say about the user only what čl. 45
  st. 5 already says about the concessionaire. If each paragraph is compared whole, the conditions are equal and the conflict stays (`conflict_if_compared_whole`).
* If 'finansira' in čl. 46 st. 4 only says who pays first, nothing collides (`no_collision_if_advance`). Against it: the same word in the second half names who bears the cost.
-/

namespace BihLaw.Findings.Bih2762

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lovstvu",
    gazette := "Službene novine Federacije BiH 4/06, 8/10, 81/14", article }

/-- A hunting ground for which the ten-year plan is made. -/
structure Ground where
  /-- 'ako se lovište daje pod koncesiju' -/
  concession : Bool
  /-- 'posebno lovište' (čl. 31 st. 4, 7) -/
  special : Bool
  deriving Repr, DecidableEq

/-- Who bears the cost of making the plan, in percent. -/
structure Shares where
  user : Nat
  cantonalMinistry : Nat
  federationBudget : Nat
  deriving Repr, DecidableEq

/-- čl. 45 st. 5, first half (quoted above). Condition: the ground is not given under a concession (the second half). Compliant: the user 50%, the cantonal ministry 50%. -/
def halfEach : Norm Ground Shares :=
  { source := src "čl. 45 st. 5"
    scope := fun g => g.concession = false
    deontic := .duty fun _ c => c = ⟨50, 50, 0⟩ }

/-- čl. 46 st. 4, first half (quoted above). Condition: the ground is not a special one (the second half). Compliant: the user bears the cost. -/
def userAlone : Norm Ground Shares :=
  { source := src "čl. 46 st. 4"
    scope := fun g => g.special = false
    deontic := .duty fun _ c => c = ⟨100, 0, 0⟩ }

/-- A 'sportsko-privredno' ground given on lease (čl. 37a). -/
def leased : Ground := { concession := false, special := false }

/-- The witness in words: a hunting association leases a ground and has the ten-year plan made. There is no concession, so by čl. 45 st. 5 the cantonal ministry bears half; the ground is no special one, so by čl. 46 st. 4 the
association bears the cost alone. Neither rule is the narrower (a concession falls only under čl. 46, a special ground without one only under čl. 45), and both stand in one act. -/
theorem conflict : GenuineConflict halfEach userAlone :=
  ⟨leased,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun c ⟨h, h'⟩ => absurd (h.symm.trans h') (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨false, true⟩) rfl (by simp [userAlone]))
      (not_moreSpecific_of (t := ⟨true, false⟩) rfl (by simp [halfEach]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- čl. 45 st. 5 with both halves, for every ground. -/
def whole45 : Norm Ground Shares :=
  { source := src "čl. 45 st. 5"
    scope := fun _ => True
    deontic := .duty fun g c => c = if g.concession then ⟨100, 0, 0⟩ else ⟨50, 50, 0⟩ }

/-- čl. 46 st. 4 with both halves, for every ground. -/
def whole46 : Norm Ground Shares :=
  { source := src "čl. 46 st. 4"
    scope := fun _ => True
    deontic := .duty fun g c => c = if g.special then ⟨0, 0, 100⟩ else ⟨100, 0, 0⟩ }

theorem conflict_if_compared_whole : GenuineConflict whole45 whole46 :=
  ⟨leased,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      fun c ⟨h, h'⟩ => absurd (h.symm.trans h') (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- For a concession on an ordinary ground the two paragraphs agree. -/
theorem agree_for_concession (s : Ground) (hc : s.concession = true) (hs : s.special = false) : ¬ Collide whole45 whole46 s :=
  fun ⟨_, _, h⟩ => h ⟨100, 0, 0⟩ ⟨by simp [hc], by simp [hs]⟩

/-- čl. 45 st. 5, first half, if special grounds were outside it from the start. -/
def halfEachOrdinary : Norm Ground Shares :=
  { halfEach with scope := fun g => g.concession = false ∧ g.special = false }

theorem settled_if_special_grounds_left_out : Settled halfEachOrdinary userAlone :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, ⟨true, false⟩, rfl, by simp [halfEachOrdinary]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Who pays the maker of the plan first, and who bears the cost in the end. -/
structure Payment where
  userPaysFirst : Bool
  shares : Shares
  deriving Repr, DecidableEq

def halfEachFinal : Norm Ground Payment :=
  { source := halfEach.source, scope := halfEach.scope, deontic := .duty fun _ p => p.shares = ⟨50, 50, 0⟩ }

def userAdvances : Norm Ground Payment :=
  { source := userAlone.source, scope := userAlone.scope, deontic := .duty fun _ p => p.userPaysFirst = true }

theorem no_collision_if_advance (s : Ground) : ¬ Collide halfEachFinal userAdvances s :=
  fun ⟨_, _, h⟩ => h ⟨true, ⟨50, 50, 0⟩⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2762

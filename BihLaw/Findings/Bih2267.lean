import BihLaw.Defeasible

/-!
# BIH-2267 (rejected): appeal against the refusal to interrupt a prison sentence: three days, to the president of the cantonal court (FBiH Zakon o izvršenju krivičnih sankcija čl. 57 st. 2 with čl. 29 st. 1) vs eight days, to the second-instance court (čl. 59 st. 1)

Formalized in MH-1628. Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine, 44/98 to 39/24.

* čl. 29 st. 1 (postponement): 'Protiv rješenja kojim se odbija ili odbacuje molba za odlaganje izvršenja kazne zatvora osuđena osoba ima pravo žalbe u roku
  od tri dana od dana prijema rješenja, predsjedniku nadležnog kantonalnog/županijskog suda.'
* čl. 57 st. 2 (interruption): 'Odredbe čl. 27., 28., 29. i 31. ovog zakona shodno se primjenjuju i na prekid izdržavanja kazne zatvora.'
* čl. 59 st. 1: 'Protiv rješenja iz člana 57. ovog zakona osuđena osoba može izjaviti žalbu drugostepenom sudu u roku od osam dana od dana prijema rješenja.'

**'Shodno' settles it.** The rules on postponement are taken over only as far as they fit, and so only where the chapter on interruption has no rule of its
own. For the appeal it has one, written for just these rulings: čl. 59 st. 1. The chapter treats the other articles it names in the same way: čl. 28 is named
whole too, yet čl. 57 st. 4 and 5 give the decision to another court ('sud koji je izrekao prvostepenu presudu', three judges), čl. 58 has its own period
for sending the request on, and the period of čl. 28 st. 1, counted from the referral to prison, cannot fit a person who is already there. The reference to čl. 29 keeps a
use: the period for deciding the appeal and sending the decision (st. 3), and the notice to the prison (st. 5), on which čl. 59 is silent.

So the limit is written as an `Exception` of the norm čl. 57 st. 2 makes out of čl. 29, sourced to its word 'shodno', and nothing collides (`not_genuine`).

**Controls: 'shodno' carries the rejection.** Were čl. 29 st. 1 taken over whole, the two would collide on the fourth to the eighth day (`collide_if_whole`).
As a rule for refused interruptions only, it would then be the narrower one and prevail inside the one act (`settled_other_way_if_whole`), which would leave
čl. 59 to rulings the prisoner has little reason to appeal; as one rule for postponement and interruption it would cross with čl. 59 and the conflict would be
genuine (`genuine_if_whole_and_one_rule`). Neither reading gives 'shodno' its meaning.
-/

namespace BihLaw.Findings.Bih2267

open BihLaw

inductive Matter where
  | postponement
  | interruption
  deriving DecidableEq, Repr

/-- An appeal of the convicted person against a ruling on their request. -/
structure Appeal where
  matter : Matter
  /-- the ruling refuses or dismisses the request -/
  refused : Bool
  /-- days from the service of the ruling to the appeal -/
  day : Nat
  deriving DecidableEq, Repr

inductive Body where
  | presidentOfCantonalCourt
  | secondInstanceCourt
  deriving DecidableEq, Repr

/-- How the appeal is dealt with. -/
structure Handling where
  body : Body
  /-- taken as in time -/
  inTime : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article }

/-- Čl. 59 st. 1 (quoted above). Condition: a ruling under čl. 57, refusing or granting. The second-instance court deals with the appeal; it is in time up to the
eighth day. -/
def cl59 : Norm Appeal Handling :=
  { source := src "čl. 59 st. 1"
    enacted := 19981201
    scope := fun a => a.matter = .interruption
    deontic := .duty fun a h => h.body = .secondInstanceCourt ∧ (h.inTime = true ↔ a.day ≤ 8) }

/-- Čl. 29 st. 1 as taken over by čl. 57 st. 2 (both quoted above), without the limit of 'shodno'. Condition: a refusal or dismissal, in the matters `m`. The
president of the cantonal court deals with the appeal; it is in time up to the third day. -/
def cl29Whole (m : Matter → Prop) : Norm Appeal Handling :=
  { source := src "čl. 57 st. 2 i čl. 29 st. 1"
    enacted := 19981201
    scope := fun a => a.refused = true ∧ m a.matter
    deontic := .duty fun a h => h.body = .presidentOfCantonalCourt ∧ (h.inTime = true ↔ a.day ≤ 3) }

/-- 'Shodno' (čl. 57 st. 2): not where the chapter on interruption rules on the appeal itself. -/
def ownRule : Exception Appeal :=
  { source := src "čl. 57 st. 2", holds := cl59.scope }

/-- Čl. 29 st. 1 with that limit. -/
def cl29 (m : Matter → Prop) : Norm Appeal Handling :=
  { cl29Whole m with exceptions := [ownRule] }

/-- The rejection: every ruling čl. 59 st. 1 covers is taken out of čl. 29 st. 1 by 'shodno'. -/
theorem not_genuine (m : Matter → Prop) : ¬ GenuineConflict (cl29 m) cl59 := by
  intro ⟨a, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨ownRule, by simp [cl29], h.1.2.1.1⟩) h

/-- Čl. 29 st. 1 still governs a refused postponement. -/
theorem postponement_governed (n : Nat) :
    (cl29 fun _ => True).applies { matter := .postponement, refused := true, day := n } := by
  refine ⟨⟨rfl, trivial⟩, ?_⟩
  intro e he
  simp only [cl29, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Matter.noConfusion h

/-! ## Controls -/

/-- An interruption is refused; the prisoner appeals on the fifth day. -/
def fifthDay : Appeal := { matter := .interruption, refused := true, day := 5 }

theorem collide_if_whole (m : Matter → Prop) (h : m .interruption) : Collide (cl29Whole m) cl59 fifthDay :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ hc => Body.noConfusion (hc.1.1.symm.trans hc.2.1)⟩

/-- Taken over whole, as a rule for refused interruptions only, čl. 29 st. 1 would prevail as the narrower one. -/
theorem settled_other_way_if_whole : Settled (cl29Whole fun k => k = .interruption) cl59 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { matter := .interruption, refused := false, day := 5 }, rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

/-- Taken over whole, as one rule for postponement and interruption, it would cross with čl. 59 st. 1. -/
theorem genuine_if_whole_and_one_rule : GenuineConflict (cl29Whole fun _ => True) cl59 :=
  ⟨fifthDay, collide_if_whole _ trivial,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { matter := .postponement, refused := true, day := 5 }) ⟨rfl, trivial⟩ (fun h => Matter.noConfusion h))
      (not_moreSpecific_of (t := { matter := .interruption, refused := false, day := 5 }) rfl (fun h => Bool.noConfusion h.1))
      (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

end BihLaw.Findings.Bih2267

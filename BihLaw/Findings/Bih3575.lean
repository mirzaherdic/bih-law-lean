import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3575: using chemical or biological weapons in war: five years or long-term imprisonment (čl. 193a st. 2) vs at least three years (st. 4). Rejected: st. 4 is special

Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23;
37/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-2451.

The law: 'Ko na bilo koji način upotrijebi hemijsko ili biološko oružje ili borbena sredstva, zabranjena pravilima međunarodnog prava, kaznit će se kaznom zatvora od pet godina ili
kaznom dugotrajnog zatvora.' (čl. 193a st. 2, inserted by 55/06). 'Ko za vrijeme rata ili oružanog sukoba naredi da se upotrijebi hemijsko ili biološko oružje ili kakva borbena sredstva ili način
borbe koji su zabranjeni pravilima međunarodnog prava, ili ih sam upotrijebi, kaznit će se kaznom zatvora najmanje tri godine.' (st. 4, st. 2 of 61/04 until 55/06 renumbered it).

Modelling choices.
* St. 4 lists different facts: ordering or using, and weapons and means or a way of fighting. They are compared one by one ('docs/method/conflicts.md', "Two fine ranges for one act"). The
  weapons and means are the same class in both paragraphs and are not divided.
* One's own use of a forbidden weapon: st. 2 covers it at any time, st. 4 in war. St. 4 is strictly narrower and prevails (`settled`). Ordering, and a forbidden way of fighting, are in st. 4
  alone: nothing collides (`no_collision_order`, `no_collision_method`).
* Compared whole, neither paragraph is narrower and the conflict would be genuine: `conflict_if_compared_whole`. That reading is not taken: that st. 4 also punishes other acts says nothing about
  this one.
* 'Od pet godina' in st. 2 names one length; a minimum may be meant. `fixed` is the literal reading. The result is the same on both.
* A death or another grave result (st. 5) is left out of the situation.
* Conduct: the punishment for the act. A band is read as in BIH-0096: a permission to impose any punishment within it and a duty to stay within it (čl. 48 st. 1: 'Sud će
  učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). Both directions are compared.
* Mitigation (čl. 49, 50) lowers a floor and never lifts a ceiling: the case below a floor has no mitigating circumstances, and long-term imprisonment above a ceiling is not touched by it.
* One act of parliament: posterior does not order its provisions, and none of them names the other or yields to it.
-/

namespace BihLaw.Findings.Bih3575

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- The punishment for the act: prison in months (čl. 42: at most twenty years), or long-term imprisonment (čl. 42b). -/
inductive Punishment where
  | prison (months : Nat)
  | longTerm (years : Nat)

/-- Prison from `lo` to `hi` months; no long-term imprisonment. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .prison m => lo ≤ m ∧ m ≤ hi
  | .longTerm _ => False

/-- 'Kaznom zatvora najmanje … ili kaznom dugotrajnog zatvora': prison from `lo` months to twenty years, or long-term imprisonment. -/
def prisonOrLongTerm (lo : Nat) : Punishment → Prop
  | .prison m => lo ≤ m ∧ m ≤ 240
  | .longTerm y => 21 ≤ y ∧ y ≤ 45

inductive Act where
  /-- 'Upotrijebi' (st. 2), 'sam upotrijebi' (st. 4). -/
  | uses
  /-- 'Naredi da se upotrijebi' (st. 4 only). -/
  | orders
  deriving DecidableEq

structure Case where
  /-- 'Za vrijeme rata ili oružanog sukoba'. -/
  war : Bool
  act : Act
  /-- What is used is a forbidden way of fighting ('način borbe', st. 4 only) and not a forbidden weapon or means. -/
  method : Bool

/-- St. 2: own use of a forbidden weapon or means, at any time. -/
def Scope2 (s : Case) : Prop := s.act = .uses ∧ s.method = false

/-- St. 4, one of its facts: the act `a`, with a weapon or means (`way = false`) or a way of fighting (`way = true`). -/
def Scope4 (a : Act) (way : Bool) (s : Case) : Prop := s.war = true ∧ s.act = a ∧ s.method = way

/-- The band of st. 2: literally five years (`fixed`), or five to twenty; or long-term imprisonment. -/
def band2 (fixed : Bool) : Punishment → Prop
  | .prison m => if fixed = true then m = 60 else 60 ≤ m ∧ m ≤ 240
  | .longTerm y => 21 ≤ y ∧ y ≤ 45

/-- St. 2: the court must stay within the band. -/
def useMust (fixed : Bool) : Norm Case Punishment :=
  { source := kzSource "čl. 193a st. 2", scope := Scope2, deontic := .duty fun _ p => band2 fixed p }

/-- St. 2: the court may impose any punishment of the band. -/
def useMay (fixed : Bool) : Norm Case Punishment :=
  { source := kzSource "čl. 193a st. 2", scope := Scope2, deontic := .permission fun _ p => band2 fixed p }

/-- St. 4: the court may impose any prison sentence from three to twenty years. -/
def warMay (a : Act) (way : Bool) : Norm Case Punishment :=
  { source := kzSource "čl. 193a st. 4", scope := Scope4 a way, deontic := .permission fun _ p => prisonFromTo 36 240 p }

/-- St. 4: the court must stay between three and twenty years. -/
def warMust (a : Act) (way : Bool) : Norm Case Punishment :=
  { source := kzSource "čl. 193a st. 4", scope := Scope4 a way, deontic := .duty fun _ p => prisonFromTo 36 240 p }

/-- Witness: a soldier uses poison gas in an armed conflict, without a grave result. -/
def witness : Case := { war := true, act := .uses, method := false }

/-- The same in peace: st. 2 only. -/
def inPeace : Case := { witness with war := false }

/-- A commander orders the use: st. 4 only. -/
def ordered : Case := { witness with act := .orders }

theorem four_years_forbidden (fixed : Bool) : ¬ band2 fixed (.prison 48) := by
  cases fixed
  · exact fun h => absurd (show 60 ≤ 48 ∧ 48 ≤ 240 from h).1 (by decide)
  · exact fun h => absurd (show 48 = 60 from h) (by decide)

/-- The bands do collide: four years are allowed by st. 4 and forbidden by st. 2. -/
theorem collide (fixed : Bool) : Collide (warMay .uses false) (useMust fixed) witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    .prison 48, ⟨by decide, by decide⟩, four_years_forbidden fixed⟩

/-- For one's own use of a weapon or means, st. 4 is strictly narrower than st. 2. -/
theorem narrower : (∀ s, Scope4 .uses false s → Scope2 s) ∧ ∃ s, Scope2 s ∧ ¬ Scope4 .uses false s :=
  ⟨fun _ h => h.2, inPeace, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩

/-- St. 4 is the special rule and prevails (a punishment st. 4 allows and st. 2 forbids). -/
theorem settled (fixed : Bool) : Settled (warMay .uses false) (useMust fixed) :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same the other way round (long-term imprisonment). -/
theorem settled_ceiling (fixed : Bool) : Settled (warMust .uses false) (useMay fixed) :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- An order is no use: st. 2 does not reach it. -/
theorem no_collision_order (way fixed : Bool) (s : Case) :
    ¬ Collide (warMay .orders way) (useMust fixed) s ∧ ¬ Collide (warMust .orders way) (useMay fixed) s :=
  ⟨fun h => Act.noConfusion (h.1.1.2.1.symm.trans h.2.1.1.1), fun h => Act.noConfusion (h.1.1.2.1.symm.trans h.2.1.1.1)⟩

/-- A forbidden way of fighting is no weapon or means: st. 2 does not reach it. -/
theorem no_collision_method (a : Act) (fixed : Bool) (s : Case) :
    ¬ Collide (warMay a true) (useMust fixed) s ∧ ¬ Collide (warMust a true) (useMay fixed) s :=
  ⟨fun h => Bool.noConfusion (h.1.1.2.2.symm.trans h.2.1.1.2), fun h => Bool.noConfusion (h.1.1.2.2.symm.trans h.2.1.1.2)⟩

/-- So no fact of st. 4 is in genuine conflict with st. 2, in either direction and on both readings of 'od pet godina'. -/
theorem no_conflict (a : Act) (way fixed : Bool) :
    ¬ GenuineConflict (warMay a way) (useMust fixed) ∧ ¬ GenuineConflict (warMust a way) (useMay fixed) := by
  cases way with
  | true => exact ⟨fun ⟨s, h⟩ => (no_collision_method a fixed s).1 h.1, fun ⟨s, h⟩ => (no_collision_method a fixed s).2 h.1⟩
  | false =>
    cases a with
    | orders => exact ⟨fun ⟨s, h⟩ => (no_collision_order false fixed s).1 h.1, fun ⟨s, h⟩ => (no_collision_order false fixed s).2 h.1⟩
    | uses =>
      exact ⟨fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl (settled fixed)) h,
        fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl (settled_ceiling fixed)) h⟩

/-! ## The reading not taken -/

/-- St. 4 with all its facts together. -/
def warWhole : Norm Case Punishment :=
  { source := kzSource "čl. 193a st. 4", scope := fun s => s.war = true, deontic := .permission fun _ p => prisonFromTo 36 240 p }

/-- Compared whole, the conditions would cross (an order in war; a use in peace) and nothing would order the bands. -/
theorem conflict_if_compared_whole (fixed : Bool) : GenuineConflict warWhole (useMust fixed) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, (collide fixed).2.1, .prison 48, ⟨by decide, by decide⟩, four_years_forbidden fixed⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ordered) rfl (fun h => Act.noConfusion h.1))
      (not_moreSpecific_of (t := inPeace) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3575

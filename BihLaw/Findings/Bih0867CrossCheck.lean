import BihLaw.Defeasible

/-!
# BIH-0867, cross-check (MH-3694)

Written from the claim and the articles' text alone, before the first module was opened; what was added
after the comparison is marked.
The framework law lets the senate elect again whoever has held the office; the canton lets it do so once. Framework
čl. 63 st. 1 binds the cantonal laws to the framework law, and st. 2 leaves them only what it does not regulate.
-/

namespace BihLaw.Findings.Bih0867CrossCheck

open BihLaw

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def kanton10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o visokom obrazovanju"
    gazette := "Narodne novine Hercegbosanske županije 9/09", article }

/-- čl. 65: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalExcluded {S : Type} (theological : S → Prop) : Exception S :=
  { source := okvirni "čl. 65 st. 1", holds := theological }

/-- Canton čl. 163: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.'
Missed in the blind version and added after the comparison; the witness is no such institution. -/
def cantonTheological {S : Type} (theological : S → Prop) : Exception S :=
  { source := kanton10 "čl. 163", holds := theological }

/-- The election of a rector of a university or a director (dean) of a college. -/
structure Election where
  /-- a public institution (framework čl. 18 st. 1, 3: 'javnog univerziteta', 'javne visoke škole') -/
  isPublic : Bool
  /-- a theological faculty, college or academy (framework law čl. 65) -/
  theological : Bool
  /-- the law of Kanton 10 governs the institution: čl. 1 'na području Hercegbosanske županije', čl. 2 st. 1, and no
  founders' agreement under čl. 15 st. 5 or 157 st. 6 chooses another law -/
  underCantonalLaw : Bool
  /-- the senate elects on the basis of a public competition (framework čl. 18 st. 1, 3; canton čl. 56 st. 1) -/
  senateOnCompetition : Bool
  /-- the candidate meets the conditions for the office (framework čl. 18 st. 2, 4; canton čl. 55 st. 2, 3) -/
  eligible : Bool
  /-- full four-year terms the candidate has already served in this office by election under both laws -/
  termsServed : Nat

inductive Act where
  | elect
  | refuse
  deriving DecidableEq

/-- Framework čl. 18 st. 5: 'Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran.'
Conditions: a public institution (st. 1, 3), election by the senate on a public competition (st. 1, 3), a candidate
who meets st. 2 or 4, and a term already served ('ponovo'). No number of re-elections is given. -/
def reelection : Norm Election Act where
  source := okvirni "čl. 18 st. 5"
  scope s := s.isPublic = true ∧ s.senateOnCompetition = true ∧ s.eligible = true ∧ 1 ≤ s.termsServed
  exceptions := [theologicalExcluded fun s => s.theological = true]
  deontic := .permission fun _ c => c = .elect

/-- Canton čl. 56 st. 1: 'Rektora sveučilišta i ravnatelja/dekana visoke škole bira senat na temelju javnog natječaja,
na mandat od četiri godine i mogu biti ponovo izabrani još jedanput.' One re-election only: whoever has served two
terms may not be elected. The article covers public and private institutions. -/
def onceMore : Norm Election Act where
  source := kanton10 "čl. 56 st. 1"
  scope s := s.underCantonalLaw = true
  exceptions := [cantonTheological fun s => s.theological = true]
  deontic := .duty fun s c => c = .elect → s.senateOnCompetition = true ∧ s.termsServed ≤ 1

/-- A full professor who has served two terms as rector of a public university in the canton applies again. -/
def witness : Election :=
  { isPublic := true, theological := false, underCantonalLaw := true, senateOnCompetition := true
    eligible := true, termsServed := 2 }

/-- The witness: the rector of a public, non-theological university under the cantonal law has served two four-year
terms and is the eligible candidate of a new public competition. Framework čl. 18 st. 5 lets the senate elect them again;
canton čl. 56 st. 1 has used up the one re-election. Different legal orders and no clause giving way: nothing
settles it. -/
theorem conflict : GenuineConflict reelection onceMore := by
  refine ⟨witness, ⟨⟨by simp [reelection, witness], ?_⟩,
    ⟨by simp [onceMore, witness], by simp [onceMore, cantonTheological, witness]⟩, .elect, rfl, ?_⟩, ?_⟩
  · simp [reelection, theologicalExcluded, witness]
  · simp [onceMore, witness]
  · exact unsettled_of_order_ne (by simp [reelection, onceMore, okvirni, kanton10]) (fun h => h) (fun h => h)

/-- Control: the first re-election is allowed by both. -/
theorem first_reelection_no_collision (s : Election) (h : s.termsServed = 1) : ¬ Collide reelection onceMore s := by
  rintro ⟨ha, _, c, _, hn⟩
  exact hn fun _ => ⟨ha.1.2.1, by omega⟩

/-- The framework norm if its silence on the number left a limit to the cantons (čl. 63 st. 2: 'Sva pitanja … koja nisu
regulirana ovim zakonom'): it would then promise one re-election only. -/
def reelectionAtLeastOnce : Norm Election Act :=
  { reelection with deontic := .permission fun s c => c = .elect ∧ s.termsServed ≤ 1 }

/-- Control for the reading not taken: nothing collides then. -/
theorem no_collision_if_number_left_to_cantons (s : Election) : ¬ Collide reelectionAtLeastOnce onceMore s := by
  rintro ⟨ha, _, c, hc, hn⟩
  exact hn fun _ => ⟨ha.1.2.1, hc.2⟩

end BihLaw.Findings.Bih0867CrossCheck

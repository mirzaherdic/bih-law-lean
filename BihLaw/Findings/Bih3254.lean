import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3254: president of the Assembly of Kanton 10: elected by the Assembly by a majority of the deputies (Constitution of the canton čl. 26 tač. i, 28) vs chosen among themselves by the three confirmed candidates of the peoples' clubs (FBiH Constitution čl. V.7 st. 5)

Formalized in MH-2261, on the model of BIH-1564 (Zapadnohercegovački kanton).

Ustav Hercegbosanske županije:
* čl. 22: 'Skupština ima predsjednika i dva dopredsjednika koji se biraju između zastupnika Skupštine.'
* čl. 26 i): the Assembly 'bira predsjednika i zamjenika predsjednika Skupštine, te ostalih dužnosnika sukladno zakonu'
* čl. 28: 'Ostale odluke iz svog djelokruga Skupština donosi natpolovičnom većinom glasova zastupnika u Skupštini.' (čl. 27, two thirds, does
  not name this election)

Ustav Federacije Bosne i Hercegovine, čl. V.7:
* st. 3: 'Svaki klub delegata predlaže jednog kandidata iz reda svojih članova za izbor na mjesto predsjedavajućeg ili zamjenika
  predsjedavajućeg, koje potvrđuje zakonodavni organ kantona.'
* st. 4: '… Ako jedan konstitutivni narod nije zastupljen u zakonodavnom organu, jedno od mjesta zamjenika predsjedavajućeg ostaje upražnjeno.'
* st. 5: 'Tri kandidata koja potvrdi skupština kantona odlučuju između sebe ko će biti predsjedavajući.'

Text of the cantonal Constitution: 3/96, transcribed from the scan, with the later amendments applied in the corpus (no official consolidated text).

Modelling choices.
* Situation: the deputies' votes for each deputy as president, whether the Assembly has confirmed the three candidates of the clubs, and whom the
  three chose. Conduct: the deputy who takes the president's seat.
* **'Bira' is an election**, not the confirmation of čl. V.7 st. 4: the same list has 'odobrava' where the Assembly only assents to another's
  choice (čl. 26 g), j)), and this Constitution knows neither clubs nor candidates of clubs. Read as a confirmation, both can be met
  (`no_collision_if_confirmation`).
* Under čl. 22 any deputy can be elected, so the majority may also elect one who is none of the three (`conflict_outsider`).
* Only the case of three confirmed candidates is taken, of which st. 5 speaks.
* Čl. 26 i) speaks of one deputy president and čl. 22 of two vice-presidents: about other seats, not used.
* Two legal orders, neither text yields. Čl. V.4 is `outranks`: it names the norm to apply; the defect stays.
-/

namespace BihLaw.Findings.Bih3254

/-- A deputy: the confirmed candidate of one of the three clubs, or another. -/
inductive Deputy where
  | bosniakCandidate
  | croatCandidate
  | serbCandidate
  | other (n : Nat)
  deriving Repr, DecidableEq

def Deputy.IsCandidate : Deputy → Prop
  | .other _ => False
  | _ => True

/-- The filling of the president's seat. -/
structure Filling where
  /-- Deputies voting for each deputy as president. -/
  votes : Deputy → Nat
  /-- The Assembly has confirmed the three candidates (čl. V.7 st. 3, 4). -/
  threeConfirmed : Bool
  /-- The one the three decided on among themselves. -/
  choiceOfThree : Deputy

/-- 'Natpolovičnom većinom glasova zastupnika u Skupštini', which has 25 deputies (čl. 19). -/
def Majority (f : Filling) (d : Deputy) : Prop := 25 < 2 * f.votes d

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .constitution,
    act := "Ustav Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Čl. V.4: 'Ustavi kantona moraju biti u skladu sa ovim ustavom.' -/
def overCantonal (src : Source) : Prop := (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .constitution

/-- Čl. 26 i) with čl. 22, 28 (quoted above). Condition encoded: some deputy has the majority. Compliant: the president is one elected by it. -/
def electedByAssembly : Norm Filling Deputy :=
  { source := cantonal "čl. 26 tač. i"
    scope := fun f => ∃ d, Majority f d
    deontic := .duty fun f p => Majority f p }

/-- Čl. V.7 st. 5 with st. 3, 4 (quoted above). Conditions encoded: the Assembly has confirmed the three candidates, and they have decided on one
of themselves. Compliant: the president is that one. -/
def decidedByThree : Norm Filling Deputy :=
  { source := federal "čl. V.7 st. 5"
    scope := fun f => f.threeConfirmed = true ∧ f.choiceOfThree.IsCandidate
    outranks := overCantonal
    deontic := .duty fun f p => p = f.choiceOfThree }

/-- The two collide exactly when the one the three chose lacks the majority that another deputy has. -/
theorem collide_iff (f : Filling) (hm : ∃ d, Majority f d) (hc : f.threeConfirmed = true) (hk : f.choiceOfThree.IsCandidate) :
    Collide electedByAssembly decidedByThree f ↔ ¬ Majority f f.choiceOfThree := by
  constructor
  · intro ⟨_, _, h⟩ hmaj
    exact h f.choiceOfThree ⟨hmaj, rfl⟩
  · intro hn
    refine ⟨Norm.applies_of_no_exceptions rfl hm, Norm.applies_of_no_exceptions rfl ⟨hc, hk⟩, ?_⟩
    intro p ⟨ha, hb⟩
    have hp : p = f.choiceOfThree := hb
    subst hp
    exact hn ha

theorem unsettled : ¬ Settled electedByAssembly decidedByThree ∧ ¬ Settled decidedByThree electedByAssembly :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Witness: of 25 deputies 15 vote for the Croat candidate as president, 6 for the Bosniak and 4 for the Serb one; the three decide on the
Bosniak candidate. -/
def split : Filling :=
  { votes := fun | .croatCandidate => 15 | .bosniakCandidate => 6 | .serbCandidate => 4 | .other _ => 0
    threeConfirmed := true
    choiceOfThree := .bosniakCandidate }

/-- Čl. 26 i) seats the deputy of the majority, čl. V.7 st. 5 the one the three chose: two different persons. -/
theorem conflict : GenuineConflict electedByAssembly decidedByThree :=
  ⟨split, (collide_iff split ⟨.croatCandidate, by unfold Majority split; decide⟩ rfl trivial).2
    (by unfold Majority split; decide), unsettled⟩

/-- The majority elects a deputy who is none of the three. -/
def outsider : Filling :=
  { split with votes := fun | .other 0 => 15 | .bosniakCandidate => 10 | _ => 0 }

theorem conflict_outsider : GenuineConflict electedByAssembly decidedByThree :=
  ⟨outsider, (collide_iff outsider ⟨.other 0, by unfold Majority outsider; decide⟩ rfl trivial).2
    (by unfold Majority outsider split; decide), unsettled⟩

/-- The federal norm is the one to apply (čl. V.4). -/
theorem federal_prevails : PrevailsBy .superior decidedByThree electedByAssembly :=
  ⟨.inr (.inr ⟨⟨_, rfl⟩, rfl⟩), fun h => h⟩

/-- Čl. 26 i) read as a confirmation of the person the three chose. -/
def confirmationOnly : Norm Filling Deputy :=
  { electedByAssembly with
    scope := fun f => f.threeConfirmed = true
    deontic := .duty fun f p => p = f.choiceOfThree }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_confirmation (f : Filling) : ¬ Collide confirmationOnly decidedByThree f :=
  fun ⟨_, _, hc⟩ => hc f.choiceOfThree ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3254

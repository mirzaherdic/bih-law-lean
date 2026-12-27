import BihLaw.Defeasible

/-!
# BIH-3254, cross-check (MH-2415)

Independent second formalization, written from the claim and the articles only.
Who becomes president of the Assembly of Kanton 10: the deputy the Assembly elects by a majority of the deputies
(Constitution of the canton čl. 22, 26 tač. i, 28), or the one of the three confirmed candidates of the clubs on
whom those three agree among themselves (FBiH Constitution čl. V.7 st. 3 to 5).

The conduct judged is who takes the chair. Confirming the three candidates is the Assembly's task under both
texts and is no collision; only the choice of the chair among them is.
-/

namespace BihLaw.Findings.Bih3254CrossCheck

/-- Deputies, by number. -/
abbrev Deputy := Nat

/-- The Assembly fills the place of its president. -/
structure ChairElection where
  /-- the deputy for whom the Assembly voted as president -/
  assemblyChoice : Deputy
  /-- votes for that deputy, of the 25 deputies (canton čl. 19) -/
  votes : Nat
  /-- the candidates proposed by the clubs of the constituent peoples, each from its own members -/
  candidates : List Deputy
  /-- the Assembly confirmed those candidates under its rules of procedure (FBiH čl. V.7 st. 4) -/
  confirmed : Bool
  /-- the one of them the candidates chose among themselves as chair -/
  candidatesChoice : Deputy
  deriving DecidableEq, Repr

def cantonSource : Source where
  jurisdiction := .canton "10"
  rank := .constitution
  act := "Ustav Hercegbosanske županije"
  gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)"
  article := "čl. 26 tač. i; čl. 28; čl. 22"

def fbihSource : Source where
  jurisdiction := .fbih
  rank := .constitution
  act := "Ustav Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
  article := "čl. V.7 st. 5; čl. V.7 st. 3"

/-- Canton čl. 26: "Skupština: … i) bira predsjednika i zamjenika predsjednika Skupštine, te ostalih dužnosnika
sukladno zakonu". Čl. 22: "Skupština ima predsjednika i dva dopredsjednika koji se biraju između zastupnika
Skupštine." Čl. 28: "Ostale odluke iz svog djelokruga Skupština donosi natpolovičnom većinom glasova zastupnika u
Skupštini." (more than half of all 25 deputies, čl. 19; the election is not in the two-thirds list of čl. 27).
The one so elected is president. 'Sukladno zakonu' belongs to the other officials and gives way to no
constitution; čl. 12 tač. a names the FBiH Constitution and this one side by side and orders neither. -/
def assemblyElects : Norm ChairElection Deputy where
  source := cantonSource
  enacted := 19960326
  scope s := 25 < 2 * s.votes ∧ s.votes ≤ 25
  deontic := .duty fun s chair => chair = s.assemblyChoice

/-- FBiH čl. V.7 st. 3: "Svaki klub delegata predlaže jednog kandidata iz reda svojih članova za izbor na mjesto
predsjedavajućeg ili zamjenika predsjedavajućeg, koje potvrđuje zakonodavni organ kantona." St. 5: "Tri kandidata
koja potvrdi skupština kantona odlučuju između sebe ko će biti predsjedavajući."
Conditions: three candidates (each people has a club; st. 4 covers the case of a people without deputies),
confirmed, who chose one of themselves. Priority: čl. V.4, "Ustavi kantona moraju biti u skladu sa ovim ustavom." -/
def candidatesDecide : Norm ChairElection Deputy where
  source := fbihSource
  scope s := s.candidates.length = 3 ∧ s.confirmed = true ∧ s.candidatesChoice ∈ s.candidates
  outranks src := src = cantonSource
  deontic := .duty fun s chair => chair = s.candidatesChoice

/-- Deputies 1, 2, 3 are the confirmed candidates and choose 2; the Assembly elects 1 with 13 votes. -/
def witness : ChairElection := ⟨1, 13, [1, 2, 3], true, 2⟩

/-- Witness: each of the three clubs proposes one member and the Assembly confirms all three. It then votes on the
president, as the canton's Constitution says, and elects the first with 13 of 25 votes. The three decide among
themselves for the second. One chair cannot be both. The witness gives the cantonal election its best case: the
one elected is himself a confirmed candidate. Two legal orders: no reconciling rule orders them; the FBiH
Constitution prevails (čl. V.4) and does not cure the cantonal rule. -/
theorem conflict : GenuineConflict assemblyElects candidatesDecide := by
  refine ⟨witness, ⟨⟨by simp [assemblyElects, witness], by simp [assemblyElects]⟩,
    ⟨by simp [candidatesDecide, witness], by simp [candidatesDecide]⟩, ?_⟩, ?_⟩
  · intro c h
    have h1 : c = 1 := h.1
    have h2 : c = 2 := h.2
    exact absurd (h1.symm.trans h2) (by decide)
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Control: where the Assembly elects the one the three chose, or its vote is read as only confirming that
choice, nothing collides. -/
theorem no_collision_if_same_choice (s : ChairElection) (h : s.assemblyChoice = s.candidatesChoice) :
    ¬ Collide assemblyElects candidatesDecide s := by
  intro ⟨_, _, hc⟩
  exact hc s.assemblyChoice ⟨rfl, h⟩

/-- The FBiH Constitution is superior to the canton's (čl. V.4). -/
theorem fbih_superior : PrevailsBy .superior candidatesDecide assemblyElects :=
  ⟨Or.inr (Or.inr rfl), fun h => h⟩

end BihLaw.Findings.Bih3254CrossCheck

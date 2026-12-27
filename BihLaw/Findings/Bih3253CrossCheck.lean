import BihLaw.Defeasible

/-!
# BIH-3253, cross-check (MH-2415)

Independent second formalization, written from the claim and the articles only.
Who chooses the members of the Government of Kanton 10: the župan (Constitution of the canton čl. 38,
35 tač. a), or the chair of the Assembly for the prime minister and the candidate for prime minister for the
ministers (FBiH Constitution čl. V.8 st. 2).

The conduct judged is the Government that is formed: who is its prime minister and who are its ministers. Each
norm fixes these by the choice of the body it names. So nothing is assumed about one body's act excluding the
other's: where the two bodies choose the same persons, nothing collides (`no_collision_if_same_choice`).
-/

namespace BihLaw.Findings.Bih3253CrossCheck

/-- Persons, by number. -/
abbrev Person := Nat

/-- A Government of the canton is being formed. -/
structure Formation where
  /-- the canton has a župan in office (canton čl. 30, 31) -/
  zupanInOffice : Bool
  /-- whom the župan wants as 'predsjednik' of the Government -/
  zupanPm : Person
  /-- whom the župan wants as ministers -/
  zupanMinisters : List Person
  /-- the Assembly has a chair and deputy chairs, and the chair has consulted the deputies (FBiH čl. V.8 st. 2) -/
  chairConsultedDeputies : Bool
  /-- whom the chair of the Assembly names as candidate for prime minister -/
  chairPm : Person
  /-- whom that candidate proposes as ministers -/
  candidateMinisters : List Person
  deriving DecidableEq, Repr

/-- The Government formed. -/
structure Government where
  pm : Person
  ministers : List Person
  /-- the Assembly approved or confirmed it with the majority required -/
  confirmed : Bool
  deriving DecidableEq, Repr

def cantonSource : Source where
  jurisdiction := .canton "10"
  rank := .constitution
  act := "Ustav Hercegbosanske županije"
  gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)"
  article := "čl. 38; čl. 35 tač. a"

def fbihSource : Source where
  jurisdiction := .fbih
  rank := .constitution
  act := "Ustav Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
  article := "čl. V.8 st. 2"

/-- Canton čl. 38: "Predsjednika, zamjenika predsjednika i ministre imenuje župan, a imenovanje odobrava
Skupština većinom glasova zastupnika Skupštine." Čl. 35: "Župan odgovara za: a) imenovanje Vlade".

The župan's appointment is read as his own choice: čl. 38 names nobody on whose proposal he acts, while čl. 39
st. 2 does so for dismissal ("Župan smjenjuje ministre i njihove zamjenike na prijedlog predsjednika Vlade").
Čl. 36 (the župan may himself be prime minister if the Assembly so decides) is the case `zupanPm` = the župan.
Condition: there is a župan (čl. 30: "Županija ima župana").
No clause gives way to the FBiH Constitution here: čl. 12 tač. a ("djeluje sukladno s Ustavom Federacije i ovim
Ustavom") names both side by side, and čl. 3 ("ukoliko Ustavom Federacije nije drukčije određeno") is about
the national composition only. The deputy prime minister is left out: čl. V.8 st. 2 does not speak of one. -/
def zupanAppoints : Norm Formation Government where
  source := cantonSource
  enacted := 19960326
  scope s := s.zupanInOffice = true
  deontic := .duty fun s g => g.pm = s.zupanPm ∧ g.ministers = s.zupanMinisters ∧ g.confirmed = true

/-- FBiH čl. V.8 st. 2: "Kandidata za mjesto premijera kantona imenuje predsjedavajući kantonalnog zakonodavnog
organa u konsultaciji sa zamjenicima predsjedavajućeg. Kandidat za mjesto premijera kantona predlaže ministre."
St. 3: "Ministri zajedno sa premijerom čine vladu kantona. Vladu kantona potvrđuje zakonodavni organ kantona
većinom glasova." St. 4 asks for two thirds in some cantons; `confirmed` is the majority required in the canton.
St. 5: the Government takes office after the confirmation, with no further appointment.
Priority: čl. V.4, "Ustavi kantona moraju biti u skladu sa ovim ustavom." -/
def chairNames : Norm Formation Government where
  source := fbihSource
  scope s := s.chairConsultedDeputies = true
  outranks src := src = cantonSource
  deontic := .duty fun s g => g.pm = s.chairPm ∧ g.ministers = s.candidateMinisters ∧ g.confirmed = true

/-- The župan chooses person 1 and ministers 2, 3; the chair names person 4, who proposes 5, 6. -/
def witness : Formation := ⟨true, 1, [2, 3], true, 4, [5, 6]⟩

/-- Witness: after an election the canton has a župan and the Assembly a chair with deputies. The župan chooses
one person as prime minister; the chair, after consulting the deputies, names another, who proposes other
ministers. Under the canton's Constitution the Government is the one the župan appoints, under the
FBiH Constitution the one of the chair's candidate; no Government is both. Two legal orders: no reconciling
rule orders them. The FBiH Constitution prevails (čl. V.4), which makes the cantonal rule unconstitutional
there and does not cure it. -/
theorem conflict : GenuineConflict zupanAppoints chairNames := by
  refine ⟨witness, ⟨⟨rfl, by simp [zupanAppoints]⟩, ⟨rfl, by simp [chairNames]⟩, ?_⟩, ?_⟩
  · intro g h
    have h1 : g.pm = 1 := h.1.1
    have h2 : g.pm = 4 := h.2.1
    exact absurd (h1.symm.trans h2) (by decide)
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The ministers alone collide too: also where both bodies want the same prime minister (as when the chair
stands in for the župan, canton čl. 34 st. 2), other ministers of the candidate's choice cannot be the župan's. -/
theorem collide_on_ministers (s : Formation) (hz : s.zupanInOffice = true)
    (hc : s.chairConsultedDeputies = true) (hm : s.zupanMinisters ≠ s.candidateMinisters) :
    Collide zupanAppoints chairNames s :=
  ⟨⟨hz, by simp [zupanAppoints]⟩, ⟨hc, by simp [chairNames]⟩,
    fun _ h => hm (h.1.2.1.symm.trans h.2.2.1)⟩

/-- Control: where the župan appoints the very persons named and proposed under the FBiH Constitution (also the
reading of 'imenuje' as a mere formal act), nothing collides. -/
theorem no_collision_if_same_choice (s : Formation) (hp : s.zupanPm = s.chairPm)
    (hm : s.zupanMinisters = s.candidateMinisters) : ¬ Collide zupanAppoints chairNames s := by
  intro ⟨_, _, h⟩
  exact h ⟨s.zupanPm, s.zupanMinisters, true⟩ ⟨⟨rfl, rfl, rfl⟩, ⟨hp, hm, rfl⟩⟩

/-- The FBiH Constitution is superior to the canton's (čl. V.4). -/
theorem fbih_superior : PrevailsBy .superior chairNames zupanAppoints :=
  ⟨Or.inr (Or.inr rfl), fun h => h⟩

end BihLaw.Findings.Bih3253CrossCheck

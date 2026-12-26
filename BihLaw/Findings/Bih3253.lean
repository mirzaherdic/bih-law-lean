import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3253: who forms the Government of Kanton 10: appointed by the župan (Constitution of the canton čl. 38, 35 tač. a) vs a candidate for prime minister named by the chair of the Assembly, who proposes the ministers (FBiH Constitution čl. V.8 st. 2)

Formalized in MH-2261, on the model of BIH-1810 (Hercegovačko-neretvanski kanton).

Ustav Hercegbosanske županije:
* čl. 38: 'Predsjednika, zamjenika predsjednika i ministre imenuje župan, a imenovanje odobrava Skupština većinom glasova zastupnika Skupštine.'
* čl. 35 a): 'Župan odgovara za: a) imenovanje Vlade'; čl. 26 j): the Assembly 'odobrava imenovanje Vlade Županije'.

Ustav Federacije Bosne i Hercegovine, čl. V.8:
* st. 2: 'Kandidata za mjesto premijera kantona imenuje predsjedavajući kantonalnog zakonodavnog organa u konsultaciji sa zamjenicima
  predsjedavajućeg. Kandidat za mjesto premijera kantona predlaže ministre. Ministri nemaju zamjenike.'
* st. 3: 'Ministri zajedno sa premijerom čine vladu kantona. Vladu kantona potvrđuje zakonodavni organ kantona većinom glasova.'

Text of the cantonal Constitution: 3/96, transcribed from the scan, with the later amendments applied in the corpus (no official consolidated text).

Modelling choices.
* Situation: a Government is being formed; the župan has appointed one; the chair has named a candidate, who has proposed ministers. Conduct: the
  Government put to the Assembly. Its approval ('odobrava', 'potvrđuje') is common to both texts and left out.
* **The župan's appointment is a choice**, not the signing of the candidate's list: čl. 38 and 35 a) name no proposal by anyone, while čl. 39
  st. 2 does where it wants one ('na prijedlog predsjednika Vlade'). Čl. V.8 names nobody between the candidate and the Assembly. Read as signing
  the list, both are met (`no_collision_if_formal`).
* Čl. 38 also has the župan appoint a deputy of the president. That office has no counterpart in čl. V.8; it is left out and the collision does not
  rest on it.
* The collision needs a case in which the two lists differ (`collide_iff`).
* Whether anyone holds the office of župan today is a fact not read in the corpus. The articles on it stand.
* Two legal orders, neither text yields. Čl. V.4 is `outranks`: it names the norm to apply; the defect stays.
-/

namespace BihLaw.Findings.Bih3253

/-- A Government: its president and ministers, by the number of the person. -/
structure Government where
  premier : Nat
  ministers : List Nat
  deriving Repr, DecidableEq

/-- The forming of a new Government. -/
structure Forming where
  /-- The župan has made the appointment. -/
  zupanAppointed : Bool
  /-- The Government the župan has appointed. -/
  zupansChoice : Government
  /-- The chair of the Assembly has named a candidate, having consulted the deputy chairs. -/
  namedAfterConsultation : Bool
  /-- That candidate for prime minister. -/
  chairsCandidate : Nat
  /-- The ministers the candidate has proposed. -/
  proposed : List Nat
  deriving Repr, DecidableEq

/-- The Government that follows from čl. V.8 st. 2. -/
def Forming.candidatesList (f : Forming) : Government := { premier := f.chairsCandidate, ministers := f.proposed }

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

/-- Čl. 38 with čl. 35 a) (quoted above). Condition encoded: the župan has appointed. Compliant: the Assembly is asked to approve the Government
the župan appointed. -/
def zupanAppoints : Norm Forming Government :=
  { source := cantonal "čl. 38"
    scope := fun f => f.zupanAppointed = true
    deontic := .duty fun f g => g = f.zupansChoice }

/-- Čl. V.8 st. 2 (quoted above). Condition encoded: the chair has named a candidate after consulting the deputies. Compliant: the prime minister
is that candidate and the ministers are those the candidate proposed. -/
def candidateProposes : Norm Forming Government :=
  { source := federal "čl. V.8 st. 2"
    scope := fun f => f.namedAfterConsultation = true
    outranks := overCantonal
    deontic := .duty fun f g => g.premier = f.chairsCandidate ∧ g.ministers = f.proposed }

/-- Where both procedures have been followed, the texts collide exactly if they led to different Governments. -/
theorem collide_iff (f : Forming) (h1 : f.zupanAppointed = true) (h2 : f.namedAfterConsultation = true) :
    Collide zupanAppoints candidateProposes f ↔ f.zupansChoice ≠ f.candidatesList := by
  constructor
  · intro ⟨_, _, hc⟩ he
    exact hc f.zupansChoice ⟨rfl, by rw [he]; exact ⟨rfl, rfl⟩⟩
  · intro hne
    refine ⟨Norm.applies_of_no_exceptions rfl h1, Norm.applies_of_no_exceptions rfl h2, ?_⟩
    intro g ⟨ha, hb⟩
    have hg : g = f.zupansChoice := ha
    subst hg
    apply hne
    cases hgc : f.zupansChoice with
    | mk p m =>
      rw [hgc] at hb
      obtain ⟨hp, hm⟩ := hb
      simp only at hp hm
      rw [hp, hm]
      rfl

/-- Witness: the župan appoints person 1 as president with ministers 2 and 3; the chair, after consulting the deputies, has named person 4, who
proposes 5 and 6. -/
def twoLists : Forming :=
  { zupanAppointed := true, zupansChoice := { premier := 1, ministers := [2, 3] }
    namedAfterConsultation := true, chairsCandidate := 4, proposed := [5, 6] }

/-- One Government can be put to the Assembly: the župan's under čl. 38, the candidate's under čl. V.8 st. 2. -/
theorem conflict : GenuineConflict zupanAppoints candidateProposes :=
  ⟨twoLists, (collide_iff twoLists rfl rfl).2 (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The federal norm is the one to apply (čl. V.4). -/
theorem federal_prevails : PrevailsBy .superior candidateProposes zupanAppoints :=
  ⟨.inr (.inr ⟨⟨_, rfl⟩, rfl⟩), fun h => h⟩

/-- The rejected reading of čl. 38: the župan must appoint whoever was named and proposed. -/
def formalAppointment : Norm Forming Government :=
  { zupanAppoints with deontic := .duty fun f g => g = f.candidatesList }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_formal (f : Forming) : ¬ Collide formalAppointment candidateProposes f :=
  fun ⟨_, _, hc⟩ => hc f.candidatesList ⟨rfl, rfl, rfl⟩

end BihLaw.Findings.Bih3253

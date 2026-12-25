import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1810: who forms the Government of Hercegovačko-neretvanski kanton: the governor with the deputy governor's consent (Ustav HNK čl. 49 st. 1, 45 a), 46) vs a candidate named by the chair of the Assembly, who proposes the ministers (Ustav Federacije BiH čl. V.8 st. 2; Zakon o Vladi HNK čl. 7 st. 1, 2)

Formalized in MH-1334.

Ustav HNK:
* čl. 49 st. 1: 'Vladu Kantona i zamjenike ministara imenuje guverner Kantona, uz saglasnost zamjenika guvernera Kantona, a potvrđuje
  Skupština dvotrećinskom većinom glasova.'
* čl. 45 a): the governor is competent for 'imenovanje Vlade Kantona'; čl. 46: 'Guverner u saglasnosti sa zamjenikom guvernerom imenuje i
  smjenjuje Vladu'.

Ustav FBiH čl. V.8:
* st. 2: 'Kandidata za mjesto premijera kantona imenuje predsjedavajući kantonalnog zakonodavnog organa u konsultaciji sa zamjenicima
  predsjedavajućeg. Kandidat za mjesto premijera kantona predlaže ministre.'
* st. 3: 'Vladu kantona potvrđuje zakonodavni organ kantona …'; st. 5: 'Vlada preuzima dužnost nakon potvrđivanja …'

Zakon o Vladi HNK čl. 7 st. 1, 2: the same two steps as čl. V.8 st. 2.

Text of the cantonal Constitution: the Assembly's retyped copy with the amendments applied in the corpus (no official consolidated text).

Modelling choices.
* Situation: a Government is being formed; the chair has named a candidate, who has proposed ministers; the governor has appointed a
  Government. Conduct: the Government put to the Assembly for confirmation. The confirmation is common to the texts and left out.
* **The governor's appointment is a choice**, not the signing of the candidate's list. Čl. 49 st. 1 ties it to one thing only, the consent of
  the deputy governor, and čl. 45 a) and 46 give it to the governor without naming any proposal; čl. V.8 in turn takes the Government from the
  candidate's list to the Assembly and names nobody between them. Read as signing the list, both are met (`no_collision_if_formal`).
* The collision needs a case in which the two lists differ (`collide_iff`); each text is indifferent to the other's choice.
* Whether anyone holds the office of governor today is a fact not read in the corpus. The articles on it stand.
* Priority: the orders differ (`conflict`), or the ranks (`conflict_law`), and no text yields. That cantonal constitutions must accord with the
  federal one (čl. V.4) names the norm to apply; the defect stays.
-/

namespace BihLaw.Findings.Bih1810

/-- A Government: its president and ministers, by the number of the person. -/
structure Government where
  premier : Nat
  ministers : List Nat
  deriving Repr, DecidableEq

/-- The forming of a new Government. -/
structure Forming where
  /-- The Government the governor has appointed. -/
  governorsChoice : Government
  /-- The deputy governor has agreed ('uz saglasnost zamjenika guvernera'). -/
  deputyGovernorAgrees : Bool
  /-- The candidate for prime minister named by the chair of the Assembly. -/
  chairsCandidate : Nat
  /-- The chair has consulted the deputy chairs ('u konsultaciji sa zamjenicima predsjedavajućeg'). -/
  deputiesConsulted : Bool
  /-- The ministers that candidate has proposed. -/
  proposed : List Nat
  deriving Repr, DecidableEq

/-- The Government that follows from čl. V.8 st. 2. -/
def Forming.candidatesList (f : Forming) : Government := { premier := f.chairsCandidate, ministers := f.proposed }

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04", article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- A provision of the canton's law on its Government. -/
def lawOnGovernment (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o Vladi Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 3/07, 5/09", article }

/-- Ustav HNK čl. 49 st. 1 with čl. 45 a), 46 (quoted above). Condition encoded: the deputy governor has agreed to the appointment.
Compliant: the Assembly is asked to confirm the Government the governor appointed. -/
def governorAppoints : Norm Forming Government :=
  { source := cantonal "čl. 49 st. 1"
    scope := fun f => f.deputyGovernorAgrees = true
    deontic := .duty fun f g => g = f.governorsChoice }

/-- Ustav FBiH čl. V.8 st. 2 (quoted above). Condition encoded: the chair has consulted the deputies. Compliant: the prime minister is the
chair's candidate and the ministers are those the candidate proposed. -/
def candidateProposes : Norm Forming Government :=
  { source := federal "čl. V.8 st. 2"
    scope := fun f => f.deputiesConsulted = true
    deontic := .duty fun f g => g.premier = f.chairsCandidate ∧ g.ministers = f.proposed }

/-- Zakon o Vladi HNK čl. 7 st. 1, 2: the same content. -/
def candidateProposesLaw : Norm Forming Government :=
  { candidateProposes with source := lawOnGovernment "čl. 7 st. 1" }

/-- Where both procedures have been followed, the texts collide exactly if they led to different Governments. -/
theorem collide_iff (f : Forming) (h1 : f.deputyGovernorAgrees = true) (h2 : f.deputiesConsulted = true) :
    Collide governorAppoints candidateProposes f ↔ f.governorsChoice ≠ f.candidatesList := by
  constructor
  · intro ⟨_, _, hc⟩ he
    exact hc f.governorsChoice ⟨rfl, by rw [he]; exact ⟨rfl, rfl⟩⟩
  · intro hne
    refine ⟨Norm.applies_of_no_exceptions rfl h1, Norm.applies_of_no_exceptions rfl h2, ?_⟩
    intro g ⟨ha, hb⟩
    have hg : g = f.governorsChoice := ha
    subst hg
    apply hne
    cases hgc : f.governorsChoice with
    | mk p m =>
      rw [hgc] at hb
      obtain ⟨hp, hm⟩ := hb
      simp only at hp hm
      rw [hp, hm]
      rfl

/-- Witness: the governor, with the deputy governor's consent, appoints person 1 as president with ministers 2 and 3; the chair, after
consulting the deputies, has named person 4, who proposes 5 and 6. -/
def twoLists : Forming :=
  { governorsChoice := { premier := 1, ministers := [2, 3] }, deputyGovernorAgrees := true
    chairsCandidate := 4, deputiesConsulted := true, proposed := [5, 6] }

theorem collide_twoLists : Collide governorAppoints candidateProposes twoLists :=
  (collide_iff twoLists rfl rfl).2 (by decide)

/-- One Government can be put to the Assembly: the governor's under čl. 49 st. 1, the candidate's under čl. V.8 st. 2. -/
theorem conflict : GenuineConflict governorAppoints candidateProposes :=
  ⟨twoLists, collide_twoLists, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The canton's own law collides with its Constitution in the same case. -/
theorem conflict_law : GenuineConflict governorAppoints candidateProposesLaw :=
  ⟨twoLists, collide_twoLists, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The rejected reading of čl. 49 st. 1: the governor must appoint whoever was named and proposed. -/
def formalAppointment : Norm Forming Government :=
  { governorAppoints with deontic := .duty fun f g => g = f.candidatesList }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_formal (f : Forming) : ¬ Collide formalAppointment candidateProposes f :=
  fun ⟨_, _, hc⟩ => hc f.candidatesList ⟨rfl, rfl, rfl⟩

end BihLaw.Findings.Bih1810

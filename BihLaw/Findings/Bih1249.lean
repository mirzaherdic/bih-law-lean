import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1249: a child over 15 without finished primary school in primary education for adults in Kanton 10: participants bear the costs (Zakon o obrazovanju odraslih čl. 33 st. 1) vs free primary education for every child under 18 (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 5–6)

Formalized in MH-965; twin of BIH-0988, BIH-1151 and BIH-1192.

Framework law (18/03) čl. 16 st. 5: 'Obavezno obrazovanje je besplatno. Besplatno osnovno obrazovanje osigurava se svoj
djeci.' st. 6: 'Dijete u smislu ovog zakona je svaka osoba do navršene osamnaeste godine života.' čl. 20 st. 3: adult
education is regulated by the entities and cantons 'u skladu s principima i standardima definiranim ovim zakonom'.

Adult education law ("ADU", 1/17) čl. 33 st. 1: 'Troškove pohađanja obrazovanja odraslih snose polaznici, poslodavac kod kojega je
uposlen ili Zavod za zapošljavanje kroz posebne projekte kao i drugi zainteresirani subjekti sukladno mogućnostima.' čl. 19 st. 2:
a participant may be 'osoba starija od 15 godina koja nije završila osnovno obrazovanje, odnosno osoba koja je starija od 18
godina, a da pri tom nema status učenika'. čl. 10 st. 2 tač. a: primary education is one of the programmes. čl. 34 tač. b: the
canton's budget holds funds for 'tekuće troškove poslovanja … kod organizatora obrazovanja odraslih kojima je osnivač
Hercegbosanska županija'. čl. 39 st. 1 tač. c fines collecting from a participant 'troškove koji se financiraju javnim sredstvima'.

**The reading the result rests on** (`Reading`). The canton's Zakon o osnovnom školstvu (12/04, 12/08) čl. 5 st. 3 says 'Obvezno
osnovno obrazovanje i odgoj je besplatno za svu djecu …', st. 4 that a child is anyone under 18.
* `leftToAdultLaw`: it does not reach the adult programme. St. 2 makes primary school compulsory 'u pravilu od šest do petnaest
  godina', and a participant is over 15; čl. 1 st. 3 names 'obvezno školovanje' and 'školovanje odraslih osoba' as different
  things; and the later ADU (2017), which regulates the costs itself, ended that law's chapter on adults (ADU čl. 41).
  `conflict` is proved on this reading.
* `freeForEveryChild`: st. 3–4 make the programme free for anyone under 18; then nothing collides (`no_collision_primaryLaw`).
The text points to the first reading more clearly than in the twins, but does not say so in words.
The cross-check (MH-1261) showed that the second reading does not remove the conflict: the primary school law is the earlier act of the
same order and rank, so čl. 33 st. 1 prevails over it (`Bih1249CrossCheck.kasniji_zakon_prevladava`) and still lets the child be charged.

Other choices.
* Situation: a person in a programme of adult education. Conduct: what the participant pays for it, in fening.
* The framework's second sentence of st. 5 speaks of all children and of primary education as such, so it does not end with the
  years of compulsory schooling. Its čl. 20 st. 1–2 describes adult education as vocational and personal development, and st. 3
  binds the cantonal law to the framework's principles; neither takes a child out of čl. 16.
* Čl. 33 st. 1 lists alternative payers, so it is a permission that the participant bears the costs, not a duty. Nobody owes the
  payment in the participant's place: `otherPayer`; with one, nothing collides.
* Čl. 39 st. 1 tač. c, with the budget funds of čl. 34 tač. b (canton) and čl. 35 tač. b (municipality), is an exception where public
  funds finance the cost. Until the cross-check (MH-1261) it was an exception for every organiser the canton founded, and čl. 35 was
  left out. The text turns on what public funds finance, not on who founded the organiser: the budgets hold 'tekuće troškove poslovanja',
  and čl. 33 lets every organiser, a public one too, set and charge the costs those funds do not cover.
* ADU has no rule that funds the programme for residents, unlike the twins' cantons, so residence plays no part.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question not decided here.
-/

namespace BihLaw.Findings.Bih1249

/-- How the canton's primary school law čl. 5 bears on a child in the adult programme. -/
inductive Reading where
  | leftToAdultLaw
  | freeForEveryChild
  deriving DecidableEq, Repr

/-- A person in a programme of adult education in Kanton 10. -/
structure Participant where
  /-- The programme is one of primary education (ADU čl. 10 st. 2 tač. a). -/
  primaryProgramme : Bool
  /-- Completed months of life. -/
  ageMonths : Nat
  finishedPrimary : Bool
  /-- 'status učenika'. -/
  pupil : Bool
  /-- Public funds finance the costs of the person's place (ADU čl. 34 tač. b, čl. 35 tač. b, čl. 39 st. 1 tač. c). -/
  publicFunds : Bool
  /-- An employer, the employment service or another body in fact bears the costs. -/
  otherPayer : Bool
  /-- The costs of the person's place, in fening. -/
  cost : Nat
  deriving Repr

def frameworkSource : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article := "čl. 16 st. 5" }

def aduSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Narodne novine Hercegbosanske županije 1/17", article := article }

def primaryLawSource : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article := "čl. 5 st. 3" }

/-- Framework čl. 16 st. 5–6 (quoted above). Conditions: primary education; under 18. Compliant: nothing is paid. -/
def frameworkFree : Norm Participant Nat :=
  { source := frameworkSource
    scope := fun p => p.primaryProgramme = true ∧ p.ageMonths < 216
    deontic := .duty fun _ paid => paid = 0 }

/-- ADU čl. 39 st. 1 tač. c (quoted above): what public funds finance may not be collected from the participant. -/
def budgetPays : Exception Participant :=
  { source := aduSource "čl. 39 st. 1 tač. c"
    holds := fun p => p.publicFunds = true }

/-- Primary school law čl. 5 st. 3–4, on the reading that it reaches the adult programme. -/
def primaryLawFree (r : Reading) : Exception Participant :=
  { source := primaryLawSource
    holds := fun p => r = .freeForEveryChild ∧ p.primaryProgramme = true ∧ p.ageMonths < 216 }

/-- ADU čl. 33 st. 1 with čl. 19 st. 2 (quoted above). Conditions: a person who may be a participant (over 15 without primary
school, or over 18; not a pupil), whose costs no other payer bears. Allowed: that the participant pays up to the costs. -/
def participantPays (r : Reading) : Norm Participant Nat :=
  { source := aduSource "čl. 33 st. 1"
    scope := fun p => ((180 < p.ageMonths ∧ p.finishedPrimary = false) ∨ 216 < p.ageMonths) ∧ p.pupil = false ∧
      p.otherPayer = false
    exceptions := [budgetPays, primaryLawFree r]
    deontic := .permission fun p paid => paid ≤ p.cost }

/-- Every such participant under 18 in a primary programme, whose place costs anything that public funds do not
finance. -/
theorem collide_of (p : Participant) (hp : p.primaryProgramme = true) (hs : (participantPays .leftToAdultLaw).scope p)
    (ha : p.ageMonths < 216) (hf : p.publicFunds = false) (hc : 0 < p.cost) :
    Collide frameworkFree (participantPays .leftToAdultLaw) p := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hp, ha⟩, ⟨hs, ?_⟩, p.cost, Nat.le_refl _, ?_⟩
  · intro e he
    simp only [participantPays, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact fun h => Bool.noConfusion (hf.symm.trans h)
    · exact fun h => Reading.noConfusion h.1
  · intro h
    have h' : p.cost = 0 := h
    omega

/-- Witness: a person of 16 who left school in the eighth class enrols in Livno in primary education for adults with a
registered organiser. No public funds finance the place and no one else pays; the place costs 500 KM (an assumed figure; any does). -/
def witness : Participant :=
  { primaryProgramme := true, ageMonths := 195, finishedPrimary := false, pupil := false, publicFunds := false,
    otherPayer := false, cost := 50000 }

/-- The cantonal law lets the child be charged; the framework law makes the child's primary education free. Different legal orders
and no deferring clause: genuine, on the reading that the adult programme is left to the adult education law. -/
theorem conflict : GenuineConflict frameworkFree (participantPays .leftToAdultLaw) :=
  ⟨witness, collide_of witness rfl ⟨Or.inl ⟨by decide, rfl⟩, rfl, rfl⟩ (by decide) rfl (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The other reading: the canton's own primary school law makes the programme free for children, and nothing collides. -/
theorem no_collision_primaryLaw (p : Participant) : ¬ Collide frameworkFree (participantPays .freeForEveryChild) p := fun h =>
  not_collide_of_defeated_right
    ⟨primaryLawFree .freeForEveryChild, List.mem_cons_of_mem _ (List.mem_singleton.mpr rfl), rfl, h.1.1⟩ h

/-- Control: public funds finance the costs of the place. -/
theorem no_collision_public_funds (r : Reading) (p : Participant) (h : p.publicFunds = true) :
    ¬ Collide frameworkFree (participantPays r) p :=
  not_collide_of_defeated_right ⟨budgetPays, List.mem_cons_self _ _, h⟩

/-- Control: another payer bears the costs. -/
theorem no_collision_other_payer (r : Reading) (p : Participant) (h : p.otherPayer = true) :
    ¬ Collide frameworkFree (participantPays r) p :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.2)

/-- Control: from 18 on the framework law promises nothing. -/
theorem no_collision_of_age (r : Reading) (p : Participant) (h : 216 ≤ p.ageMonths) :
    ¬ Collide frameworkFree (participantPays r) p :=
  fun ⟨ha, _, _⟩ => absurd ha.1.2 (Nat.not_lt_of_le h)

end BihLaw.Findings.Bih1249

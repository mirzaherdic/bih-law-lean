import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0486: a company under a field inspection asks the Tax Administration how an expense it booked last year is treated, the expense being among those the inspection examines: the Tax Administration must answer (Zakon o Poreznoj upravi FBiH čl. 96 st. 1) vs no specific opinion may be issued while the inspection is pending (Pravilnik o mišljenjima Porezne uprave čl. 24 st. 3 tač. b)

Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10,
27/12, 7/13, 71/14, 91/15, 44/22; consolidation in `corpus/`) and the Federal Minister of Finance's Pravilnik o
mišljenjima Porezne uprave (Službene novine Federacije BiH 32/24, 67/24; 67/24 only replaced the form ZM), adopted under
čl. 96 st. 2 of the law. Formalized in MH-610.

Dates. The rulebook entered into force the day after its publication and applies from 1 June 2024 (čl. 36); its text is
32/24 word for word (67/24 changes no word of it). It repealed the 54/03 rulebook (čl. 35). Law čl. 96 is read in the
consolidation (the 44/22 amendment only inserted words into čl. 2 st. 1, MH-599). The witness is in 2025.

The texts, read whole (the rulebook has 36 articles).
* Law čl. 96 st. 1: 'Porezna uprava dužna je, na zahtjev poreznih obveznika, davati mišljenja i odgovore na pitanja u
  vezi sa primjenom propisa kojima se reguliraju porezi, doprinosi i takse, a za čiju naplatu i kontrolu je nadležna.'
  St. 2: 'Način i postupak davanja mišljenja iz prethodnog stava propisat će ministar podzakonskim aktom …'.
* Law čl. 7 st. 1 lists among the Tax Administration's duties and rights to inform taxpayers of taxes and procedures
  (alineja 10) and to issue opinions and interpretations in line with the Ministry's positions (alineja 28); čl. 95
  st. 3: the Ministry's bylaws 'ne mogu biti u suprotnosti sa poreznim zakonima'. Čl. 2 st. 1 gives the law's own
  provisions on, among others, 'porezna mišljenja' priority over other laws; it does not order the law against its
  bylaw and decides nothing here.
* Rulebook čl. 1 st. 1: it regulates 'način i postupak davanja mišljenja i odgovora' on the application of the tax
  regulations. Čl. 4: the legal basis of the Tax Administration's opinion is law čl. 7 alineja 28, of its answer
  alineja 9. Čl. 6 lists three kinds: the advance opinion (st. 1: on 'transakcije koja se nije dogodila'), the general
  opinion (st. 2: 'stav Federalnog ministarstva'), the specific opinion (st. 3: for one taxpayer, also on transactions
  'koje su se dogodile'). Čl. 24 st. 1: the Tax Administration issues a specific opinion on the taxpayer's request;
  st. 2: it 'predstavlja odgovor Porezne uprave koji je informativnog karaktera'; st. 3: 'Specifično porezno mišljenje
  ne može biti izdato ako: … b) je u toku ili inspekcijski nadzor ili postupak pred drugostepenim organom ili sudom.'
  Čl. 25 is headed 'Podnošenje zahtjeva za odgovor'. Čl. 28 st. 1 and 4: before drafting, the section checks whether an
  inspection or appeal or court case 'koje se odnose na pitanje za koje se traži mišljenje' is pending, and if so the
  requester is told the request will not be considered. Čl. 16 st. 1 and čl. 17 st. 1 tač. a and b: an advance opinion
  only before the transaction, and not on the subject of a started inspection or assessment. Čl. 31 st. 1: the general
  opinion is asked by the Tax Administration ('se može obratiti Ministarstvu'), not by the taxpayer.

Readings the proof rests on.
* **The reach of law čl. 96 (`Reading`).** Read as written (`Reading.literal`), st. 1 is a duty ('dužna je') owed on
  each taxpayer's request on the application of the tax regulations, and st. 2 delegates the manner and procedure
  ('način i postupak') of giving the opinion, not grounds for refusing it. Read broadly (`Reading.procedureIncludesBars`),
  'način i postupak' takes in admissibility conditions, so a pending proceeding on the question is a case the law itself
  leaves to the bylaw; then nothing collides (`no_collision_on_procedureIncludesBars`). The bar serves an evident purpose
  (not to prejudge a pending inspection), but the law states no such exception. The module proves the conflict on
  `Reading.literal`.
* The answer the law requires is given in one of the rulebook's forms (čl. 1 st. 1: the rulebook regulates how opinions
  and answers are given; čl. 4, 6, 24 st. 2, 25). On a question about a transaction that has happened, the only form open
  to the taxpayer is the specific opinion: an advance opinion is by definition on a transaction that has not happened
  (čl. 6 st. 1, čl. 16 st. 1, čl. 17 st. 1 tač. a, and for the subject of an inspection also čl. 17 st. 1 tač. b), and the
  general opinion is the Ministry's, on the Tax Administration's initiative (čl. 6 st. 2, čl. 31). So on such a question
  the law's duty is met only by a specific opinion. (On a question about a planned transaction, an advance opinion would
  also meet it; then čl. 17 st. 1 tač. b and čl. 24 st. 3 tač. b bar both forms together, three norms that are not
  modelled here.)
* Čl. 24 st. 3 tač. b, read with čl. 28 st. 1 and 4, bars a specific opinion where the inspection, appeal or court case
  concerns the question asked; the witness is such a case, so the narrower reading of tač. b does not remove it.

Modelling choices.
* Situation: a taxpayer's request on the application of tax regulations within the Tax Administration's competence;
  whether it concerns a transaction that has happened; whether an inspection, an appeal or a court case on that question
  is pending; whether the request is one decided under the freedom of access to information act (čl. 24 st. 3 tač. a,
  left out of the witness). Conduct: whether the Tax Administration gives a specific opinion and whether it gives an
  advance opinion.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0486

/-- How law čl. 96 is read. -/
inductive Reading where
  /-- As written: a duty to answer each request; the bylaw sets manner and procedure only. -/
  | literal
  /-- 'Način i postupak' includes admissibility bars such as a pending proceeding on the question. -/
  | procedureIncludesBars
  deriving Repr, DecidableEq

/-- A taxpayer's request for an opinion or answer. -/
structure Request where
  /-- A taxpayer asks, on the application of tax regulations within the Tax Administration's competence (law čl. 96 st. 1; rulebook čl. 24 st. 1). -/
  taxpayerAsks : Bool
  /-- The question concerns a transaction that has happened. -/
  pastTransaction : Bool
  /-- An inspection, an appeal before the second-instance body or a court case on that question is pending (rulebook čl. 24 st. 3 tač. b, čl. 28 st. 1). -/
  proceedingPending : Bool
  deriving Repr

/-- What the Tax Administration does with the request. -/
structure Reply where
  /-- It issues a specific tax opinion (rulebook čl. 6 st. 3, čl. 24). -/
  specificOpinion : Bool
  /-- It issues an advance tax opinion (rulebook čl. 6 st. 1, čl. 7). -/
  advanceOpinion : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o mišljenjima Porezne uprave",
    gazette := "Službene novine Federacije BiH 32/24, 67/24", article }

/-- On `Reading.procedureIncludesBars`, a pending proceeding on the question is a bar the law leaves to the bylaw. -/
def barDelegated (r : Reading) : Exception Request :=
  { source := lawSrc "čl. 96 st. 2 (read as delegating admissibility bars)",
    holds := fun s => r = .procedureIncludesBars ∧ s.proceedingPending = true }

/-- An answer in a form open to the question: a specific opinion, or an advance opinion where the transaction has not
happened (rulebook čl. 6 st. 1 and 3, čl. 16 st. 1). -/
def answers (s : Request) (c : Reply) : Prop :=
  c.specificOpinion = true ∨ (s.pastTransaction = false ∧ c.advanceOpinion = true)

/-- Law čl. 96 st. 1: "Porezna uprava dužna je, na zahtjev poreznih obveznika, davati mišljenja i odgovore na pitanja
u vezi sa primjenom propisa kojima se reguliraju porezi, doprinosi i takse, a za čiju naplatu i kontrolu je nadležna."

Conditions encoded: a taxpayer's request on the application of the tax regulations within the Tax Administration's
competence. Compliant: it answers, in a form open to the question (`answers`). Exception: on
`Reading.procedureIncludesBars`, a pending proceeding on the question. -/
def mustAnswer (r : Reading) : Norm Request Reply :=
  { source := lawSrc "čl. 96 st. 1"
    scope := fun s => s.taxpayerAsks = true
    exceptions := [barDelegated r]
    deontic := .duty answers }

/-- Rulebook čl. 24 st. 3 tač. b (with čl. 28 st. 1): "Specifično porezno mišljenje ne može biti izdato ako: … b) je u
toku ili inspekcijski nadzor ili postupak pred drugostepenim organom ili sudom."

Conditions encoded: a taxpayer's request, and an inspection, appeal or court case on the question pending. Compliant:
no specific opinion is issued. -/
def noSpecificWhilePending : Norm Request Reply :=
  { source := rulebookSrc "čl. 24 st. 3 tač. b"
    scope := fun s => s.taxpayerAsks = true ∧ s.proceedingPending = true
    deontic := .duty fun _ c => c.specificOpinion = false }

/-- Witness: a request about a transaction that has happened, while an inspection on that question is pending. -/
def witness : Request :=
  { taxpayerAsks := true, pastTransaction := true, proceedingPending := true }

theorem mustAnswer_applies_literal {s : Request} (h : (mustAnswer .literal).scope s) :
    (mustAnswer .literal).applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [mustAnswer, List.mem_singleton] at he
  subst he
  intro ⟨hr, _⟩
  exact Reading.noConfusion hr

theorem collide : Collide (mustAnswer .literal) noSpecificWhilePending witness := by
  refine ⟨mustAnswer_applies_literal rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro c ⟨ha, hn⟩
  simp only [answers, witness] at ha hn
  rcases ha with h | ⟨h, _⟩
  · rw [h] at hn; exact Bool.noConfusion hn
  · exact Bool.noConfusion h

/-- The witness in words: a company in Mostar is under a field inspection of its 2024 profit tax, which examines,
among other things, the consultancy fees it booked in 2024. In March 2025 it asks the Odsjek za porezna mišljenja in
writing whether those fees are a recognised expense under the profit tax regulations. Law čl. 96 st. 1: the Tax
Administration must answer the request. The fees were booked, so only a specific opinion can answer (an advance opinion
is on a transaction that has not happened; the general opinion is the Ministry's). Rulebook čl. 24 st. 3 tač. b: while
the inspection on the question is pending, no specific opinion may be issued. Answering and not issuing cannot both be
done. The rulebook is a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the
law). -/
theorem conflict : GenuineConflict (mustAnswer .literal) noSpecificWhilePending :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On `Reading.procedureIncludesBars` nothing collides: the law leaves the pending case to the bylaw. -/
theorem no_collision_on_procedureIncludesBars (s : Request) :
    ¬ Collide (mustAnswer .procedureIncludesBars) noSpecificWhilePending s := by
  intro ⟨⟨_, hall⟩, ⟨⟨_, hp⟩, _⟩, _⟩
  exact hall (barDelegated .procedureIncludesBars) (List.mem_singleton.mpr rfl) ⟨rfl, hp⟩

/-- Control: with no proceeding pending on the question, the rulebook's bar does not apply. -/
theorem no_collision_if_nothing_pending (r : Reading) (s : Request) (h : s.proceedingPending = false) :
    ¬ Collide (mustAnswer r) noSpecificWhilePending s := by
  intro ⟨_, ⟨⟨_, hp⟩, _⟩, _⟩
  rw [h] at hp
  exact Bool.noConfusion hp

/-- Control: on a question about a planned transaction, an advance opinion meets the law and not this bar (whether
čl. 17 st. 1 tač. b closes that route too is a third norm, not modelled). -/
theorem no_collision_if_planned (r : Reading) (s : Request) (h : s.pastTransaction = false) :
    ¬ Collide (mustAnswer r) noSpecificWhilePending s := by
  intro ⟨_, _, hc⟩
  exact hc ⟨false, true⟩ ⟨Or.inr ⟨h, rfl⟩, rfl⟩

end BihLaw.Findings.Bih0486

import BihLaw.Defects

/-!
# BIH-2484: two civil servants of the institution in the selection commission (state Zakon o državnoj službi čl. 24 st. 2), where the institution has none or one

Zakon o državnoj službi u institucijama Bosne i Hercegovine (Službeni glasnik BiH 12/02, 19/02 to 18/24; an unofficial consolidation to
93/17, with 18/24 applied in `corpus/`). Formalized in MH-1858.

* Čl. 24 st. 1: 'Agencija imenuje posebne komisije za izbor …'
* Čl. 24 st. 2: 'Na način utvrđen podzakonskim aktima, komisiju za izbor sačinjava pet članova, od kojih su dva člana državni službenici
  iz institucije na koju se javni konkurs odnosi i koji imaju akademsko i profesionalno iskustvo u oblastima obuhvaćenim procesom javnog
  konkursa, dok se ostala tri člana imenuju s liste eksperata koju utvrdi Agencija.'
* Čl. 24 st. 6 (18/24 čl. 8): 'Kada institucija nema na raspolaganju jednog ili oba državna službenika iz stava 2. ovog člana, u komisiju za
  izbor sekretara s posebnim zadatkom koji rukovodi samostalnom upravnom organizacijom institucija uz saglasnost Agencije predlaže
  rukovodećeg državnog službenika iz drugih institucija.'
* Čl. 25 st. 2 (18/24 čl. 9): 'U slučaju ostavke člana komisije za izbor … U slučaju imenovanja novog člana komisije za izbor iz institucije
  na koju se javni konkurs odnosi, a institucija ne može osigurati novog člana …, Agencija imenuje novog člana s liste eksperata.'
* Čl. 60 st. 5: 'Agencija je dužna, najkasnije 15 dana od dana prijema operacionog plana kadrovskog popunjavanja novoosnovane institucije,
  objaviti prvi javni konkurs za popunu odnosne institucije.'

**Why the case is real.** A new institution gets its first competition by law (čl. 60 st. 5), before it has staff. Transfers may come first
(čl. 19 st. 2, 32), but a competition follows exactly where they are not possible (čl. 19 st. 3). `available` counts whoever the institution
has when the commission is appointed, transferred servants included. The law also knows institutions that have 'samo rukovodioca'
(čl. 30 st. 5): the head, a secretary with a special task, is one civil servant at most (`impossible_with_head_only`).

**The reading.** The two exceptions of 18/24 are taken as written. The lawmaker saw the shortage and gave a substitute for one kind of post and for
one event only. If st. 6 is applied by analogy to every post, the duty can always be met or does not apply (`meetable_by_analogy`): the
finding's doubt. The bylaws of 'na način utvrđen podzakonskim aktima' are not in `corpus/`; they lay down the manner and cannot change
the numbers of the law.
-/

namespace BihLaw.Findings.Bih2484

open BihLaw

/-- A selection commission to be appointed for a public competition for a civil service post in an institution of BiH. -/
structure Situation where
  /-- the competition is a public one for a post of a civil servant in an institution (čl. 1 st. 1, 19 st. 3) -/
  publicCompetition : Bool
  /-- civil servants of that institution with academic and professional experience in the fields of the competition, at the
  time the commission is appointed -/
  available : Nat
  /-- the post is that of a secretary with a special task who heads an independent administrative organisation (čl. 24 st. 6) -/
  headOfOrganisation : Bool
  /-- a new member is appointed because one resigned (čl. 25 st. 2) -/
  afterResignation : Bool

/-- The commission the Agency appoints, by where its members come from. -/
structure Commission where
  /-- qualified civil servants of the institution -/
  own : Nat
  /-- members from the Agency's list of experts -/
  experts : Nat
  /-- anyone else, a civil servant of another institution for example -/
  others : Nat

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24",
    article }

/-- Čl. 24 st. 6 (quoted above): one or both servants are missing, and the post is that of a secretary with a special task who heads
an independent administrative organisation. -/
def substitute : Exception Situation :=
  { source := src "čl. 24 st. 6", holds := fun s => s.available < 2 ∧ s.headOfOrganisation = true }

/-- Čl. 25 st. 2 (quoted above): a member resigned, and the institution cannot provide a new one. -/
def replacement : Exception Situation :=
  { source := src "čl. 25 st. 2", holds := fun s => s.available < 2 ∧ s.afterResignation = true }

/-- What čl. 24 st. 2 asks: five members, two of them qualified civil servants of the institution and the other three from the list of
experts. No more of the institution's servants can be appointed than it has. -/
def composed (s : Situation) (c : Commission) : Prop :=
  c.own + c.experts + c.others = 5 ∧ c.own = 2 ∧ c.experts = 3 ∧ c.own ≤ s.available

/-- Čl. 24 st. 2 with st. 1 (quoted above), addressed to the Agency.

Condition encoded: a public competition for a civil service post in an institution. Exceptions: čl. 24 st. 6 and čl. 25 st. 2. That the
institution has two such servants is no condition of st. 2: st. 6 shows that the duty also governs where one or both are missing.
Čl. 32a st. 2 c) refers to čl. 24 for institutions founded by a transfer of competence and adds no other composition. -/
def commission : Norm Situation Commission :=
  { source := src "čl. 24 st. 2",
    scope := fun s => s.publicCompetition = true,
    exceptions := [substitute, replacement],
    deontic := .duty composed }

/-- For every other post and with no resignation, fewer than two qualified servants make the duty impossible. -/
theorem impossible_below_two (s : Situation) (hp : s.publicCompetition = true) (ha : s.available < 2)
    (hh : s.headOfOrganisation = false) (hr : s.afterResignation = false) : ImpossibleDutyAt commission s := by
  refine ⟨⟨hp, ?_⟩, ?_⟩
  · intro e he h
    simp only [commission, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact absurd (hh.symm.trans h.2) (by decide)
    · exact absurd (hr.symm.trans h.2) (by decide)
  · intro c hc
    have h1 : c.own = 2 := hc.2.1
    have h2 : c.own ≤ s.available := hc.2.2.2
    omega

/-- The witness: a newly founded institution without a civil servant; the Agency has published its first competition within 15 days
of the staffing plan (čl. 60 st. 5), for a post of expert adviser, and appoints the commission. -/
def witness : Situation :=
  { publicCompetition := true, available := 0, headOfOrganisation := false, afterResignation := false }

/-- The duty governs the witness and no commission meets it: two members must come from an institution that has no civil servant. -/
theorem defect : ImpossibleDuty commission :=
  ⟨witness, impossible_below_two witness rfl (by decide) rfl rfl⟩

/-- The same where the institution has its head only. -/
theorem impossible_with_head_only : ImpossibleDutyAt commission { witness with available := 1 } :=
  impossible_below_two _ rfl (by decide) rfl rfl

/-- Control: with two qualified servants of the institution the commission can be composed. -/
theorem met_with_two (s : Situation) (h : 2 ≤ s.available) : ¬ ImpossibleDutyAt commission s :=
  fun hi => hi.2 ⟨2, 3, 0⟩ ⟨rfl, rfl, rfl, h⟩

/-- Control: for the head of an independent administrative organisation st. 6 takes the case out. -/
theorem not_for_head : ¬ ImpossibleDutyAt commission { witness with headOfOrganisation := true } :=
  not_impossibleDutyAt_of_defeated
    ⟨substitute, by simp [commission], by simp [substitute, witness]⟩

/-- The reading not taken: st. 6 by analogy for every post. -/
def commissionByAnalogy : Norm Situation Commission :=
  { commission with exceptions := [{ source := src "čl. 24 st. 6", holds := fun s => s.available < 2 }] }

theorem meetable_by_analogy : ¬ ImpossibleDuty commissionByAnalogy := by
  rintro ⟨s, ha, hc⟩
  have h : ¬ s.available < 2 := ha.2 _ (List.mem_singleton.mpr rfl)
  exact hc ⟨2, 3, 0⟩ ⟨rfl, rfl, rfl, Nat.le_of_not_lt h⟩

end BihLaw.Findings.Bih2484

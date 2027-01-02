import BihLaw.Defeasible

/-!
# BIH-2541, second formalization (MH-3979)

Written from the claim and the articles alone. The Council of Ministers' decision of 2009 lets the Council set the monthly allowance of a
member of a board or working body up to two, one and a half or one average net salary in BiH of the year before (čl. 4 st. 1, čl. 6). The
state pay law, since 88/15 (in force 25 November 2015), caps the monthly allowance at one pay base (čl. 39 st. 4).

What the result rests on:

* **The decision gives a power up to its limit**, not only a limit: čl. 6 has the Council set the amount and čl. 4 says how far it may go.
  Read as a bare limit, two limits stand side by side and nothing collides (`no_collision_if_bare_limit`).
* **The base is lower than the average net salary.** Čl. 7 st. 1 only asks for a base of at least half the average; the clash is there for
  each class whenever the class's limit is above the base (`clash_of_lt`). The base of 2026 is 690,86 KM. The average net salary of 2025 in the
  witness, 1.500,00 KM, is an assumed figure (the corpus has no statistics).
* **Čl. 57a orders the bylaws to be aligned within 90 days**; it does not say that an unaligned one stops applying.
* **A bylaw against a law**: no rule reconciles them (`unsettled_of_rank_ne`), and the decision has no clause that gives way.
-/

namespace BihLaw.Findings.Bih2541CrossCheck

/-- The classes of bodies of čl. 1 of the decision, items a) to e). -/
inductive Body where
  /-- a) formed and appointed as a law regulates -/
  | byLaw
  /-- b) formed and appointed as a decision of the Council of Ministers regulates -/
  | byCouncilDecision
  /-- c) members not employed in the institutions, on concrete projects, formed by the Council on an institution head's proposal -/
  | project
  /-- d) selection committees for recruitment -/
  | recruitment
  /-- e) bodies an institution head appoints under special laws for continuous work -/
  | continuous
  deriving Repr, DecidableEq

/-- The limit of čl. 4 st. 1 in halves of the average net salary; item d) sets none (it goes by the number of candidates). -/
def halves : Body → Option Nat
  | .byLaw => some 4
  | .byCouncilDecision => some 3
  | .project => some 2
  | .continuous => some 2
  | .recruitment => none

/-- The monthly allowance of one member of one body. Amounts in fening. -/
structure Situation where
  /-- The body is one of the institutions financed from the budget of the institutions of BiH (law čl. 1, 2 tač. a). -/
  budgetInstitution : Bool
  /-- A working body of the Parliamentary Assembly, whose allowance its own commission sets (law čl. 39 st. 2). -/
  parliamentary : Bool
  body : Body
  /-- The Commission to Preserve National Monuments, the board of the Indirect Taxation Authority or the judicial examination commission
  (decision čl. 7). -/
  exemptBody : Bool
  /-- Employed in an institution paid from a public budget and working in the body during working hours (law čl. 39 st. 3). -/
  employedAndInWorkingHours : Bool
  /-- The average net salary paid in BiH in the year before. -/
  averageNet : Nat
  /-- The pay base for employees of the institutions. -/
  payBase : Nat
  deriving Repr, DecidableEq

def payLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article }

def boardDecision (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Odluka o kriterijima za utvrđivanje novčane naknade za rad u upravnim odborima, nadzornim i drugim odborima i drugim radnim tijelima iz nadležnosti institucija Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 19/09, 10/12", article }

/-- Čl. 7 (as replaced by 10/12): "Odredbe ove Odluke se ne primjenjuju na Komisiju za očuvanje nacionalnih spomenika BiH, Upravni odbor Uprave
za indirektno oporezivanje BiH i Komisiju za polaganje pravosudnog ispita na nivou Bosne i Hercegovine." -/
def exemptBodies : Exception Situation :=
  { source := boardDecision "čl. 7", holds := fun s => s.exemptBody = true }

/-- Law čl. 39 st. 3: members employed in institutions financed from public budgets "nemaju pravo na naknadu za rad u takvim tijelima koji
obavljaju tokom radnog vremena". It takes the case out of the decision's power. -/
def noAllowance : Exception Situation :=
  { source := payLaw "čl. 39 st. 3", holds := fun s => s.employedAndInWorkingHours = true }

/-- The amounts of čl. 4 st. 1: "u mjesečnom iznosu koji ne može biti veći od" two (a), one and a half (b) or one (c, e) "prosječne neto
plaće isplaćene u BiH u prethodnoj godini". -/
def within (s : Situation) (amount : Nat) : Prop :=
  match halves s.body with
  | some k => 2 * amount ≤ k * s.averageNet
  | none => False

/-- Čl. 6 st. 1: "Visinu novčane naknade … iz člana 1. stava (1) tačke a) i b) utvrđuje Vijeće ministara BiH posebnim aktom"; st. 2 the same for
c), d) and e) on the institution head's proposal. With čl. 4 st. 1: the Council may set, and the member be paid, any amount up to the class's
limit. The parliamentary bodies are not the Council's (law čl. 39 st. 2). -/
def allowanceUpTo : Norm Situation Nat :=
  { source := boardDecision "čl. 4 st. 1 tač. a, b, c; čl. 6", enacted := 20090205
    scope := fun s => s.budgetInstitution = true ∧ s.parliamentary = false ∧ halves s.body ≠ none
    exceptions := [exemptBodies, noAllowance]
    deontic := .permission within }

/-- Čl. 39 st. 4: "Mjesečna naknada za rad u upravnim odborima, nadzornim i drugim radnim tijelima može iznositi maksimalno do visine osnovice za
obračun plaće zaposlenim u institucijama Bosne i Hercegovine." Čl. 1: institutions financed from the budget. In force 25 November 2015
(88/15). -/
def atMostOneBase : Norm Situation Nat :=
  { source := payLaw "čl. 39 st. 4", enacted := 20151125
    scope := fun s => s.budgetInstitution = true
    deontic := .duty fun s amount => amount ≤ s.payBase }

theorem unsettled : ¬ Settled allowanceUpTo atMostOneBase ∧ ¬ Settled atMostOneBase allowanceUpTo :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem allowance_applies {s : Situation} (h : allowanceUpTo.scope s) (he : s.exemptBody = false)
    (hw : s.employedAndInWorkingHours = false) : allowanceUpTo.applies s := by
  refine ⟨h, ?_⟩
  intro e hm hs
  simp only [allowanceUpTo, List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl
  · simp [exemptBodies, he] at hs
  · simp [noAllowance, hw] at hs

/-- The two contents clash for every class whose limit is above the pay base. -/
theorem clash_of_lt (s : Situation) (k : Nat) (hk : halves s.body = some k) (h : 2 * (s.payBase + 1) ≤ k * s.averageNet) :
    Deontic.Clash allowanceUpTo.deontic atMostOneBase.deontic s := by
  refine ⟨s.payBase + 1, ?_, ?_⟩
  · show within s _
    simp only [within, hk]
    exact h
  · show ¬ (s.payBase + 1 ≤ s.payBase)
    omega

/-- A member from outside the public service, in 2026, of a body of the given class: base 690,86 KM, average net salary of 2025 taken as
1.500,00 KM. -/
def witness (b : Body) : Situation :=
  { budgetInstitution := true, parliamentary := false, body := b, exemptBody := false, employedAndInWorkingHours := false
    averageNet := 150000, payBase := 69086 }

theorem genuineAt (b : Body) (hb : b ≠ .recruitment) : GenuineConflictAt allowanceUpTo atMostOneBase (witness b) := by
  refine ⟨⟨allowance_applies ⟨rfl, rfl, ?_⟩ rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, unsettled⟩
  · cases b <;> first | exact absurd rfl hb | (intro h; cases h)
  · cases b
    · exact clash_of_lt _ 4 rfl (by decide)
    · exact clash_of_lt _ 3 rfl (by decide)
    · exact clash_of_lt _ 2 rfl (by decide)
    · exact absurd rfl hb
    · exact clash_of_lt _ 2 rfl (by decide)

/-- A member, not employed in the public service, of a board formed under a law: in 2026 the decision lets the Council set up to two average
net salaries a month, 3.000,00 KM, and the law at most 690,86 KM. Both articles speak of the monthly allowance for work in such a board. -/
theorem conflict : GenuineConflict allowanceUpTo atMostOneBase := ⟨witness .byLaw, genuineAt _ (by decide)⟩

/-- The same for item b), one and a half average salaries. -/
theorem conflict_b : GenuineConflictAt allowanceUpTo atMostOneBase (witness .byCouncilDecision) := genuineAt _ (by decide)

/-- The same for item c), one average salary. -/
theorem conflict_c : GenuineConflictAt allowanceUpTo atMostOneBase (witness .project) := genuineAt _ (by decide)

/-- The law is the norm to apply. -/
theorem law_prevails (b : Body) (hb : b ≠ .recruitment) : Prevails atMostOneBase allowanceUpTo (witness b) :=
  (superior_beats_posterior (a := atMostOneBase) (b := allowanceUpTo) rfl (by decide) (fun h => h) (fun h => h) (genuineAt b hb).1.2.1 (genuineAt b hb).1.1).2

/-- Control: čl. 4 read as a bare limit. -/
def bareLimit : Norm Situation Nat := { allowanceUpTo with deontic := .duty within }

/-- Control: two limits never clash; the lower one (here even nothing) keeps both. -/
theorem no_collision_if_bare_limit (s : Situation) : ¬ Collide bareLimit atMostOneBase s := by
  rintro ⟨⟨⟨_, _, hk⟩, _⟩, _, h⟩
  refine h 0 ⟨?_, Nat.zero_le _⟩
  show within s 0
  have hk' : halves s.body ≠ none := hk
  unfold within
  cases hh : halves s.body with
  | none => exact absurd hh hk'
  | some k => simp

end BihLaw.Findings.Bih2541CrossCheck

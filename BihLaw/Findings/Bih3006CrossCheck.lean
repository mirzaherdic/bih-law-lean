import BihLaw.Defeasible

/-!
# BIH-3006, cross-check (MH-2373)

The seat of the national minorities in the Assembly of Kanton Sarajevo: one guaranteed (Ustav Kantona Sarajevo čl. 17
st. 2), or none beyond what the lists win, every seat being allotted by proportional representation (Izborni zakon BiH
čl. 13.1, 13.5 st. 1, 9.5).

Written from the articles in `corpus/` and the claim only.
-/

namespace BihLaw.Findings.Bih3006CrossCheck

/-- Ustav Kantona Sarajevo, the 1996 text with its amendments to 31/17 applied. -/
def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution
    act := "Ustav Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17"
    article := article }

/-- Izborni zakon Bosne i Hercegovine, consolidated to 24/24. -/
def electionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article := article }

/-- The body whose seats are allotted. The election law guarantees minority seats only in the last class (čl. 13.14). -/
inductive Body where
  | assemblyOfKantonSarajevo
  | otherCantonalAssembly
  | municipalOrCityCouncil
  deriving DecidableEq

structure Election where
  body : Body
  seats : Nat
  /-- How many seats go to members of national minorities when every seat is allotted by the quotients of čl. 9.5
  and within the lists by čl. 13.5 st. 4. -/
  minorityByQuotients : Nat

/-- How many of the seats are given to members of national minorities. -/
abbrev Allotment := Nat

/-- Čl. 17 st. 2: 'Pripadnicima nacionalnih manjina u Kantonu garantuje se jedno poslaničko mjesto u Skupštini, koje se
popunjava u skladu sa izbornim propisima.' The Assembly has 35 seats (st. 1). The guarantee is the constitution's own;
the election rules only say how the seat is filled, so no `yields` clause is read in them. At least one seat is the
weakest reading: a seat won on an ordinary list would do. -/
def cantonRule : Norm Election Allotment :=
  { source := cantonSource "čl. 17 st. 2"
    scope := fun e => e.body = .assemblyOfKantonSarajevo
    deontic := .duty fun _ n => 1 ≤ n }

/-- Čl. 13.1: 'Mandati za kantonalne skupštine … dodjeljuju se po sistemu proporcionalne zastupljenosti, u skladu s
odredbom člana 13.5'; čl. 13.5 st. 1: 'Raspodjela mandata za kantonalnu skupštinu … vrše se u skladu sa članom 9.5';
čl. 9.5 st. 2: 'dok se ne raspodijele svi mandati'. The guaranteed minority seats of čl. 13.14 (st. 14: 'prvo se
dodjeljuju garantirani mandati') are those of municipal and city councils: an exception that does not reach a canton. -/
def electionLawRule : Norm Election Allotment :=
  { source := electionSource "čl. 13.1; čl. 13.5 st. 1; čl. 9.5"
    scope := fun _ => True
    exceptions := [{ source := electionSource "čl. 13.14", holds := fun e => e.body = .municipalOrCityCouncil }]
    deontic := .duty fun e n => n = e.minorityByQuotients }

/-- No member of a national minority wins one of the 35 seats by the quotients. -/
def witness : Election := { body := .assemblyOfKantonSarajevo, seats := 35, minorityByQuotients := 0 }

theorem both_apply (e : Election) (h : e.body = .assemblyOfKantonSarajevo) :
    cantonRule.applies e ∧ electionLawRule.applies e := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, trivial, ?_⟩
  intro x hx
  simp only [electionLawRule, List.mem_singleton] at hx
  subst hx
  simp [h]

/-- Witness: an election for the Assembly in which no member of a national minority wins a seat on the lists. The
canton's constitution guarantees them one; the election law gives all 35 to the lists by their quotients. -/
theorem conflict : GenuineConflict cantonRule electionLawRule := by
  refine ⟨witness, ⟨(both_apply _ rfl).1, (both_apply _ rfl).2, ?_⟩, ?_⟩
  · intro n ⟨ha, hb⟩
    have ha' : 1 ≤ n := ha
    have hb' : n = 0 := hb
    rw [hb'] at ha'
    exact absurd ha' (by decide)
  · exact unsettled_of_order_ne (by simp [cantonRule, electionLawRule, cantonSource, electionSource]) id id

/-- Control: where a member of a minority wins a seat on the lists, both are met. -/
theorem no_collision_if_won (e : Election) (h : 1 ≤ e.minorityByQuotients) :
    ¬ Collide cantonRule electionLawRule e :=
  fun hc => hc.2.2 e.minorityByQuotients ⟨h, rfl⟩

/-- Control, the reading not taken: if 'u skladu sa izbornim propisima' made the guarantee itself give way to the election
law, the pair would be settled. -/
theorem settled_if_yields :
    Settled electionLawRule { cantonRule with yields := fun src => src.jurisdiction = .state } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, cantonRule, electionLawRule, cantonSource, electionSource])
  | posterior => exact absurd hp.1 (by simp [SameOrder, cantonRule, electionLawRule, cantonSource, electionSource])
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.1 (by simp [SameOrder, cantonRule, electionLawRule, cantonSource, electionSource])
    · exact absurd h.1 (by simp [cantonRule, cantonSource])
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3006CrossCheck

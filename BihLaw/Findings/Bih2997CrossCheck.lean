import BihLaw.Defeasible

/-!
# BIH-2997, cross-check (MH-2373)

Who calls and who conducts the elections for the Assembly of Kanton Sarajevo: the Assembly (Ustav Kantona
Sarajevo čl. 17 st. 3), or the Central Election Commission, with the election commissions and polling-station
committees (Izborni zakon BiH čl. 1.14 st. 2, 2.9 tač. 2.a, 2.1 st. 1).

Written from the articles in `corpus/` and the claim only.
-/

namespace BihLaw.Findings.Bih2997CrossCheck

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

/-- The body an election is elected to. -/
inductive Elected where
  | assemblyOfKantonSarajevo
  | other
  deriving DecidableEq

/-- Regular elections, and the three kinds of Poglavlje 14 of the election law. -/
inductive Kind where
  | regular
  | repeated
  | postponed
  | early
  deriving DecidableEq

structure Election where
  elected : Elected
  /-- 'neposrednim izborima' (canton čl. 17 st. 1; election law čl. 2.9 tač. 2.a). -/
  direct : Bool
  kind : Kind

inductive Body where
  | assembly
  | centralElectionCommission
  | commissionsAndPollingCommittees
  deriving DecidableEq

/-- One decision calls an election, and one set of bodies conducts it. -/
structure Handling where
  calledBy : Body
  conductedBy : Body

/-- Čl. 17 st. 3: 'Izbor poslanika u Skupštini provodi se sukladno izbornim propisima, s tim što izbore raspisuje i
provodi Skupština.' The election rules govern the rest; for calling and conducting the text departs from them
('s tim što'). So its reference to them is not a `yields` clause for these two points. St. 1: the elections are direct. -/
def cantonRule : Norm Election Handling :=
  { source := cantonSource "čl. 17 st. 3"
    scope := fun e => e.elected = .assemblyOfKantonSarajevo ∧ e.direct = true
    deontic := .duty fun _ h => h.calledBy = .assembly ∧ h.conductedBy = .assembly }

/-- Čl. 1.14 st. 2: 'Centralna izborna komisija BiH raspisuje izbore u skladu s ovim zakonom … osim ako odredbama
Poglavlja 14 ovog zakona nije drugačije određeno'; čl. 2.9 tač. 2.a: it 'donosi odluku o održavanju neposrednih izbora
u Bosni i Hercegovini, propisanih ovim zakonom'; čl. 2.1 st. 1: 'Organi nadležni za provedbu izbora su izborne
komisije i birački odbori.' Cantonal assemblies are in Poglavlje 13 (čl. 13.1, 13.3, 13.5), and čl. 1.1 and 1.14 st. 1
reach all levels of authority. The proviso on Poglavlje 14 is written as an exception. -/
def electionLawRule : Norm Election Handling :=
  { source := electionSource "čl. 1.14 st. 2; čl. 2.9 tač. 2.a; čl. 2.1 st. 1"
    scope := fun e => e.direct = true
    exceptions := [{ source := electionSource "čl. 1.14 st. 2 (Poglavlje 14)", holds := fun e => e.kind ≠ .regular }]
    deontic := .duty fun _ h =>
      h.calledBy = .centralElectionCommission ∧ h.conductedBy = .commissionsAndPollingCommittees }

def witness : Election := { elected := .assemblyOfKantonSarajevo, direct := true, kind := .regular }

theorem both_apply : cantonRule.applies witness ∧ electionLawRule.applies witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, rfl, ?_⟩
  intro e he
  simp only [electionLawRule, List.mem_singleton] at he
  subst he
  simp [witness]

/-- Witness: the regular direct elections for the Assembly of Kanton Sarajevo. The canton's constitution has the
Assembly call and conduct them, the election law the Central Election Commission and the election bodies. -/
theorem conflict : GenuineConflict cantonRule electionLawRule := by
  refine ⟨witness, ⟨both_apply.1, both_apply.2, ?_⟩, ?_⟩
  · intro h ⟨ha, hb⟩
    have := ha.1.symm.trans hb.1
    cases this
  · exact unsettled_of_order_ne (by simp [cantonRule, electionLawRule, cantonSource, electionSource]) id id

/-- Each of the two points collides alone: the calling, and the conducting. -/
theorem each_point_collides (h : Handling) :
    ¬ (h.calledBy = .assembly ∧ h.calledBy = .centralElectionCommission) ∧
    ¬ (h.conductedBy = .assembly ∧ h.conductedBy = .commissionsAndPollingCommittees) := by
  constructor <;> intro ⟨x, y⟩ <;> cases x.symm.trans y

end BihLaw.Findings.Bih2997CrossCheck

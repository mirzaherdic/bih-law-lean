import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2997: who calls and conducts the elections for the Assembly of Kanton Sarajevo: the Assembly (Ustav KS čl. 17 st. 3) vs the Central Election Commission and the election commissions (Izborni zakon BiH čl. 1.14 st. 2, 2.9 tač. 2.a, 2.1 st. 1)

Formalized in MH-2086. Recorded as `competence` in MH-2064; both texts lay down who does one and the same act, so it is a pair of duties.

Ustav Kantona Sarajevo, čl. 17 st. 3: 'Izbor poslanika u Skupštini provodi se sukladno izbornim propisima, s tim što izbore raspisuje i provodi
Skupština.'

Izborni zakon Bosne i Hercegovine:
* čl. 1.14 st. 2: 'Centralna izborna komisija BiH raspisuje izbore u skladu s ovim zakonom, obavještava sve nadležne organe na svim nivoima
  vlasti i javnost o datumu održavanja izbora najmanje 150 dana prije održavanja izbora, osim ako odredbama Poglavlja 14 ovog zakona nije
  drugačije određeno.' (st. 1: 'Izbori na svim nivoima vlasti u Bosni i Hercegovini …')
* čl. 2.9 tač. 2.a: 'donosi odluku o održavanju neposrednih izbora u Bosni i Hercegovini, propisanih ovim zakonom'
* čl. 2.1 st. 1: 'Organi nadležni za provedbu izbora su izborne komisije i birački odbori.'
* chapter 13 governs the elections of cantonal assemblies; čl. 14.3 st. 1, 5: the Commission calls and conducts early ones too.

Text of the cantonal Constitution: the Assembly's retyped copy, not a gazette page (first half of st. 3: Amendment XLIV, 6/13).

Modelling choices.
* Situation: an election of the Assembly, by kind. Conduct: the bodies whose act calls it, and the bodies that conduct it.
* **'S tim što' adds a rule of its own.** The first half sends to the election rules; the second departs from them on who calls and who
  conducts. So `yields` is not set. Read as leaving this to the election law as well, the state law would settle it (`settled_if_deferring`), but
  then the second half would say nothing.
* **One election is called by one body.** 'Raspisuje' names the body whose act calls the election. If each text only asked that its body
  also issue such an act, both could be met (`no_collision_if_both_may_call`).
* The reservation for chapter 14 is an `Exception`; there the Commission calls too, so it saves nothing for the Assembly.
-/

namespace BihLaw.Findings.Bih2997

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .constitution,
    act := "Ustav Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17",
    article }

/-- A provision of the state election law. -/
def election (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- The kinds of elections the law knows (čl. 1.14; chapter 14). -/
inductive Kind where
  | regular
  | repeated
  | postponed
  | early
  deriving Repr, DecidableEq

inductive Body where
  | assembly
  | centralCommission
  /-- The election commissions and polling station committees of čl. 2.1 st. 1, the Central Commission among them. -/
  | electionBodies
  deriving Repr, DecidableEq

/-- An election for the Assembly of the canton. -/
structure Election where
  kind : Kind
  deriving Repr, DecidableEq

/-- Who calls the election and who conducts it. -/
structure Handling where
  callers : List Body
  conductors : List Body
  deriving Repr, DecidableEq

/-- Ustav KS čl. 17 st. 3, second half (quoted above). Conditions encoded: none, every election of the Assembly. -/
def assemblyCallsAndConducts : Norm Election Handling :=
  { source := cantonal "čl. 17 st. 3"
    scope := fun _ => True
    deontic := .duty fun _ c => c.callers = [.assembly] ∧ c.conductors = [.assembly] }

/-- Izborni zakon čl. 1.14 st. 2 with čl. 2.9 tač. 2.a (quoted above). Conditions encoded: none, elections at every level; the reservation
for chapter 14 is the exception. -/
def commissionCalls : Norm Election Handling :=
  { source := election "čl. 1.14 st. 2"
    scope := fun _ => True
    exceptions := [{ source := election "čl. 1.14 st. 2 (Poglavlje 14)", holds := fun e => e.kind ≠ .regular }]
    deontic := .duty fun _ c => c.callers = [.centralCommission] }

/-- Izborni zakon čl. 2.1 st. 1 (quoted above). Conditions encoded: none. -/
def commissionsConduct : Norm Election Handling :=
  { source := election "čl. 2.1 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ c => c.conductors = [.electionBodies] }

/-- Witness: the regular election at the end of the Assembly's four years. -/
def regular : Election := { kind := .regular }

theorem commissionCalls_applies : commissionCalls.applies regular := by
  refine ⟨trivial, ?_⟩
  intro e he h
  simp only [commissionCalls, List.mem_singleton] at he
  subst he
  exact h rfl

/-- The regular election of the Assembly falls under both texts: the canton's has the Assembly call it, the state's the Central
Election Commission. -/
theorem conflict : GenuineConflict assemblyCallsAndConducts commissionCalls := by
  refine ⟨regular, ⟨Norm.applies_of_no_exceptions rfl trivial, commissionCalls_applies, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨ha, _⟩, hb⟩
  have hb : c.callers = [.centralCommission] := hb
  rw [ha] at hb
  exact absurd hb (by decide)

/-- The same for conducting it, in every kind of election. -/
theorem conflict_conduct : GenuineConflict assemblyCallsAndConducts commissionsConduct := by
  refine ⟨regular, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨_, ha⟩, hb⟩
  have hb : c.conductors = [.electionBodies] := hb
  rw [ha] at hb
  exact absurd hb (by decide)

/-- Čl. 17 st. 3 with 'sukladno izbornim propisima' read as governing the second half too. -/
def deferring : Norm Election Handling :=
  { assemblyCallsAndConducts with yields := fun src => src.act = "Izborni zakon Bosne i Hercegovine" }

/-- Control: on that reading the state law settles the pair. -/
theorem settled_if_deferring : Settled commissionCalls deferring := by
  refine ⟨⟨.express, rfl, .inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact nomatch (show Jurisdiction.canton "Sarajevo" = .state from h.1)
  | posterior => exact nomatch (show Jurisdiction.canton "Sarajevo" = .state from h.1)
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact nomatch (show Jurisdiction.canton "Sarajevo" = .state from h)
    · exact nomatch (show Jurisdiction.canton "Sarajevo" = .state from h)
    · exact h
  | express =>
    rcases h with h | ⟨h, _⟩ <;> exact h

/-- The two texts read as asking only that their body also issue an act calling the election. -/
def assemblyAlsoCalls : Norm Election Handling :=
  { assemblyCallsAndConducts with deontic := .duty fun _ c => .assembly ∈ c.callers }

def commissionAlsoCalls : Norm Election Handling :=
  { commissionCalls with deontic := .duty fun _ c => .centralCommission ∈ c.callers }

/-- Control: then two acts calling one election meet both. -/
theorem no_collision_if_both_may_call (e : Election) : ¬ Collide assemblyAlsoCalls commissionAlsoCalls e :=
  fun ⟨_, _, h⟩ => h { callers := [.assembly, .centralCommission], conductors := [] }
    ⟨List.mem_cons_self _ _, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)⟩

end BihLaw.Findings.Bih2997

import BihLaw.Defeasible

/-!
# BIH-3766, cross-check (MH-2564)

Who calls the elections of the National Assembly of Republika Srpska. Written from the claim and the articles, before the first
module was opened.
-/

namespace BihLaw.Findings.Bih3766CrossCheck

def ustavRs (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article }

def izborniZakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- The kinds of elections the two acts know: regular ones, and those of chapter 14 of the election law (repeated, postponed, early). -/
inductive Kind where
  | regular
  | repeated
  | postponed
  | early
  deriving DecidableEq

/-- The elected body whose elections are to be called. -/
inductive Elected where
  | nationalAssembly
  | presidentOfRepublic
  | other
  deriving DecidableEq

structure Situation where
  body : Elected
  /-- `early`: the body was dissolved or shortened its own term under the Constitution, so new elections are due. -/
  kind : Kind

/-- The conduct: the body whose decision calls the elections and fixes their day. -/
inductive Caller where
  | president
  | assembly
  | commission
  deriving DecidableEq

/-- Čl. 72 st. 5: 'U slučaju da Narodna skupština skrati svoj mandat ili bude raspuštena, izbori za novu Narodnu skupštinu moraju se održati u
roku od 60 dana … Izbore raspisuje predsjednik Republike.' -/
def presidentCalls : Norm Situation Caller where
  source := ustavRs "čl. 72 st. 5"
  scope s := s.body = .nationalAssembly ∧ s.kind = .early
  deontic := .duty fun _ c => c = .president

/-- Čl. 14.3 st. 1: 'Ako je neki izabrani organ raspušten, odnosno ako mu prestane mandat u skladu s ustavom i zakonom, Centralna izborna komisija
BiH donosi odluku o raspisivanju prijevremenih izbora kojom se utvrđuje tačan datum održavanja izbora.' 'U skladu s ustavom i zakonom' speaks of
how the mandate ended, not of who calls the elections, so it is a condition met here and no clause that gives way. 'Neki izabrani organ' is
any elected body. -/
def commissionCallsEarly : Norm Situation Caller where
  source := izborniZakon "čl. 14.3 st. 1"
  scope s := s.kind = .early
  deontic := .duty fun _ c => c = .commission

/-- Čl. 70 st. 1 (item 7): 'Narodna skupština: … raspisuje izbore za narodne poslanike i za predsjednika Republike'. Čl. 72 st. 5 gives early
elections of the Assembly to the President of the Republic: an exception. -/
def assemblyCalls : Norm Situation Caller where
  source := ustavRs "čl. 70 st. 1"
  scope s := s.body = .nationalAssembly ∨ s.body = .presidentOfRepublic
  exceptions := [{ source := ustavRs "čl. 72 st. 5", holds := presidentCalls.scope }]
  deontic := .duty fun _ c => c = .assembly

/-- Čl. 1.14 st. 2: 'Centralna izborna komisija BiH raspisuje izbore u skladu s ovim zakonom, … najmanje 150 dana prije održavanja izbora, osim ako
odredbama Poglavlja 14 ovog zakona nije drugačije određeno.' With st. 1 it covers 'izbori na svim nivoima vlasti'. Chapter 14 (repeated,
postponed and early elections) is the exception. -/
def commissionCalls : Norm Situation Caller where
  source := izborniZakon "čl. 1.14 st. 2"
  scope _ := True
  exceptions := [{ source := izborniZakon "čl. 14.1 st. 2, čl. 14.2 st. 3, čl. 14.3 st. 1", holds := fun s => s.kind ≠ .regular }]
  deontic := .duty fun _ c => c = .commission

/-- The National Assembly is dissolved. -/
def dissolved : Situation := { body := .nationalAssembly, kind := .early }

/-- The four years of the National Assembly run out. -/
def ordinary : Situation := { body := .nationalAssembly, kind := .regular }

/-- After the dissolution one decision is to call the elections. The Constitution of the entity gives it to the President of the Republic, the
election law to the Central Election Commission. -/
theorem conflict : GenuineConflict presidentCalls commissionCallsEarly := by
  refine ⟨dissolved, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by simp [presidentCalls, commissionCallsEarly, ustavRs, izborniZakon]) (fun h => h) (fun h => h)⟩
  intro c h
  exact Caller.noConfusion (Eq.trans (Eq.symm h.1) h.2)

/-- The same for regular elections: the National Assembly against the Commission. -/
theorem conflict_regular : GenuineConflict assemblyCalls commissionCalls := by
  refine ⟨ordinary, ⟨⟨Or.inl rfl, ?_⟩, ⟨trivial, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by simp [assemblyCalls, commissionCalls, ustavRs, izborniZakon]) (fun h => h) (fun h => h)⟩
  · simp [assemblyCalls, presidentCalls, ordinary]
  · simp [commissionCalls, ordinary]
  · intro c h
    exact Caller.noConfusion (Eq.trans (Eq.symm h.1) h.2)

/-- Control: if 'raspisuje' did not reserve the act, and only asked each body for a decision of its own, two decisions would meet both rules (here
the conduct is the set of bodies that decide). Not the reading taken: elections are called once, by an act that fixes their day (čl. 14.3 st. 1
'tačan datum'), and each text names one body for it. -/
theorem no_collision_if_both_may : ∃ callers : List Caller, Caller.president ∈ callers ∧ Caller.commission ∈ callers :=
  ⟨[.president, .commission], by simp, by simp⟩

/-- Control: the time limits are no part of the collision. A day 60 days or less after the decision is also within the 90 days of čl. 14.3 st. 2 and
the 30 to 90 of st. 3. -/
theorem time_limits_agree : ∃ d : Nat, d ≤ 60 ∧ d ≤ 90 ∧ 30 ≤ d := ⟨45, by omega⟩

end BihLaw.Findings.Bih3766CrossCheck

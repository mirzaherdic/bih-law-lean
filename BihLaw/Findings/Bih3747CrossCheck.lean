import BihLaw.Defeasible

/-!
# BIH-3747, second formalization (cross-check, MH-2558)

The conduct is the set of elected offices one person exercises at the same time.

* Election law of BiH, čl. 1.8 st. 4: "Jedno lice može obavljati najviše jednu neposredno izabranu javnu dužnost ili najviše jednu
  neposredno i jednu posredno izabranu dužnost, osim ako ovim zakonom nije drugačije regulirano. Nespojivo je istovremeno vršenje ovih
  funkcija sa vršenjem funkcija u izvršnim organima vlasti."
* Constitution of the Federation, čl. IV.A.8 st. 5: "U Domu naroda ne može vršiti funkciju delegata ni jedan zastupnik u Zastupničkom
  domu niti vijećnik općinskog vijeća." Amendment CXII (79/22) replaces st. 1 and 3 only.

Directly elected: a deputy of the House of Representatives (Constitution čl. IV.A.3 st. 1), a municipal councillor (čl. VI.3 st. 3), a
deputy of a cantonal assembly. Indirectly elected: a delegate of the House of Peoples, chosen by the cantonal assemblies (election law
čl. 10.10).

Delegates are chosen from the deputies of the cantonal assemblies 'ako drugačije nije predviđeno zakonom' (st. 1, Amendment CXII). Who
keeps the cantonal seat, takes a municipal one and stays a delegate holds two directly elected offices, which čl. 1.8 st. 4 does not
allow either. So the witness has given up the cantonal seat; neither text ends the mandate of a delegate for that (election law čl. 10.17,
10.18; čl. 1.8a st. 4 only ties the two mandates while one rests).

The result turns on how 'može obavljati najviše' is read: as a permission up to the maximum, or as a maximum only. Both are formalized.

Written from the articles in `corpus/`, without sight of the first module or the finding's explanation.
-/

namespace BihLaw.Findings.Bih3747CrossCheck

open BihLaw

/-- A person who was elected to offices, any of which the person may take up or give up. -/
structure Situation where
  /-- elected a delegate of the House of Peoples of the Federation -/
  electedDelegate : Bool
  /-- elected a delegate of the House of Peoples of BiH, for whom čl. 1.8 st. 2 and 3 have rules of their own -/
  electedStateDelegate : Bool
  deriving DecidableEq, Repr

/-- The offices exercised at the same time. -/
structure Conduct where
  delegate : Bool
  deputy : Bool
  councillor : Bool
  cantonalDeputy : Bool
  /-- an office in an executive body -/
  executive : Bool
  deriving DecidableEq, Repr

def Conduct.direct (c : Conduct) : Nat := c.deputy.toNat + c.councillor.toNat + c.cantonalDeputy.toNat

/-- Within čl. 1.8 st. 4: at most one directly elected office, with at most one indirectly elected one (the delegate's is the only one
here), and no executive office. -/
def WithinMaximum (c : Conduct) : Prop := c.direct ≤ 1 ∧ c.executive = false

def izborni : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article := "čl. 1.8 st. 4" }

def ustavFbih : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := "čl. IV.A.8 st. 5" }

/-- "osim ako ovim zakonom nije drugačije regulirano": čl. 1.8 st. 2 and 3 make a delegate of the House of Peoples of BiH choose. No
such rule exists for the Federation's House of Peoples. -/
def ownRule : Exception Situation where
  source := { izborni with article := "čl. 1.8 st. 2, 3" }
  holds s := s.electedStateDelegate = true

/-- Čl. 1.8 st. 4 read as a permission: 'Jedno lice može obavljati … jednu neposredno i jednu posredno izabranu dužnost'. It holds for
any person elected in BiH. The clause names 'ovim zakonom' only, so it yields to no other act. -/
def twoOffices : Norm Situation Conduct where
  source := izborni
  scope _ := True
  exceptions := [ownRule]
  deontic := .permission fun _ c => WithinMaximum c

/-- Čl. 1.8 st. 4 read as a maximum: nobody holds more, and whether someone may hold as much is not said. -/
def twoOfficesAtMost : Norm Situation Conduct :=
  { twoOffices with deontic := .duty fun _ c => WithinMaximum c }

/-- Čl. IV.A.8 st. 5. Condition: a delegate of the House of Peoples. Ban: to exercise that office as a deputy of the House of
Representatives or a municipal councillor. -/
def incompatible : Norm Situation Conduct where
  source := ustavFbih
  scope s := s.electedDelegate = true
  deontic := .duty fun _ c => c.delegate = true → c.deputy = false ∧ c.councillor = false

theorem unsettled : ¬ Settled twoOffices incompatible ∧ ¬ Settled incompatible twoOffices :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

def witness : Situation := ⟨true, false⟩

theorem applies_witness : twoOffices.applies witness :=
  ⟨trivial, fun e he => by
    simp only [twoOffices, List.mem_singleton] at he
    subst he
    intro h
    exact Bool.noConfusion (show false = true from h)⟩

/-- Witness: a delegate of the House of Peoples who gave up the seat in the cantonal assembly and is elected a municipal councillor.
Čl. 1.8 st. 4 allows one directly and one indirectly elected office; the Constitution of the Federation forbids this pair. Rests on
the reading of 'može obavljati' as a permission. -/
theorem conflict : GenuineConflict twoOffices incompatible :=
  ⟨witness, ⟨applies_witness, Norm.applies_of_no_exceptions rfl rfl,
    ⟨true, false, true, false, false⟩, by unfold WithinMaximum; decide,
    fun h => absurd (h rfl).2 (by decide)⟩, unsettled⟩

/-- The same with a seat in the House of Representatives. -/
theorem conflict_deputy : GenuineConflictAt twoOffices incompatible witness :=
  ⟨⟨applies_witness, Norm.applies_of_no_exceptions rfl rfl,
    ⟨true, true, false, false, false⟩, by unfold WithinMaximum; decide,
    fun h => absurd (h rfl).1 (by decide)⟩, unsettled⟩

/-- With the cantonal seat kept, the municipal seat is a second directly elected office, which čl. 1.8 st. 4 does not allow. -/
theorem not_allowed_with_cantonal_seat : ¬ WithinMaximum ⟨true, false, true, true, false⟩ := by
  unfold WithinMaximum; decide

/-- Control: read as a maximum, čl. 1.8 st. 4 never collides with the ban: who is only a delegate obeys both. -/
theorem no_conflict_if_maximum : ¬ GenuineConflict twoOfficesAtMost incompatible :=
  fun ⟨_, hc, _⟩ => hc.2.2 ⟨true, false, false, false, false⟩ ⟨⟨by decide, rfl⟩, fun _ => ⟨rfl, rfl⟩⟩

/-- Čl. 1.10 st. 1 tač. 8 ends a mandate "danom kada je izabran ili imenovan na funkciju čije je vršenje nespojivo sa funkcijom izabranog
člana određenog organa, kao što je predviđeno zakonom". It says 'zakonom', where čl. 1.8 st. 4 says 'ovim zakonom'. If that takes in the
bans on holding two offices that other acts lay down, the permission makes room for the Constitution of the Federation. -/
def twoOfficesYielding : Norm Situation Conduct :=
  { twoOffices with yields := fun src => src.act = ustavFbih.act }

/-- Control: on that reading the Constitution of the Federation prevails by an express clause and the pair is settled. -/
theorem settled_if_law_admits_other_bans : Settled incompatible twoOfficesYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by unfold SameOrder; decide)
  | posterior => exact absurd h.1 (by unfold SameOrder; decide)
  | superior => exact h.2 rfl
  | express =>
    cases h with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih3747CrossCheck

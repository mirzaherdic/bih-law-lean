import BihLaw.Search

/-!
# BihLaw.Benchmark.Bih0076

MH-354 benchmark case 4 (non-numeric): opening a procurement procedure under the Zakon o javnim
nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24, as rebuilt in
`corpus/state/zakon-o-javnim-nabavkama`), čl. 17 st. 3 and čl. 18 st. 3, encoded afresh into the
finite-case search (`BihLaw.Search`).

čl. 17 st. 3: "Izuzetno od stava (1) ovog člana, za nabavke koje nisu predviđene u planu nabavki
ugovorni organ donosi posebnu odluku o pokretanju postupka javne nabavke kojom mijenja plan javnih
nabavki." St. 4: the decision "sadrži podatke iz stava (2) ovog člana"; st. 7: every amendment of the
plan is published on the procurement portal.

čl. 18 st. 3: "U postupku direktnog sporazuma ugovorni organ ne donosi odluku ili rješenje o
pokretanju postupka u pisanoj formi."

Kept explicit:
* situation: two yes/no features of a purchase, whether it is in the procurement plan and whether
  it is made by direct agreement; all four situations listed with a proof (`allCases`).
* conduct: whether the authority adopts a written decision opening the procedure.
* the reading that the special decision of čl. 17 st. 3 is a written decision opening the procedure
  (it has the plan's contents, st. 4, and amends a published plan, st. 7). A reader who holds that it
  is only an amendment of the plan removes the collision; the search takes the reading as input.
* one act and version; the two paragraphs cross (unplanned purchases, direct agreements).

Results: over all four situations the search finds exactly the unplanned direct agreement; neither
paragraph is narrower and no clause orders them: `GenuineConflictAt`. Repaired control (čl. 18 st. 3
"except for purchases not in the plan"): the search over all situations is empty, a proof of no
collision.
-/

namespace BihLaw.Benchmark.Bih0076

open BihLaw.Search

def zjn (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- A purchase: in the procurement plan or not, by direct agreement or not. -/
structure Purchase where
  inPlan : Bool
  directAgreement : Bool
  deriving DecidableEq, Repr

def allCases : Enumeration Purchase :=
  (Enumeration.bool.prod Enumeration.bool).map (fun p => ⟨p.1, p.2⟩) (fun ⟨a, b⟩ => ⟨(a, b), rfl⟩)

/-- A norm without exceptions fixing whether a written opening decision is adopted. -/
def plain (article : String) (test : Purchase → Bool) (v : Bool) : FixingNorm Purchase Bool where
  norm := { source := zjn article, scope := fun s => test s = true, deontic := .duty fun _ c => c = v }
  test := test
  value := fun _ => v
  test_iff := fun _ => ⟨fun h => ⟨h, fun _ he => nomatch he⟩, fun h => h.1⟩
  fixes := rfl

def cl17 : FixingNorm Purchase Bool := plain "čl. 17 st. 3" (fun s => !s.inPlan) true
def cl18 : FixingNorm Purchase Bool := plain "čl. 18 st. 3" (fun s => s.directAgreement) false

/-- Over every situation: the unplanned direct agreement, both orders. -/
theorem search : report [cl17, cl18] allCases.all =
    [(⟨false, true⟩, "čl. 17 st. 3", "čl. 18 st. 3"), (⟨false, true⟩, "čl. 18 st. 3", "čl. 17 st. 3")] := by
  decide

theorem found :
    (⟨false, true⟩, cl17.toDRule, cl18.toDRule) ∈ collisions [cl17, cl18] allCases.all :=
  mem_of_collide (List.Mem.head _) (List.Mem.tail _ (List.Mem.head _)) (allCases.complete _)
    ((FixingNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

def candidate : Candidate cl17.norm cl18.norm := Candidate.ofMem found

/-- One act, crossing scopes (unplanned purchases; direct agreements), no clause. -/
theorem unsettled : ¬ Settled cl17.norm cl18.norm ∧ ¬ Settled cl18.norm cl17.norm :=
  unsettled_within_act_of_incomparable (a := cl17.norm) (b := cl18.norm) rfl
    (fun h => Bool.false_ne_true (h.1 (⟨false, false⟩ : Purchase) rfl))
    (fun h => Bool.false_ne_true (h.1 (⟨true, true⟩ : Purchase) rfl))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- One act, crossing scopes, no clause: genuine, at the situation the search returned. -/
theorem genuine : GenuineConflictAt cl17.norm cl18.norm candidate.situation :=
  candidate.genuine unsettled.1 unsettled.2

theorem conflict : GenuineConflict cl17.norm cl18.norm := ⟨_, genuine⟩

/-! ## Repaired control -/

/-- čl. 18 st. 3 with a (fictional) exception for purchases not in the plan. -/
def cl18repaired : FixingNorm Purchase Bool where
  norm := { source := zjn "čl. 18 st. 3", scope := fun s => s.directAgreement = true,
            exceptions := [{ source := zjn "repaired", holds := fun s => s.inPlan = false }],
            deontic := .duty fun _ c => c = false }
  test := fun s => s.directAgreement && s.inPlan
  value := fun _ => false
  test_iff := fun s => by
    cases hd : s.directAgreement <;> cases hp : s.inPlan <;> simp [Norm.applies, hd, hp]
  fixes := rfl

theorem repaired_empty : collisions [cl17, cl18repaired] allCases.all = [] := rfl

theorem repaired_no_collision :
    ∀ a ∈ [cl17, cl18repaired], ∀ b ∈ [cl17, cl18repaired], ∀ s, ¬ Collide a.norm b.norm s :=
  (noCollision_iff _ allCases).1 repaired_empty

end BihLaw.Benchmark.Bih0076

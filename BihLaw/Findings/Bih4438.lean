import BihLaw.Defeasible

/-!
# BIH-4438: support in the first year of a child's life, Kanton 10: no decision by 'rješenje' (Uredba 5/26 čl. 6 st. 12) vs the body decides by 'rješenje' (FBiH Zakon o upravnom postupku čl. 200 st. 1)

* Uredba čl. 6 st. 12: 'O odobravanju ili odbijanju zahtjeva za odobrenje novčane potpore u bilo kojoj fazi postupka utvrđenog odredbama ove uredbe ne odlučuje se rješenjem.'
* Zakon o upravnom postupku (ZUP) čl. 200 st. 1: 'Na osnovu činjenica utvrđenih postupku organ nadležan za rješavanje donosi rješenje o stvari koja je predmet postupka.'
* Who is bound, čl. 1 st. 1: 'organi uprave kantona … kad u upravnim stvarima, neposredno primjenjujući propise, rješavaju o pravima, obavezama ili pravnim interesima građana'.

Whether the request is an 'upravna stvar' is an `OpenTerm`: the ZUP does not define it. The other readings are at the end.
-/

namespace BihLaw.Findings.Bih4438

open BihLaw

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

def uredba (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw, act := "Uredba o novčanoj potpori roditeljima u prvoj godini života djeteta",
    gazette := "Narodne novine Hercegbosanske županije 5/26", article }

/-- A request a body has to grant or refuse. -/
structure Request where
  /-- it is a request for the support of the decree, in any phase of its procedure -/
  forTheSupport : Bool
  /-- 'organi uprave kantona' (or another body of čl. 1 st. 1) -/
  administrativeBody : Bool
  /-- 'neposredno primjenjujući propise' -/
  appliesRulesDirectly : Bool
  /-- 'rješavaju o pravima, obavezama ili pravnim interesima građana' -/
  onRightOrLegalInterest : Bool
  /-- a special federal law regulates the question otherwise (čl. 2, 3) -/
  specialFederalLaw : Bool
  /-- an 'organ izvršne vlasti' decides and special rules on what it decides say otherwise (čl. 200 st. 3) -/
  executiveWithOwnRules : Bool
  deriving DecidableEq, Repr

/-- How the body ends the matter. -/
inductive Ending where
  /-- by a 'rješenje' -/
  | rjesenje
  /-- it grants or refuses otherwise: a message by e-mail, a name on the payment list -/
  | informal
  /-- it does not decide -/
  | none
  deriving DecidableEq, Repr

/-- 'u upravnim stvarima' (ZUP čl. 1 st. 1). -/
def administrativeMatter : OpenTerm Request :=
  { term := "u upravnim stvarima", source := zup "čl. 1 st. 1",
    decidedBy := "the body that decides on the request, under review of the court in an administrative dispute",
    why := "the procedure law does not define an administrative matter; whether a payment from the budget under a Government decree is one is for the court" }

/-- ZUP čl. 200 st. 1 with čl. 1 st. 1 (quoted above). Exceptions: a special federal law (čl. 2: 'samo izuzetno, posebnim federalnim zakonom'; čl. 3), and čl. 200 st. 3 for an
'organ izvršne vlasti' with special rules. Neither names a cantonal decree for a ministry, so `yields` stays empty. -/
def decideByRjesenje : Norm Request Ending :=
  { source := zup "čl. 200 st. 1"
    scope := fun s => s.administrativeBody = true ∧ s.appliesRulesDirectly = true ∧ s.onRightOrLegalInterest = true ∧ administrativeMatter.Holds s
    exceptions :=
      [ { source := zup "čl. 2", holds := fun s => s.specialFederalLaw = true },
        { source := zup "čl. 200 st. 3", holds := fun s => s.executiveWithOwnRules = true } ]
    deontic := .duty fun _ c => c = .rjesenje }

/-- Uredba čl. 6 st. 12 (quoted above): for every request for the support, in any phase, granted or refused. -/
def noRjesenje : Norm Request Ending :=
  { source := uredba "čl. 6 st. 12"
    scope := fun s => s.forTheSupport = true
    deontic := .duty fun _ c => c ≠ .rjesenje }

/-- The Ministry refuses a mother's request because her year of residence could not be verified. It is an administrative body of the canton (Zakon o organizaciji organa uprave 35/05 čl. 2), applies
the decree directly and decides whether she gets what čl. 3 and 4 give on fixed conditions. No federal law regulates this support, and the Ministry is not the Government. -/
def witness : Request := ⟨true, true, true, true, false, false⟩

theorem zup_applies (h : administrativeMatter.Holds witness) : decideByRjesenje.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, h⟩, ?_⟩
  intro e he
  simp only [decideByRjesenje, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact Bool.false_ne_true

/-- **BIH-4438.** If the request is an administrative matter, the Ministry must decide it by a 'rješenje' (ZUP) and may not (decree). Two legal orders and ranks, and neither text yields to the other. -/
theorem conflict (h : administrativeMatter.Holds witness) : GenuineConflict decideByRjesenje noRjesenje :=
  ⟨witness, ⟨zup_applies h, Norm.applies_of_no_exceptions rfl rfl, fun _ hc => hc.2 hc.1⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## The readings not taken -/

/-- St. 12 read more mildly: the Ministry need not decide by a 'rješenje'. -/
def noRjesenjeNeeded : Norm Request Ending :=
  { noRjesenje with deontic := .permission fun _ c => c = .informal }

/-- The conflict stays: the decree then allows what the ZUP forbids. -/
theorem conflict_if_only_not_needed (h : administrativeMatter.Holds witness) : GenuineConflict noRjesenjeNeeded decideByRjesenje :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, zup_applies h, .informal, rfl, fun hc => Ending.noConfusion hc⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If the request is no administrative matter (a gift from the budget), nothing collides. -/
theorem no_collision_if_no_administrative_matter (s : Request) (h : ¬ administrativeMatter.Holds s) : ¬ Collide decideByRjesenje noRjesenje s :=
  fun hc => h hc.1.1.2.2.2

/-- If the decree were the special rule of an executive body (čl. 200 st. 3), or a federal law allowed it (čl. 2), nothing collides. -/
theorem no_collision_if_excepted (s : Request) (h : s.specialFederalLaw = true ∨ s.executiveWithOwnRules = true) : ¬ Collide decideByRjesenje noRjesenje s := by
  apply not_collide_of_defeated_left
  rcases h with h | h
  · exact ⟨{ source := zup "čl. 2", holds := fun s => s.specialFederalLaw = true }, by simp [decideByRjesenje], h⟩
  · exact ⟨{ source := zup "čl. 200 st. 3", holds := fun s => s.executiveWithOwnRules = true }, by simp [decideByRjesenje], h⟩

end BihLaw.Findings.Bih4438

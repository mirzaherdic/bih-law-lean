import BihLaw.Defeasible

/-!
# BIH-3725 (rejected): who inspects a company of interest to the Federation on the cantonal labour law: the cantonal inspector (Zakon o radu Zeničko-dobojskog kantona čl. 11) or the federal one (FBiH Zakon o radu čl. 159 to 161)

Formalized in MH-2460, with BIH-3726 on one reading.

* ZDK čl. 11: 'Nadzor nad primjenom ovog zakona i donesenih propisa na osnovu istog vrši kantonalni inspektor rada.' Čl. 1: the law regulates questions 'za koja je Zakonom o radu …
  utvrđena mogućnost uređivanja kantonalnim propisom'.
* FBiH čl. 159 st. 1: 'Nadzor nad primjenom ovog zakona i na osnovu njega donesenih propisa, obavlja federalni, odnosno kantonalni inspektor rada.' Čl. 160: the federal
  inspector 'obavlja neposredni inspekcijski nadzor u privrednim društvima, preduzećima i ustanovama od interesa za Federaciju.' Čl. 161 st. 1: the cantonal inspector
  does the supervision 'iz člana 159.', except what is given to federal inspectors. St. 2: the federal director may transfer it to the cantonal inspector.

**The reading taken.** Čl. 160 and 161 divide the supervision of čl. 159: of the federal law and of the regulations adopted on its basis. A cantonal law is not one of these.
* The federal law keeps the two apart: what is adopted by a canton it calls 'propis kantona' (čl. 33, 40, 53 st. 6, 63, 81), and it orders the regulations for its own
  implementation in čl. 180 and those of the cantons in čl. 181.
* The FBiH law on inspections (Zakon o inspekcijama Federacije BiH) čl. 158 st. 1 ties the relation of the federal administration to the cantonal inspections to
  'izvršavanje federalnih zakona i propisa BiH', and čl. 137 st. 2 sends to the federal director only appeals against what a cantonal inspector decided 'po
  federalnim ili propisima BiH'. Cantonal regulations are left to the canton.
* The cantonal law gives its inspector the supervision of that law only.
So in one company each inspector supervises other rules, and nothing collides (`not_genuine`).

**An inference, not a clause.** The cantonal law regulates what the federal one leaves to cantons, and in that sense stands on its basis. If čl. 159 took it in, one company
would have two exclusive inspectors for one rule (`conflict_if_cantonal_law_included`), unless the federal director transferred the work (čl. 161 st. 2).

Priority: two legal orders, so no rule would settle the pair on that reading.
-/

namespace BihLaw.Findings.Bih3725

open BihLaw

/-- The rules whose application is inspected. -/
inductive Rules where
  /-- The FBiH Zakon o radu and the regulations adopted on its basis. -/
  | federal
  /-- The cantonal labour law and the regulations adopted on its basis. -/
  | cantonal
  deriving DecidableEq

inductive Inspector where
  | federal
  | cantonal
  deriving DecidableEq

/-- One inspection of an employer in the canton. -/
structure Case where
  /-- A company, enterprise or institution of interest to the Federation. -/
  federalInterest : Bool
  rules : Rules
  /-- The work was transferred to the cantonal inspector (FBiH čl. 161 st. 2). -/
  transferred : Bool

def cantonalSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o radu Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 1/17, 7/24, 24/25", article := "čl. 11" }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := article }

/-- ZDK čl. 11 (quoted above). Condition: the cantonal rules are inspected, whoever the employer is. -/
def byCanton : Norm Case Inspector :=
  { source := cantonalSource
    enacted := 20170209
    scope := fun s => s.rules = .cantonal
    deontic := .duty fun _ i => i = .cantonal }

/-- FBiH čl. 160 with čl. 159 st. 1 and 161 st. 1. Conditions: the federal rules are inspected, in a company of interest to the Federation. Exception: a transfer. -/
def byFederation : Norm Case Inspector :=
  { source := federalSource "čl. 160"
    enacted := 20160414
    scope := fun s => s.rules = .federal ∧ s.federalInterest = true
    exceptions := [{ source := federalSource "čl. 161 st. 2", holds := fun s => s.transferred = true }]
    deontic := .duty fun _ i => i = .federal }

/-- The two articles divide the work by the rules inspected. -/
theorem no_collision (s : Case) : ¬ Collide byCanton byFederation s :=
  fun h => Rules.noConfusion ((show s.rules = .cantonal from h.1.1).symm.trans (show s.rules = .federal from h.2.1.1.1))

theorem not_genuine : ¬ GenuineConflict byCanton byFederation :=
  fun ⟨s, h, _⟩ => no_collision s h

/-- Reading not taken: the cantonal law is one of the 'na osnovu njega donesenih propisa'. -/
def byFederationWide : Norm Case Inspector :=
  { byFederation with scope := fun s => s.federalInterest = true }

/-- A worker of such a company is refused the paid absence of the cantonal law, and no work was transferred. -/
theorem conflict_if_cantonal_law_included : GenuineConflict byCanton byFederationWide := by
  refine ⟨{ federalInterest := true, rules := .cantonal, transferred := false },
    ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, by simp [byFederationWide, byFederation]⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩
  rintro i ⟨h1, h2⟩
  exact Inspector.noConfusion ((show i = .cantonal from h1).symm.trans (show i = .federal from h2))

end BihLaw.Findings.Bih3725

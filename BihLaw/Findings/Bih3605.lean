import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3605 (rejected): judge of a Brčko court whose decision causes damage through gross negligence: the District may claim the compensation back (Zakon o sudovima čl. 67 st. 2) vs no liability in civil proceedings for decisions given in office (Zakon o VSTV čl. 87 st. 1)

Rejected in MH-2439.

* Zakon o sudovima čl. 67 st. 2: 'Brčko distrikt BiH može zahtijevati da predsjednik, sudije, službenici i namještenici izvrše naknadu plaćenog
  iznosa za štetu samo ukoliko je šteta prouzrokovana namjerno ili iz krajnje nepažnje.'
* Zakon o Visokom sudskom i tužilačkom vijeću BiH čl. 87 st. 1: 'Sudija ili tužilac … niti može odgovarati u građanskom postupku za mišljenja koja
  daje ili za odluke koje donese u okviru svojih službenih dužnosti.'
* Zakon o sudovima čl. 38 ('Primjena drugih propisa') st. 1: 'Odredbama Zakona o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine propisani su uslovi i mandat za
  vršenje sudijske funkcije, imenovanje sudija, disciplinska odgovornost sudija, privremeno udaljenje sudija od vršenja dužnosti, nespojivost
  dužnosti sudija s drugim dužnostima, prestanak mandata sudija, imunitet u vršenju funkcije i …'.

The law on courts itself sends 'imunitet u vršenju funkcije' to the state law. Its čl. 67 st. 2 is read with that reference: the
immunity of čl. 87 st. 1 is taken out of the claim, which keeps the other acts of judges (a lost document, a delay) and everything staff do
(`claim_left`). The reference is written as an exception of čl. 67 st. 2. This is an inference from the heading and words of čl. 38, not a clause
'osim ako'; were čl. 67 st. 2 read without it, the conflict would be genuine (`conflict_without_reference`). The Statute's wider immunity
is another matter (BIH-3604).
-/

namespace BihLaw.Findings.Bih3605

/-- Damage in office for which the District has paid. -/
structure Damage where
  /-- Done by a judge (else by court staff). -/
  byJudge : Bool
  /-- By a decision or an opinion given in office. -/
  byDecision : Bool
  /-- With intent or through gross negligence. -/
  grave : Bool
  /-- The claim is within the six months of čl. 67 st. 3. -/
  inTime : Bool
  deriving Repr, DecidableEq

/-- A provision of the District's law on courts. -/
def courts (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o sudovima Brčko distrikta BiH",
    gazette := "Službeni glasnik Brčko distrikta BiH 18/20 (prečišćeni tekst: 19/07, 39/09, 31/11)", article }

/-- A provision of the state law on the Council. -/
def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24",
    article }

/-- Čl. 67 st. 2 (quoted above) without the reference of čl. 38. Conditions encoded: intent or gross negligence; in time. Permitted: the person
is made to repay the District. -/
def claimAlone : Norm Damage Bool :=
  { source := courts "čl. 67 st. 2"
    scope := fun d => d.grave = true ∧ d.inTime = true
    deontic := .permission fun _ repay => repay = true }

/-- Čl. 38 st. 1 (quoted above): immunity in office is laid down by the state law, čl. 87 st. 1. -/
def stateImmunity : Exception Damage :=
  { source := courts "čl. 38 st. 1", holds := fun d => d.byJudge = true ∧ d.byDecision = true }

/-- Čl. 67 st. 2 read with čl. 38 st. 1. -/
def claim : Norm Damage Bool := { claimAlone with exceptions := [stateImmunity] }

/-- State law čl. 87 st. 1 (quoted above). Conditions encoded: a judge; a decision or opinion in office. Compliant: no repayment. -/
def immunity : Norm Damage Bool :=
  { source := stateLaw "čl. 87 st. 1"
    scope := fun d => d.byJudge = true ∧ d.byDecision = true
    deontic := .duty fun _ repay => repay = false }

theorem no_collision (d : Damage) : ¬ Collide claim immunity d :=
  fun h => not_collide_of_defeated_left ⟨stateImmunity, List.mem_singleton_self _, h.2.1.1⟩ h

theorem not_genuine : ¬ GenuineConflict claim immunity :=
  fun ⟨d, h⟩ => no_collision d h.1

/-- The claim against judges is not emptied: it keeps their acts that are no decision or opinion. -/
theorem claim_left : claim.applies { byJudge := true, byDecision := false, grave := true, inTime := true } := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he h
  have : e = stateImmunity := List.mem_singleton.1 he
  subst this
  exact Bool.noConfusion h.2

/-- Control: without the reference, a grossly negligent decision would be a genuine conflict. -/
theorem conflict_without_reference : GenuineConflict claimAlone immunity :=
  ⟨{ byJudge := true, byDecision := true, grave := true, inTime := true },
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, true, rfl, Bool.noConfusion⟩,
   unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3605

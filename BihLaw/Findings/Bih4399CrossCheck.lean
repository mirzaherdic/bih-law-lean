import BihLaw.Defeasible

/-!
# BIH-4399, cross-check (MH-3954)

Second formalization, written from the claim and the articles in `corpus/` only.

The veterans' law of Tuzlanski kanton (čl. 50 tač. ц) bars from its rights whoever was finally convicted of a graver offence against the
constitutional order, with no limit of time. The FBiH criminal code lets a ban on acquiring rights that follows from a conviction last ten years
at most after the punishment (čl. 119 st. 2); after that the convicted person 'can acquire all rights' (čl. 121 st. 1).

Reach of the code: čl. 14 st. 1 applies its general part 'prema učiniteljima svih krivičnih djela propisanih zakonima u Federaciji', and čl. 2
st. 1 counts the cantons' laws in the criminal legislation of the Federation. So the offence of the witness is one of chapter XV of the code.

Why the federal rights matter: the canton's law speaks of a war invalid whose status a federal decision establishes (čl. 3 st. 3) and ends its
rights with that status (čl. 51 st. 1). The federal veterans' law has the same bar (čl. 36 st. 1 tač. 3) but opens its rights again after an
amnesty or a pardon that lifted the consequences of the conviction (čl. 37 st. 3).
-/

namespace BihLaw.Findings.Bih4399CrossCheck

/-- What the conviction was for, as čl. 50 tač. ц groups the offences. -/
inductive Offence where
  | constitutionalOrderBiH
  | constitutionalOrderFederation
  | humanityAndInternationalLaw
  | armedForces
  | other
  deriving DecidableEq

/-- A convicted claimant of a supplementary right. -/
structure Situation where
  /-- War invalid by a decision under the federal law, in force now (čl. 3 st. 3, 51 st. 1; federal law čl. 37 st. 3). -/
  warInvalidStatus : Bool
  /-- Every condition of the supplementary right claimed is met, and none of čl. 49 or 50 tač. a, б, д stands in the way. -/
  otherConditionsMet : Bool
  /-- The judgment is final. -/
  finalJudgment : Bool
  offence : Offence
  /-- The offence is laid down by a law in the Federation (KZ čl. 14 st. 1). -/
  offenceUnderFederationLaw : Bool
  /-- Years of prison imposed; 0 for a fine, an admonition, a suspended sentence or release from punishment. -/
  prisonYears : Nat
  /-- The prison sentence has been served, forgiven or has lapsed. -/
  punishmentEnded : Bool
  /-- Full years since that day. -/
  yearsSinceEnd : Nat
  /-- The conviction is erased; the person then counts as not convicted (KZ čl. 125 st. 7). -/
  erased : Bool
  /-- A security measure bars the right. -/
  securityMeasure : Bool

inductive Act where
  | grant
  | refuse
  deriving DecidableEq

def barSource : Source where
  jurisdiction := .canton "Tuzlanski"
  rank := .law
  act := "Закон о допунским правима бранилаца и чланова њихових породица"
  gazette := "Službene novine Tuzlanskog kantona 8/26 – treći prečišćeni tekst"
  article := "čl. 50 tač. c"

def codeSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Krivični zakon Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
  article := article

/-- 'Тежих' goes with the offences against the two constitutional orders; no article says which are graver. -/
def graverOffence : OpenTerm Situation where
  term := "тежих кривичних дјела против уставног поретка"
  source := barSource
  decidedBy := "Надлежна градска, односно општинска служба, Министарство, суд"
  why := "Neither the canton's law nor the criminal code says which offences against the constitutional order are the graver ones"

/-- The offences of tač. ц. -/
def listed (s : Situation) : Prop :=
  ((s.offence = .constitutionalOrderBiH ∨ s.offence = .constitutionalOrderFederation) ∧ graverOffence.Holds s) ∨
    s.offence = .humanityAndInternationalLaw ∨ s.offence = .armedForces

/-- Čl. 50: 'Права према овом закону не могу остварити: … ц) лица која су осуђена правоснажном судском пресудом због извршења тежих кривичних
дјела против уставног поретка …'. No kind of sentence, no lapse of time, no word on amnesty or pardon. An erased conviction is left out (KZ
čl. 125 st. 7). -/
def bar : Norm Situation Act where
  source := barSource
  scope := fun s => s.finalJudgment = true ∧ listed s ∧ s.erased = false
  deontic := .duty fun _ c => c ≠ .grant

/-- KZ čl. 121 st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora …, osuđene osobe uživaju sva prava utvrđena ustavom, zakonom i
drugim propisima i mogu sticati sva prava, osim onih koja su im ograničena sigurnosnom mjerom ili nastupanjem pravne posljedice osude.'

A right of the canton's law is one of 'sva prava'. The conviction alone no longer stands in the way, so the norm allows the grant where every
other condition of the right is met. Two exceptions: a security measure, and a legal consequence still running. The second ends ten years after
the punishment at the latest (čl. 119 st. 2 'traju najduže deset godina od dana izdržane, oproštene ili zastarjele kazne'), whatever law lays it
down (čl. 117 st. 1 and 3). That the canton's bar is such a consequence ('zabrana sticanja … odobrenja … ili statusa', čl. 118 st. 2 tač. c) is
read from its effect; if it were none, čl. 121 st. 1 would leave it no exception at all. -/
def allRightsAgain : Norm Situation Act where
  source := codeSource "čl. 121 st. 1, čl. 119 st. 2"
  scope := fun s => s.finalJudgment = true ∧ s.offenceUnderFederationLaw = true ∧ 0 < s.prisonYears ∧ s.punishmentEnded = true ∧
    s.warInvalidStatus = true ∧ s.otherConditionsMet = true
  exceptions :=
    [ ⟨codeSource "čl. 121 st. 1", fun s => s.securityMeasure = true⟩,
      ⟨codeSource "čl. 119 st. 2", fun s => s.yearsSinceEnd ≤ 10⟩ ]
  deontic := .permission fun _ c => c = .grant

/-- A war invalid sentenced to six years for an attack on the constitutional order of the Federation (KZ čl. 149, at least five years). The
punishment ended eleven years ago; a pardon lifted the consequences, and the status under the federal law is in force again. A sentence of over
five years is erased only after fifteen (KZ čl. 125 st. 1 tač. f). -/
def witness : Situation where
  warInvalidStatus := true
  otherConditionsMet := true
  finalJudgment := true
  offence := .constitutionalOrderFederation
  offenceUnderFederationLaw := true
  prisonYears := 6
  punishmentEnded := true
  yearsSinceEnd := 11
  erased := false
  securityMeasure := false

theorem unsettled : ¬ Settled allRightsAgain bar ∧ ¬ Settled bar allRightsAgain :=
  unsettled_of_order_ne (by simp [allRightsAgain, bar, codeSource, barSource]) (fun h => h) (fun h => h)

/-- **The conflict.** Eleven years after the punishment the code lets the war invalid acquire the supplementary right; the canton's law still
bars them because of the same conviction. Assumed: the offence counts as a graver one. Two legal orders, and neither norm gives way by its
words. -/
theorem conflict (h : graverOffence.Holds witness) : GenuineConflict allRightsAgain bar := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, by decide, rfl, rfl, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨Or.inr rfl, h⟩, rfl⟩, .grant, rfl, fun h => h rfl⟩, unsettled⟩
  intro e he
  simp only [allRightsAgain, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

/-! ## Controls -/

/-- In the first ten years the bar may stand. -/
theorem no_collision_within_ten_years {s : Situation} (h : s.yearsSinceEnd ≤ 10) : ¬ Collide allRightsAgain bar s :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), h⟩

/-- An erased conviction bars nobody. -/
theorem no_collision_if_erased {s : Situation} (h : s.erased = true) : ¬ Collide allRightsAgain bar s :=
  fun hc => absurd (h.symm.trans hc.2.1.1.2.2) (by decide)

/-- Without the federal status (no amnesty or pardon) the person has no supplementary right anyway. -/
theorem no_collision_without_status {s : Situation} (h : s.warInvalidStatus = false) : ¬ Collide allRightsAgain bar s :=
  fun hc => absurd (h.symm.trans hc.1.1.2.2.2.2.1) (by decide)

/-- An offence only the state code lays down is outside the general part of the Federation's code. -/
theorem no_collision_for_state_offence {s : Situation} (h : s.offenceUnderFederationLaw = false) :
    ¬ Collide allRightsAgain bar s :=
  fun hc => absurd (h.symm.trans hc.1.1.2.1) (by decide)

/-- The reading not taken: čl. 50 defines who deserves the privilege, a condition of the right itself and no consequence of the conviction, so
that the code does not speak of it. -/
def allRightsUnlessMerit : Norm Situation Act :=
  { allRightsAgain with exceptions := ⟨barSource, listed⟩ :: allRightsAgain.exceptions }

theorem no_collision_if_condition_of_merit (s : Situation) : ¬ Collide allRightsUnlessMerit bar s :=
  fun hc => hc.1.2 _ (List.mem_cons_self ..) hc.2.1.1.2.1

end BihLaw.Findings.Bih4399CrossCheck

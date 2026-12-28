import BihLaw.Defeasible

/-!
# BIH-2893, cross-check (MH-2736)

Second formalization, made from the claim and the articles alone. Županija Zapadnohercegovačka: a trader or a company
punished again within two years for one of the listed public order misdemeanours must be banned from the activity. The FBiH
Zakon o prekršajima leaves that ban to the court, and for a natural person only where it finds a danger of new
misdemeanours.

The FBiH law covers the misdemeanours of cantonal laws (čl. 1, čl. 15 st. 1), and a canton may lay down only the
protective measures it provides for, within its limits (čl. 12 st. 2).
-/

namespace BihLaw.Findings.Bih2893CrossCheck

/-- The persons of ŽZH čl. 21 st. 1. -/
inductive Offender where
  /-- 'Gospodarskom društvu ili drugoj pravnoj osobi'. -/
  | legalPerson
  /-- 'odgovornoj osobi u pravnoj osobi'. -/
  | responsiblePerson
  /-- 'osobi koja obavlja samostalnu poslovnu djelatnost'. -/
  | trader
  /-- 'osobi kojoj je povjereno vođenje radnje'. -/
  | manager
  deriving DecidableEq

/-- A misdemeanour case in which the court is imposing a penalty. -/
structure Case where
  offender : Offender
  /-- The misdemeanour is one of ŽZH čl. 10 tač. h, čl. 11 tač. a or b, čl. 12 tač. a or f, čl. 14 or čl. 18. -/
  listed : Bool
  /-- 'prilikom izricanja kazni': the court finds the offender answerable and imposes a penalty. -/
  penaltyImposed : Bool
  /-- 'u tijeku posljednje dvije godine bila kažnjena pravomoćnom odlukom za neki od prekršaja' of that list. -/
  punishedWithinTwoYears : Bool
  /-- FBiH čl. 32 st. 3: 'počinilo prekršaj vršeći takav poziv, djelatnost ili dužnost'. -/
  whileInActivity : Bool
  deriving DecidableEq

/-- What the court decides about the ban. -/
inductive Decision where
  | noBan
  | ban (months : Nat)
  deriving DecidableEq

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o javnom redu i miru"
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- FBiH čl. 32 st. 3: the danger the court has to find before it bans a natural person. -/
def danger : OpenTerm Case :=
  { term := "dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u budućnosti"
    source := federal "čl. 32 st. 3"
    decidedBy := "the court that decides on the misdemeanour"
    why := "a forecast of the offender's conduct, which the law leaves to the court's finding" }

/-- ŽZH čl. 21 st. 2: 'Ako se prilikom izricanja kazni za prekršaje iz … utvrdi da je osoba iz stavka (1) ovog članka u
tijeku posljednje dvije godine bila kažnjena pravomoćnom odlukom za neki od prekršaja predviđenih u navedenim člancima,
toj osobi će se obvezno izreći zaštitna mjera iz stavka (1) ovog članka': a ban of up to six months (st. 1). All four
kinds of person of st. 1 are covered. -/
def mustBan : Norm Case Decision :=
  { source := cantonal "čl. 21 st. 2"
    scope := fun s => s.listed = true ∧ s.penaltyImposed = true ∧ s.punishedWithinTwoYears = true
    deontic := .duty fun _ d => ∃ m, d = .ban m ∧ 0 < m ∧ m ≤ 6 }

/-- FBiH čl. 32 st. 3 and 4. St. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje … djelatnosti … ako je počinilo
prekršaj vršeći takav … djelatnost … i ako sud utvrdi da bi dopuštanje … moglo rezultirati počinjenjem prekršaja u
budućnosti', for three months to a year. St. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti
… u periodu do šest mjeseci'. 'Može' lets the court leave the ban out, whether or not it finds the danger. The
responsible person is left out: st. 1 and 2 have rules of their own for one, and nothing here needs that case.
Čl. 113 st. 2 is the clause on contrary laws. -/
def mayBan : Norm Case Decision :=
  { source := federal "čl. 32 st. 3-4"
    scope := fun s => s.penaltyImposed = true ∧ (s.offender = .legalPerson ∨
      ((s.offender = .trader ∨ s.offender = .manager) ∧ s.whileInActivity = true))
    overrides := fun src => src.jurisdiction = .canton "Zapadnohercegovački"
    deontic := .permission fun s d => match d with
      | .noBan => True
      | .ban m => (s.offender = .legalPerson ∧ m ≤ 6) ∨
          (s.offender ≠ .legalPerson ∧ danger.Holds s ∧ 3 ≤ m ∧ m ≤ 12) }

/-- The owner of a shop is fined for letting the premises for gambling (čl. 11 tač. b), done in running the shop, after a
final penalty for the same a year before. -/
def witness : Case :=
  { offender := .trader, listed := true, penaltyImposed := true, punishedWithinTwoYears := true, whileInActivity := true }

/-- The same case of a company. -/
def company : Case := { witness with offender := .legalPerson }

theorem unsettled : ¬ Settled mayBan mustBan ∧ ¬ Settled mustBan mayBan :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

theorem noBan_breaks_duty : ¬ ∃ m, Decision.noBan = .ban m ∧ 0 < m ∧ m ≤ 6 := by
  intro ⟨_, h, _⟩; cases h

/-- In `witness` the FBiH law lets the court impose the fine and leave the ban out; the cantonal law forbids exactly that.
The result does not depend on whether the court finds the danger. Two legal orders: no rule reconciles them. -/
theorem conflict : GenuineConflict mayBan mustBan :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr ⟨Or.inl rfl, rfl⟩⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, .noBan, trivial, noBan_breaks_duty⟩, unsettled⟩

/-- The same for a company (čl. 32 st. 4). -/
theorem conflict_company : GenuineConflict mayBan mustBan :=
  ⟨company, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, .noBan, trivial, noBan_breaks_duty⟩, unsettled⟩

/-! ## The limit in čl. 32 st. 3, and the reading not taken -/

/-- Čl. 32 st. 3 as a limit: a natural person may be banned only if the court finds the danger. -/
def banOnlyIfDanger : Norm Case Decision :=
  { source := federal "čl. 32 st. 3"
    scope := fun s => s.penaltyImposed = true ∧ (s.offender = .trader ∨ s.offender = .manager)
    deontic := .duty fun s d => ∀ m, d = .ban m → danger.Holds s ∧ 3 ≤ m ∧ m ≤ 12 }

/-- Where the court does not find the danger, no decision honours both laws. -/
theorem conflict_without_danger (h : ¬ danger.Holds witness) : GenuineConflict banOnlyIfDanger mustBan := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro d ⟨h₁, m, hd, _⟩
  exact h (h₁ m hd).1

/-- If 'može' only gave the court the power, and left it to the law on the misdemeanour to say when it must be used, a ban
of three to six months would honour both laws wherever the court finds the danger. -/
theorem ban_honours_both_with_danger (h : danger.Holds witness) :
    ∃ d, (∀ m, d = .ban m → danger.Holds witness ∧ 3 ≤ m ∧ m ≤ 12) ∧ ∃ m, d = Decision.ban m ∧ 0 < m ∧ m ≤ 6 :=
  ⟨.ban 3, fun m e => by cases e; exact ⟨h, by omega, by omega⟩, 3, rfl, by omega, by omega⟩

end BihLaw.Findings.Bih2893CrossCheck

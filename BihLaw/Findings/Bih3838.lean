import BihLaw.Patterns.Numeric

/-!
# BIH-3838 (rejected): the net gain on investment property of a self-employed taxpayer, in the business base at 10 % (RS Zakon o porezu na dohodak čl. 40 st. 3, čl. 4 st. 2) and a capital gain at 13 % (čl. 4 st. 3)

Službeni glasnik Republike Srpske 60/15, 5/16, 66/18, 105/19, 123/20, 49/21, 119/21, 56/22, 112/23, 110/24, 114/25. Examined in MH-2580.

* čl. 40 st. 3: "Kapitalni dobici ili gubici iz prometa ili drugog oblika transfera investicione imovine poreskog obveznika, nastali u toku poreske godine,
  mogu se prebijati, a neto dobitak dodaje se na poresku osnovicu iz poslovne djelatnosti poreskog obveznika ukoliko nisu uključeni u prihode."
* čl. 4 st. 2: "Porez na prihod od samostalne djelatnosti plaća se po stopi od 10%."
* čl. 4 st. 3: "Porez na dohotke iz člana 3. stav 1. t. 3), 4), 5) i 7) ovog zakona plaća se po stopi od 13%." T. 5 are capital gains: by čl. 36 st. 1 gains on
  real property, building land, copyrights and patents, and investment property, whoever makes them; čl. 36a takes some transfers out.
* čl. 40 st. 1: investment property is property of the taxpayer bought only to invest and not used for the activity.

**Why rejected: settled by *lex specialis* within the act.** Čl. 40 st. 3 speaks of one kind of capital gain (on investment property) of one kind of taxpayer (one
with a business base) and says where it is taxed: in that base. Čl. 4 st. 3 has the rate for capital gains in general. Every case of the first is a case of the
second, not the other way round (`settled`). The rates of čl. 4 follow the kind of income, and čl. 40 st. 3 assigns this gain to the business. If the gain were
taxed at 13 % all the same, adding it to the business base would do nothing; with čl. 40 st. 3 as the special rule, čl. 4 st. 3 keeps the gains on real property
and those of everybody without a business. This is an inference from the act's structure, no clause. 119/21, which split the rate, left čl. 40 as it was; provisions
of one act are not ordered by their dates.

**The readings not taken.**
* The two rates compared alone, without čl. 40 st. 3 as the rule that brings the gain in: their conditions cross and the conflict is genuine
  (`conflict_if_rates_alone`). That leaves out the very words that single the gain out.
* Čl. 40 st. 3 as a rule on the base only, saying nothing of the rate: then only čl. 4 st. 3 sets one, and nothing collides.
-/

namespace BihLaw.Findings.Bih3838

open BihLaw

/-- An item of income of a natural person in a year. -/
structure Income where
  /-- the taxpayer is self-employed with a base of čl. 15 (not a small entrepreneur, taxed on turnover: čl. 4 st. 4, čl. 16 t. 2) -/
  businessBase : Bool
  /-- earned by the activity itself (čl. 14) -/
  fromActivity : Bool
  /-- a net capital gain of čl. 36 st. 1 that čl. 36a does not take out -/
  capitalGain : Bool
  /-- on investment property (čl. 36 st. 1 t. 4, čl. 40 st. 1 and 2) -/
  investmentProperty : Bool
  /-- 'uključeni u prihode': already among the revenues of the business -/
  inRevenues : Bool
  /-- in fening -/
  amount : Nat
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službeni glasnik Republike Srpske 60/15, 5/16, 66/18, 105/19, 123/20, 49/21, 119/21, 56/22, 112/23, 110/24, 114/25", article }

/-- The conduct is the tax paid on the item, in fening; the rate `r` in per cent. -/
def Rate (r : Nat) (i : Income) (tax : Nat) : Prop := 100 * tax = r * i.amount

/-- The conditions of čl. 40 st. 3. -/
def AddedGain (i : Income) : Prop :=
  i.businessBase = true ∧ i.capitalGain = true ∧ i.investmentProperty = true ∧ i.inRevenues = false

/-- Čl. 40 st. 3 with čl. 4 st. 2 (quoted above). Conditions: a taxpayer with a business base; a net capital gain on investment property; not yet in the
revenues. The gain is taxed in the business base, at 10 %. -/
def inBusinessBase : Norm Income Nat :=
  { source := src "čl. 40 st. 3 i čl. 4 st. 2"
    scope := AddedGain
    deontic := .duty (Rate 10) }

/-- Čl. 4 st. 3 with čl. 3 st. 1 t. 5 and čl. 36 (quoted above), for capital gains. Condition: a capital gain. The points 3, 4 and 7 of čl. 3 st. 1 are left out;
they only make the norm wider. -/
def capitalGains : Norm Income Nat :=
  { source := src "čl. 4 st. 3"
    scope := fun i => i.capitalGain = true
    deontic := .duty (Rate 13) }

/-- A flat an employee sells three years after buying it, with a gain of 20.000 KM. -/
def flat : Income :=
  { businessBase := false, fromActivity := false, capitalGain := true, investmentProperty := false, inRevenues := false, amount := 2000000 }

/-- Čl. 40 st. 3 is the narrower rule and prevails. -/
theorem settled : Settled inBusinessBase capitalGains :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.1, flat, rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict inBusinessBase capitalGains :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- An entrepreneur sells shares held as an investment with a gain of 20.000 KM. -/
def shares : Income :=
  { businessBase := true, fromActivity := false, capitalGain := true, investmentProperty := true, inRevenues := false, amount := 2000000 }

/-- 2.000 KM and 2.600 KM cannot both be the tax: there is a collision for the special rule to settle. -/
theorem collide : Collide inBusinessBase capitalGains shares := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro tax ⟨h1, h2⟩
  simp only [Rate, shares] at h1 h2
  omega

/-! ## The reading not taken -/

/-- Čl. 4 st. 2 alone: the rate for everything in the business base, whatever brought it in. -/
def businessRate : Norm Income Nat :=
  { source := src "čl. 4 st. 2"
    scope := fun i => (i.businessBase = true ∧ i.fromActivity = true) ∨ AddedGain i
    deontic := .duty (Rate 10) }

/-- Income from the trade itself. -/
def trade : Income :=
  { businessBase := true, fromActivity := true, capitalGain := false, investmentProperty := false, inRevenues := true, amount := 2000000 }

/-- With the two rates compared alone the conditions cross and nothing settles the shares. -/
theorem conflict_if_rates_alone : GenuineConflict businessRate capitalGains :=
  ⟨shares, ⟨Norm.applies_of_no_exceptions rfl (Or.inr ⟨rfl, rfl, rfl, rfl⟩), collide.2.1, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := trade) (Or.inl ⟨rfl, rfl⟩) (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := flat) rfl (fun h => h.elim (fun h => Bool.noConfusion h.1) (fun h => Bool.noConfusion h.1)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3838

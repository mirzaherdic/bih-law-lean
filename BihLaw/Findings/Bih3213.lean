import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3213: services for non-business purposes: the base is the consideration (Zakon o PDV čl. 20 st. 7) vs the market value (Pravilnik o primjeni Zakona o PDV čl. 22 st. 2)

Bosnia and Herzegovina: Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05 to 20/25; the Parliamentary
Assembly's unofficial consolidation) and Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik
BiH 93/05 with thirteen amending rulebooks to 45/26, applied by the project), adopted under čl. 70 of the law.
Formalized in MH-2212.

The texts.
* Law čl. 20 st. 7: 'Osnovica za promet usluga iz člana 9. ovog zakona je iznos naknade za izvršene usluge.' St. 8: 'Ako je
  naknada za promet dobara ili usluga manja od tržišne vrijednosti ili ako je promet izvršen bez naknade, osnovica je
  tržišna vrijednost dobara, odnosno usluga'. St. 9: a consideration above what was due is the base as received.
* Rulebook čl. 22 st. 2 (as replaced by 25/25 čl. 6): 'Poreznu osnovicu kod prometa usluga iz člana 9. Zakona čini
  tržišna vrijednost pruženih usluga, a ukoliko se tržišna vrijednost ne može utvrditi osnovicu za PDV čine ukupni
  troškovi …'.

The relation of st. 7 to st. 8, settled only for this proof. Their conditions cross (st. 7: any consideration, services
of čl. 9; st. 8: any supply, consideration below market value), and st. 7 alone would leave a free service with no base.
If st. 8 prevails, law and rulebook agree on every service paid below its market value. So the main theorem takes st. 8
as an `Exception` of st. 7, which only removes cases, and rests on a service paid **above** its market value: there
st. 8 does not apply and st. 1, 7 and 9 all give the consideration. `conflict_if_st7_prevails` is the other reading.

Čl. 9 tač. 1 and 3 say nothing of the consideration; tač. 2 asks for none or a 'smanjena' one, read as less than the
supplier's usual price. The main witness is under tač. 1, which rulebook čl. 19 st. 1 too calls a service, so BIH-3212
(whether the use is a supply of goods) does not touch the comparison. `collide_reduced_price` is a case of tač. 2.
-/

namespace BihLaw.Findings.Bih3213

/-- The point of law čl. 9 st. 1 a service falls under. -/
inductive Point where
  /-- Tač. 1: use of business assets for non-business use. -/
  | assetUse
  /-- Tač. 2: service free or for a reduced consideration for non-business purposes. -/
  | nonBusinessService
  /-- Tač. 3: own service for the business, VAT on which would not be fully deductible. -/
  | ownService
  deriving DecidableEq, Repr

/-- One service; amounts in fening, without VAT. -/
structure Service where
  /-- The point of čl. 9 st. 1 it meets with all that point's conditions, if any. -/
  point : Option Point
  consideration : Nat
  /-- The market value can be determined (rulebook čl. 22 st. 2). -/
  marketKnown : Bool
  marketValue : Nat
  /-- The total costs of the service. -/
  costs : Nat
  /-- The supplier's usual price. -/
  usualPrice : Nat

/-- The base declared, in fening. -/
structure Return where
  base : Nat

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 20 st. 8: a consideration below market value (or none) gives way to the market value. -/
def belowMarket : Exception Service :=
  { source := lawSrc "čl. 20 st. 8", holds := fun s => s.consideration < s.marketValue }

/-- Law čl. 20 st. 7: for services of čl. 9 the base is the consideration. Condition: a service of čl. 9. Exception: st. 8. -/
def lawBase : Norm Service Return :=
  { source := lawSrc "čl. 20 st. 7"
    scope := fun s => s.point ≠ none
    exceptions := [belowMarket]
    deontic := .duty fun s r => r.base = s.consideration }

/-- Rulebook čl. 22 st. 2: for services of čl. 9 the base is the market value, or the total costs where the market value
cannot be determined. Condition: a service of čl. 9. -/
def rulebookBase : Norm Service Return :=
  { source := rulebookSrc "čl. 22 st. 2"
    scope := fun s => s.point ≠ none
    deontic := .duty fun s r => r.base = if s.marketKnown then s.marketValue else s.costs }

theorem lawBase_applies {s : Service} (hp : s.point ≠ none) (h : s.marketValue ≤ s.consideration) :
    lawBase.applies s := by
  refine ⟨hp, ?_⟩
  intro e he
  simp only [lawBase, List.mem_singleton] at he
  subst he
  exact Nat.not_lt.mpr h

/-- Every service of čl. 9 paid above its known market value collides, whichever point it falls under. -/
theorem collide_above_market {s : Service} (hp : s.point ≠ none) (hk : s.marketKnown = true)
    (h : s.marketValue < s.consideration) : Collide lawBase rulebookBase s := by
  refine ⟨lawBase_applies hp (Nat.le_of_lt h), Norm.applies_of_no_exceptions rfl hp, ?_⟩
  intro r ⟨h₁, h₂⟩
  have h₁ : r.base = s.consideration := h₁
  have h₂ : r.base = if s.marketKnown then s.marketValue else s.costs := h₂
  simp only [hk, if_true] at h₂
  omega

/-- An employee pays 600 KM for the use of a machine; such use costs 500 KM on the market. -/
def witness : Service :=
  { point := some .assetUse, consideration := 60000, marketKnown := true, marketValue := 50000, costs := 30000,
    usualPrice := 60000 }

theorem unsettled : ¬ Settled lawBase rulebookBase ∧ ¬ Settled rulebookBase lawBase :=
  unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)

/-- The witness in words: a building firm that deducted the VAT on an excavator lets an employee use it for a week on a
private plot at the firm's fixed charge of 600 KM; other firms ask 500 KM. The use is a service of čl. 9 st. 1 tač. 1.
The consideration is not below market value, so law čl. 20 st. 8 is not in play and st. 7 sets the base at 600 KM; the
rulebook sets it at 500 KM. A bylaw against its law, neither yielding: no reconciling rule decides. -/
theorem conflict : GenuineConflict lawBase rulebookBase :=
  ⟨witness, collide_above_market (fun h => Option.noConfusion h) rfl (by decide), unsettled⟩

/-- A garage repairs an employee's car for 350 KM, less than its usual 400 KM; other garages ask 300 KM (tač. 2). -/
def reducedPrice : Service :=
  { point := some .nonBusinessService, consideration := 35000, marketKnown := true, marketValue := 30000,
    costs := 20000, usualPrice := 40000 }

theorem collide_reduced_price :
    reducedPrice.consideration < reducedPrice.usualPrice ∧ Collide lawBase rulebookBase reducedPrice :=
  ⟨by decide, collide_above_market (fun h => Option.noConfusion h) rfl (by decide)⟩

/-- If st. 8 prevails over st. 7, nothing collides below the market value: there law and rulebook agree. -/
theorem no_collision_below_market {s : Service} (h : s.consideration < s.marketValue) :
    ¬ Collide lawBase rulebookBase s :=
  not_collide_of_defeated_left ⟨belowMarket, List.mem_singleton.mpr rfl, h⟩

/-- Control: a price equal to the known market value satisfies both. -/
theorem no_collision_at_market {s : Service} (hk : s.marketKnown = true) (h : s.consideration = s.marketValue) :
    ¬ Collide lawBase rulebookBase s := by
  intro ⟨_, _, hc⟩
  exact hc ⟨s.consideration⟩ ⟨rfl, by
    show s.consideration = if s.marketKnown then s.marketValue else s.costs
    simp only [hk, if_true, h]⟩

/-- St. 7 read as prevailing over st. 8. -/
def lawBaseAlone : Norm Service Return := { lawBase with exceptions := [] }

/-- If st. 7 prevails, the ordinary case collides too: a repair for 100 KM that is worth 300 KM. -/
theorem conflict_if_st7_prevails : GenuineConflict lawBaseAlone rulebookBase := by
  refine ⟨{ reducedPrice with consideration := 10000 },
    ⟨Norm.applies_of_no_exceptions rfl (fun h => Option.noConfusion h),
      Norm.applies_of_no_exceptions rfl (fun h => Option.noConfusion h), ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  intro r ⟨h₁, h₂⟩
  have h₁ : r.base = 10000 := h₁
  have h₂ : r.base = 30000 := h₂
  omega

end BihLaw.Findings.Bih3213

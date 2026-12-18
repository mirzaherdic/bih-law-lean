import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0493: the final life-insurance payout: exempt except the premiums paid up to 1.200 KM a year (RS Zakon o porezu na dohodak čl. 8 st. 4 tač. 10) vs exempt except only the premiums for which the base deduction was used (Pravilnik o postupku, načinu obračuna i ostvarivanja prava na oslobađanje i prava na odbitak od poreske osnovice poreza na dohodak čl. 14 tač. 9)

Republika Srpska: Zakon o porezu na dohodak (Službeni glasnik Republike Srpske 60/15, 5/16, 66/18, 105/19, 123/20, 49/21,
119/21, 56/22, 112/23, 110/24, 114/25; 60/15 with its correction and nine amending laws applied in `corpus/`, not an
official consolidation) and the Minister of Finance's Правилник о поступку, начину обрачуна и остваривања права на
ослобађање и права на одбитак од пореске основице пореза на доходак (Službeni glasnik Republike Srpske 68/18, 6/20,
17/22), adopted 'На основу члана 10. став 12. Закона о порезу на доходак (… бр. 60/15 и 66/18)'. Formalized in MH-597.

Delegation, read first. Law čl. 10 st. 12 (the text of 66/18 čl. 2, which replaced čl. 10; later laws changed st. 1 and 3
only): 'Ministar finansija (u daljem tekstu: ministar) donosi pravilnik kojim se propisuju postupak, način obračuna i
ostvarivanja prava na odbitak od poreske osnovice i prava na oslobađanje iz člana 8. ovog zakona.' Law čl. 2 st. 4:
'Poreska oslobađanja i olakšice mogu se uvoditi samo ovim zakonom.' The delegation covers the procedure and the method
of calculating and exercising the exemptions of čl. 8, not their extent, which čl. 2 st. 4 reserves to the law; no
clause of čl. 8 yields to the rulebook (`yields` unset).

The wording on the witness's day (2026). Law čl. 8 st. 4 tač. 10: 'Porez na dohodak ostvaren po drugom osnovu ne plaća
se na: … 10) konačnu isplatu životnog osiguranja, osim iznosa uplaćene premije životnog osiguranja do 1.200 KM
godišnje,'. Its words are the 60/15 text (then čl. 8 st. 3 tač. 9); no amending law changed them: 105/19 čl. 1 made
st. 3 st. 4, 112/23 čl. 2 renumbered tač. 9 to tač. 10 (from 1 January 2024); 114/25 (from 1 January 2026) touches other
points (edit list in `scripts/corpus/amendments/`). The deduction for premiums: čl. 10 st. 1, 'Poreski obveznik ima pravo
na odbitak od poreske osnovice iz člana 7. ovog zakona za iznos uplaćene premije životnog osiguranja kod društva za
osiguranje koje posjeduje dozvolu Agencije za osiguranje Republike Srpske do 1.200 KM godišnje.' (105/19 čl. 2; before
it 66/18 čl. 2 st. 1 tač. 2, in force 1 September 2018, with the same 1.200 KM). Rulebook čl. 14 tač. 9: 'коначну
исплату животног осигурања, осим износа уплаћене премије животног осигурања за који је претходно остварено умањење
пореске основице по истом основу,' — the 68/18 text, in force 1 September 2018 (čl. 26); 6/20 changed tač. 1 and 17/22
added tač. 15–17 (edit list). `corpus/` records no later amending rulebook, but RS has no free act lists, so one cannot
be excluded. The part of the payout that is not exempt is other income (čl. 52 tač. 11: 'svi drugi novčani ili
nenovčani prihodi … ukoliko ovim zakonom nisu oslobođeni'), taxed at 13 % (čl. 4 st. 3) by withholding at payment
(čl. 59 st. 2 tač. 2).

Readings the proof rests on.
* Law tač. 10 measures the part outside the exemption by the premiums paid, each year's counted up to 1.200 KM ('do
  1.200 KM godišnje'), with no condition on the deduction of čl. 10 st. 1 having been used. The purposive reading (only
  premiums that were deducted, which is what the rulebook says) is stated in `explanation`;
  `no_collision_on_purposive_reading` shows it removes the collision.
* The rulebook's exception 'за који је претходно остварено умањење пореске основице по истом основу' covers only the
  premiums for which the čl. 10 st. 1 deduction was used; the rest of the payout is exempt. An exemption permits not
  paying tax on the part it covers.
* Amounts in fening; the witness's yearly premium is below the cap, so the per-year cap does not bite.

Modelling choices.
* Situation: a final payout of life insurance to a natural person; its amount; the premiums paid, each year's counted up
  to 1.200 KM; the premiums for which the base deduction was used (fening). Conduct: the part of the payout left
  untaxed.
* Law: a duty to leave untaxed at most the payout less the premiums (`atMost`; the subtraction stops at zero). Rulebook:
  a permission to leave untaxed up to the payout less the deducted premiums (`mayUpTo`).
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0493

open BihLaw BihLaw.Patterns

/-- A final payout of life insurance. -/
structure Payout where
  /-- It is the final payout of life insurance to a natural person (law čl. 8 st. 4 tač. 10; rulebook čl. 14 tač. 9). -/
  finalLifePayout : Bool
  /-- The amount paid out, in fening. -/
  amount : Qty .fening
  /-- The premiums paid, each year's counted up to 1.200 KM, in fening (law čl. 8 st. 4 tač. 10). -/
  premiumsWithinCap : Qty .fening
  /-- The premiums for which the deduction of law čl. 10 st. 1 was used, in fening (rulebook čl. 14 tač. 9). -/
  premiumsDeducted : Qty .fening
  deriving Repr

/-- The part the law exempts: the payout less the premiums paid up to 1.200 KM a year. -/
def lawExempt (p : Payout) : Qty .fening := ⟨p.amount.val - p.premiumsWithinCap.val⟩

/-- The part the rulebook exempts: the payout less the premiums that were deducted. -/
def rulebookExempt (p : Payout) : Qty .fening := ⟨p.amount.val - p.premiumsDeducted.val⟩

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službeni glasnik Republike Srpske 60/15, 5/16, 66/18, 105/19, 123/20, 49/21, 119/21, 56/22, 112/23, 110/24, 114/25",
    article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку, начину обрачуна и остваривања права на ослобађање и права на одбитак од пореске основице пореза на доходак",
    gazette := "Službeni glasnik Republike Srpske 68/18, 6/20, 17/22", article }

/-- Law čl. 8 st. 4 tač. 10 (with čl. 52 tač. 11): "Porez na dohodak ostvaren po drugom osnovu ne plaća se na: …
konačnu isplatu životnog osiguranja, osim iznosa uplaćene premije životnog osiguranja do 1.200 KM godišnje,"

Conditions encoded: a final payout of life insurance. Compliant: at most the payout less the premiums paid (up to
1.200 KM a year) is left untaxed. -/
def lawTaxesPremiums : Norm Payout (Qty .fening) :=
  { source := lawSrc "čl. 8 st. 4 tač. 10"
    scope := fun p => p.finalLifePayout = true
    deontic := atMost lawExempt }

/-- Rulebook čl. 14 tač. 9: "Порез на доходак остварен по другом основу не плаћа се на: … коначну исплату животног
осигурања, осим износа уплаћене премије животног осигурања за који је претходно остварено умањење пореске основице
по истом основу,"

Conditions encoded: a final payout of life insurance. Allowed: leaving untaxed up to the payout less the premiums that
were deducted. -/
def rulebookExemptsUndeducted : Norm Payout (Qty .fening) :=
  { source := rulebookSrc "čl. 14 tač. 9"
    scope := fun p => p.finalLifePayout = true
    deontic := mayUpTo rulebookExempt }

/-- Witness: a person paid a life-insurance premium of 1.000 KM a year from 2019 to 2025 (7.000 KM) and never claimed the
deduction; in 2026 the final payout is 8.000 KM. -/
def witness : Payout :=
  { finalLifePayout := true, amount := km 8000, premiumsWithinCap := km 7000, premiumsDeducted := km 0 }

theorem collide : Collide rulebookExemptsUndeducted lawTaxesPremiums witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    clash_mayUpTo_atMost (hp := rulebookExempt) (hd := lawExempt) (by decide)⟩

/-- The witness in words: of the 8.000 KM payout, the law exempts only 1.000 KM: the 7.000 KM equal to the premiums
paid (each year within 1.200 KM) are outside the exemption and taxed as other income. The rulebook's exception covers
only premiums for which the deduction was used, none here, so it exempts the whole 8.000 KM. Leaving 8.000 KM untaxed
is allowed by the rulebook and forbidden by the law. The rulebook is a bylaw of the law and neither yields, so no
reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict rulebookExemptsUndeducted lawTaxesPremiums :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Wherever fewer premiums were deducted than paid within the cap, and the payout exceeds the deducted ones, the texts
collide. -/
theorem collide_of (p : Payout) (hf : p.finalLifePayout = true) (hd : p.premiumsDeducted < p.premiumsWithinCap)
    (ha : p.premiumsDeducted < p.amount) : Collide rulebookExemptsUndeducted lawTaxesPremiums p := by
  refine ⟨Norm.applies_of_no_exceptions rfl hf, Norm.applies_of_no_exceptions rfl hf,
    clash_mayUpTo_atMost (hp := rulebookExempt) (hd := lawExempt) ?_⟩
  have h1 : p.premiumsDeducted.val < p.premiumsWithinCap.val := hd
  have h2 : p.premiumsDeducted.val < p.amount.val := ha
  show p.amount.val - p.premiumsWithinCap.val < p.amount.val - p.premiumsDeducted.val
  omega

/-- Control: a taxpayer who used the deduction for every premium within the cap is treated alike by both texts. -/
theorem no_collision_all_deducted (p : Payout) (h : p.premiumsDeducted = p.premiumsWithinCap) :
    ¬ Collide rulebookExemptsUndeducted lawTaxesPremiums p := by
  intro ⟨_, _, hc⟩
  apply not_clash_mayUpTo_atMost (hp := rulebookExempt) (hd := lawExempt) _ hc
  show p.amount.val - p.premiumsDeducted.val ≤ p.amount.val - p.premiumsWithinCap.val
  rw [h]
  exact Nat.le_refl _

/-- The law read by its purpose: only the premiums that were deducted are outside the exemption. -/
def lawPurposive : Norm Payout (Qty .fening) :=
  { lawTaxesPremiums with deontic := atMost rulebookExempt }

/-- Control: on the purposive reading of the law the rulebook allows nothing the law forbids. -/
theorem no_collision_on_purposive_reading (p : Payout) : ¬ Collide rulebookExemptsUndeducted lawPurposive p :=
  fun ⟨_, _, hc⟩ => not_clash_mayUpTo_atMost (hp := rulebookExempt) (hd := rulebookExempt) (Nat.le_refl _) hc

end BihLaw.Findings.Bih0493

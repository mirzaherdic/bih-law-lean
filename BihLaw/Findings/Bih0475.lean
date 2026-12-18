import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0475: withholding tax an FBiH resident paid in a state without a double-tax treaty: FBiH profit tax reduced by the tax paid (FBiH Zakon o porezu na dobit čl. 32 st. 4) vs a credit of at most 10 % of the income (5 % for dividends) (Pravilnik o primjeni Zakona o porezu na dobit čl. 54 st. 4)

Zakon o porezu na dobit (FBiH; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation; 15/20 changed čl. 16, 18, 19 and 49 only, so čl. 32 is the 15/16 text, in force since the eighth day
after its publication, čl. 62) and the Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dobit
(Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26;
the Tax Administration's consolidation of 3 June 2026, corrected after a comparison with 88/16 and the eleven amending
rulebooks), adopted under čl. 60 st. 1 of the law. No amending rulebook touches čl. 54 (read in MH-567: the amending
acts' instructions name čl. 1, 4, 12, 36, 41, 42, 47, 55, 57, 61, 62, 91, 93–95, 99, 101–119 and 121; 11/17, a scan,
writes čl. 1, 38, 89, 92, 107, 110 and 118 by `meta.json`), so čl. 54 is the 88/16 text, in force since the eighth day
after its publication in 2016 (čl. 126). Formalized in MH-567.

Law čl. 32 st. 2: a resident company's profit from operations outside BiH: the FBiH tax 'umanjuje se za iznos poreza
koji je platio ili treba platiti na dobit ostvarenu izvan teritorije Bosne i Hercegovine'; st. 3: 'Umanjenje poreza na
dobit predviđeno st. (1) i (2) ovog člana ne može preći iznos poreza koji bi se inače platio za taj iznos dobiti …';
st. 4: 'Ukoliko tokom poreznog perioda rezident Federacije ostvaruje prihod izvan teritorije Bosne i Hercegovine, porez
na dobit koji taj rezident treba platiti u Federaciji umanjuje se za iznos poreza po odbitku koji je platio izvan
teritorije Bosne i Hercegovine.'; st. 5: 'Odredbe iz st. (3) i (4) ovog člana primjenjuju se u skladu sa članom 35.
ovog zakona.' (čl. 35: treaties ratified by BiH apply and prevail.)
Rulebook čl. 54 st. 1: withholding tax a taxpayer of law čl. 3 st. 1–3 or čl. 4 st. 2 paid abroad 'za prihod ostvaren
povremenim obavljanjem djelatnosti izvan teritorija Bosne i Hercegovine, priznaje se kao porezni kredit'; st. 2 tač.
a: the income is in the tax base; st. 4: 'Ukoliko je plaćen porez u državi s kojom Bosna i Hercegovina nema potpisan
Ugovor o izbjegavanju dvostrukog oporezivanja, porezni kredit priznaje se u visini poreza po odbitku od 5% za dividendu
odnosno 10% za sve ostale prihode.'

Modelling choices.
* Situation: a resident FBiH company's income from an occasional activity outside BiH in one tax period, in a state
  with which BiH has no double-tax treaty; whether the income is a dividend; the gross income, the withholding tax paid
  there and the company's FBiH profit tax before the credit, in fening; whether the income is in the FBiH tax base.
  Conduct: the reduction of FBiH profit tax the company claims for that withholding tax, in fening.
* Law čl. 32 st. 4 is read as a permission to reduce the FBiH tax by up to the withholding tax paid abroad, as long as
  the FBiH tax covers it. Its words set no ceiling: the ceiling of st. 3 is written for 'st. (1) i (2)' only, and
  st. 5 refers st. 3 and 4 to the treaties of čl. 35, which do not reach a treaty-less state. The reading that st. 4
  carries an unwritten ceiling (the FBiH tax on that income, as an ordinary credit would) is **not** followed; on that
  reading there is no collision for income other than dividends, because the FBiH rate is 10 % of the tax base (law čl. 31:
  'Porez na dobit plaća se po stopi od 10% na poreznu osnovicu'), which on that income is at most 10 % of the gross. This is the doubt the finding records.
* Rulebook čl. 54 st. 4 is a duty (a ceiling): the credit is recognised 'u visini' of a withholding tax of 10 % (5 % for
  a dividend) of the income, so a claim above that amount is not allowed. Whether st. 4 also grants that amount when
  less was paid is left open: the witness paid more. St. 2 tač. b ('porez je plaćen … u skladu s odredbama Ugovora')
  is read as displaced by st. 4 for treaty-less states; read the other way, the rulebook allows no credit at all there
  and the collision is larger.
* The shares are computed exactly: 10 % of a whole number of fening is rounded down (`/ 10`), which only lowers the
  rulebook's ceiling in the model by less than one fening; the witness's income is a multiple of ten fening.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0475

open BihLaw BihLaw.Patterns

/-- A resident FBiH company's income from abroad in one tax period, with the tax withheld on it there. -/
structure ForeignIncome where
  /-- The recipient is a resident FBiH profit taxpayer (law čl. 3 st. 1). -/
  resident : Bool
  /-- The income comes from an occasional activity outside BiH (rulebook čl. 54 st. 1). -/
  occasionalAbroad : Bool
  /-- BiH has a double-tax treaty with the state where the tax was withheld. -/
  treaty : Bool
  /-- The income is a dividend. -/
  dividend : Bool
  /-- The income is included in the FBiH tax base (rulebook čl. 54 st. 2 tač. a). -/
  inBase : Bool
  /-- The gross income, in fening. -/
  gross : Nat
  /-- The withholding tax paid in that state, in fening. -/
  withheld : Nat
  /-- The company's FBiH profit tax for the period before this credit, in fening. -/
  fbihTax : Nat
  deriving Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- The rulebook's credit: a withholding tax of 5 % of a dividend, 10 % of other income, in fening (rounded down). -/
def rulebookCredit (f : ForeignIncome) : Qty .fening :=
  ⟨if f.dividend then f.gross / 20 else f.gross / 10⟩

/-- Law čl. 32 st. 4: "Ukoliko tokom poreznog perioda rezident Federacije ostvaruje prihod izvan teritorije Bosne i
Hercegovine, porez na dobit koji taj rezident treba platiti u Federaciji umanjuje se za iznos poreza po odbitku koji je
platio izvan teritorije Bosne i Hercegovine."

Conditions encoded: a resident, income outside BiH, withholding tax paid there, and FBiH tax at least that amount (so
the reduction is fully usable). No treaty (st. 5 with čl. 35 do not reach the case). Allowed: a reduction up to the
withholding tax paid. -/
def reducedByTaxPaid : Norm ForeignIncome (Qty .fening) :=
  { source := lawSrc "čl. 32 st. 4"
    scope := fun f => f.resident = true ∧ f.treaty = false ∧ 0 < f.withheld ∧ f.withheld ≤ f.fbihTax
    deontic := mayUpTo fun f => ⟨f.withheld⟩ }

/-- Rulebook čl. 54 st. 4: "Ukoliko je plaćen porez u državi s kojom Bosna i Hercegovina nema potpisan Ugovor o
izbjegavanju dvostrukog oporezivanja, porezni kredit priznaje se u visini poreza po odbitku od 5% za dividendu odnosno
10% za sve ostale prihode."

Conditions encoded: a resident taxpayer (st. 1), income from an occasional activity outside BiH (st. 1), included in
the base (st. 2 tač. a), tax paid in a state without a treaty. Compliant: a credit of at most 5 % (dividend) or 10 %
(other income) of the income. -/
def cappedCredit : Norm ForeignIncome (Qty .fening) :=
  { source := rulebookSrc "čl. 54 st. 4"
    scope := fun f => f.resident = true ∧ f.occasionalAbroad = true ∧ f.inBase = true ∧ f.treaty = false ∧
      0 < f.withheld
    deontic := atMost rulebookCredit }

/-- Witness: a 100.000,00 KM service fee, 20.000,00 KM withheld abroad, FBiH tax 50.000,00 KM before the credit. -/
def witness : ForeignIncome :=
  { resident := true, occasionalAbroad := true, treaty := false, dividend := false, inBase := true,
    gross := 10000000, withheld := 2000000, fbihTax := 5000000 }

theorem collide : Collide reducedByTaxPaid cappedCredit witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩,
    clash_mayUpTo_atMost (by decide)⟩

/-- The witness in words: an FBiH company performs a one-off consulting job for a client in a state with which BiH has
no double-tax treaty and is paid a fee of 100.000,00 KM, of which that state withholds 20 %, 20.000,00 KM. The fee is in
the company's FBiH tax base, and its FBiH profit tax for the year before the credit is 50.000,00 KM. Law čl. 32 st. 4
reduces the FBiH tax by the withholding tax paid abroad, 20.000,00 KM; rulebook čl. 54 st. 4 recognises a credit of
10 % of the fee, 10.000,00 KM, so the company may not claim the other 10.000,00 KM the law grants. The rulebook forbids
what the law allows. It is a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names
the law). -/
theorem conflict : GenuineConflict reducedByTaxPaid cappedCredit :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: in a state with a treaty, the rulebook's paragraph does not govern (and the law's paragraph, as modelled,
gives way to the treaty), so nothing collides. -/
theorem no_collision_with_treaty (f : ForeignIncome) (h : f.treaty = true) :
    ¬ Collide reducedByTaxPaid cappedCredit f := by
  intro ⟨⟨⟨_, ht, _⟩, _⟩, _, _⟩
  rw [h] at ht
  exact Bool.noConfusion ht

/-- Control: where the tax withheld abroad is no more than the rulebook's 10 % (5 % for a dividend), the two agree. -/
theorem no_collision_within_rate (f : ForeignIncome) (h : f.withheld ≤ (rulebookCredit f).val) :
    ¬ Collide reducedByTaxPaid cappedCredit f := by
  intro ⟨_, _, c, hc, hn⟩
  apply hn
  have a : c.val ≤ f.withheld := hc
  show c.val ≤ (rulebookCredit f).val
  omega

end BihLaw.Findings.Bih0475

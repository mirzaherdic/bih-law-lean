import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0078: fee for the right granted to power plants built earlier: a percentage of last year's electricity revenue (RS Zakon o koncesijama čl. 30a st. 2, 16/18) vs a percentage of the planned investment for every electricity concession (Pravilnik o koncesionim naknadama 79/18 čl. 3 st. 1–2)

Zakon o koncesijama of Republika Srpska (Službeni glasnik Republike Srpske 59/13, 16/18, 70/20, 111/21;
the corpus's consolidation, not an official consolidated text; čl. 30a inserted by 16/18 and not amended
since) and the Minister of Industry, Energy and Mining's Правилник о концесионим накнадама и гаранцијама у
области електроенергетике, енергената, рударства и геологије (Službeni glasnik Republike Srpske 79/18),
adopted under the law's čl. 30n and 31. Formalized in MH-313.

The law: the fee for the right granted (the one-off fee, čl. 29 st. 3 tač. a) in electricity, energy
sources, mining and geology is a percentage of the concessionaire's planned investment, 0,5 % to 5 %
(čl. 30a st. 1); 'Izuzetno od stava 1.', for enterprises producing electricity in facilities built
earlier, it 'izračunava se procentualno od godišnjeg prihoda ostvarenog proizvodnjom električne energije za
prethodnu poslovnu godinu': 0,5 % for hydro and 0,2 % for thermal power plants (st. 2). The rulebook: the
criterion for that fee in the same fields 'је висина планиране инвестиције' stated in the economic
feasibility study or the initiative (čl. 3 st. 1), and in electricity, energy sources and mining the fee is
5 %, 3 %, 1 % or 0,5 % of the planned investment by its size (st. 2). It has no rule for facilities built
earlier.

Modelling choices.
* Situation: one concession for the right granted, with its field, whether it is for producing
  electricity in a facility built earlier, the kind of plant, last year's revenue from electricity, the
  planned investment stated in the study or initiative, whether the fee is fixed while the rulebook is in
  force (from 4 September 2018, the eighth day after 27 August 2018, čl. 15), and whether in an award
  procedure the tenderer offered a higher fee (rulebook čl. 9).
* Conduct: the one-off fee fixed in the contract, in KM. Each text fixes one amount ('izračunava se',
  'утврђује се … како слиједи'); amounts are compared as fee × 1000 = rate in per mille × base.
* Rulebook čl. 9 (a higher fee the tenderer offers itself) is an `Exception` of čl. 3: where it holds, the
  rulebook's amount is a floor, not the fee.
* The law's čl. 30a st. 3 (public enterprises to conclude contracts for the remaining life of power plants
  by 31 March 2018) does not limit st. 2, which covers 'preduzeća koja proizvode električnu energiju u
  ranije izgrađenim objektima' with no date. A contract concluded on or after 4 September 2018 is under
  both texts.
* Neither text yields to the other: the rulebook's čl. 2 st. 1 ('у складу са одредбама Закона …, овим
  правилником и уговором') lists sources, it does not give way. The law empowers the rulebook to set
  criteria and amounts (čl. 31 st. 1, čl. 30n), not to depart from čl. 30a st. 2.
-/

namespace BihLaw.Findings.Bih0078

inductive Field where
  | electricity
  | energySources
  | mining
  | geology
  deriving Repr, DecidableEq

inductive Plant where
  | hydro
  | thermal
  | other
  deriving Repr, DecidableEq

/-- A concession, as far as its fee for the right granted is fixed. Amounts in KM. -/
structure Concession where
  field : Field
  /-- For an enterprise producing electricity in a facility built earlier (čl. 30a st. 2). -/
  earlierBuilt : Bool
  plant : Plant
  /-- Annual revenue from producing electricity in the previous business year. -/
  revenuePrev : Nat
  /-- The planned investment stated in the feasibility study or the initiative. -/
  plannedInvestment : Nat
  /-- The fee is fixed on or after 4 September 2018, when the rulebook entered into force. -/
  underRulebook : Bool
  /-- In the award procedure the tenderer itself offered a higher fee (rulebook čl. 9). -/
  higherOffer : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o koncesijama",
    gazette := "Službeni glasnik Republike Srpske 59/13, 16/18, 70/20, 111/21", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о концесионим накнадама и гаранцијама у области електроенергетике, енергената, рударства и геологије",
    gazette := "Službeni glasnik Republike Srpske 79/18", article }

/-- The law's rate in per mille of last year's revenue (čl. 30a st. 2 tač. a–b). -/
def lawRate : Plant → Nat
  | .hydro => 5
  | .thermal => 2
  | .other => 0

/-- The rulebook's rate in per mille of the planned investment (čl. 3 st. 2 tač. 1–4). -/
def rulebookRate (investment : Nat) : Nat :=
  if investment ≤ 10000000 then 50
  else if investment ≤ 50000000 then 30
  else if investment ≤ 100000000 then 10
  else 5

/-- RS Zakon o koncesijama čl. 30a st. 2: "Izuzetno od stava 1. ovog člana, koncesiona naknada za
ustupljeno pravo za preduzeća koja proizvode električnu energiju u ranije izgrađenim objektima izračunava
se procentualno od godišnjeg prihoda ostvarenog proizvodnjom električne energije za prethodnu poslovnu
godinu, i to: a) za hidroelektrane 0,5%, b) za termoelektrane 0,2%."

Conditions encoded: the field of electricity; an enterprise producing electricity in a facility built
earlier; a hydro or thermal power plant (the only kinds the paragraph prices). Compliant: the fee is the
rate of last year's electricity revenue. -/
def earlierBuiltFee : Norm Concession Nat :=
  { source := lawSource "čl. 30a st. 2"
    scope := fun k => k.field = .electricity ∧ k.earlierBuilt = true ∧
      (k.plant = .hydro ∨ k.plant = .thermal)
    deontic := .duty fun k fee => fee * 1000 = lawRate k.plant * k.revenuePrev }

/-- Rulebook čl. 9: "Концесиона накнада из члана 2. став 2. овог правилника може бити и већа од накнаде
утврђене на начин прописан овим правилником, у случају када у поступку додјеле концесије понуђач сам
понуди већи износ накнаде." -/
def offeredMore : Exception Concession :=
  { source := rulebookSource "čl. 9", holds := fun k => k.higherOffer = true }

/-- Rulebook čl. 3 st. 1: "Критеријум за одређивање концесионе накнаде за уступљено право у области
електроенергетике, енергената, рударства и геологије је висина планиране инвестиције, исказане у студији
економске оправданости за предметну концесију или у иницијативи за покретање поступка за додјелу
концесије." St. 2: "Концесиона накнада за уступљено право у области електроенергетике, енергената и
рударства утврђује се процентуално од вриједности планиране инвестиције у распону од 0,5% до 5%, како
слиједи: 1) за инвестиције до 10.000.000 КМ је 5%, 2) за инвестиције вриједности веће од 10.000.000 КМ до
50.000.000 КМ је 3%, 3) за инвестиције вриједности веће од 50.000.000 КМ до 100.000.000 КМ је 1%, 4) за
инвестиције веће од 100.000.000 КМ је 0,5%."

Conditions encoded: electricity, energy sources or mining (geology has 2 %, st. 3); the fee fixed while
the rulebook is in force; čl. 9 as an exception. Compliant: the fee is the rate of the planned
investment. -/
def investmentFee : Norm Concession Nat :=
  { source := rulebookSource "čl. 3 st. 1–2"
    scope := fun k => (k.field = .electricity ∨ k.field = .energySources ∨ k.field = .mining) ∧
      k.underRulebook = true
    exceptions := [offeredMore]
    deontic := .duty fun k fee => fee * 1000 = rulebookRate k.plannedInvestment * k.plannedInvestment }

/-- Witness: a contract concluded in 2019 for the remaining life of a hydro power plant built earlier,
with 100 000 000 KM of electricity revenue last year and a planned refurbishment of 20 000 000 KM in the
study; no award procedure, no higher offer. -/
def witness : Concession :=
  { field := .electricity, earlierBuilt := true, plant := .hydro, revenuePrev := 100000000,
    plannedInvestment := 20000000, underRulebook := true, higherOffer := false }

theorem collide : Collide earlierBuiltFee investmentFee witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩, ⟨⟨Or.inl rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [investmentFee, List.mem_singleton] at he
    subst he
    simp [offeredMore, witness]
  · intro fee ⟨h1, h2⟩
    simp [witness, lawRate, rulebookRate] at h1 h2
    omega

/-- The witness in words: a public enterprise concludes in 2019 a concession contract for the remaining
life of a hydro power plant built earlier; last year it earned 100 000 000 KM from electricity, and the
study states a planned investment of 20 000 000 KM. The law fixes the fee for the right granted at 0,5 % of
the revenue, 500 000 KM; the rulebook at 3 % of the investment, 600 000 KM. The contract cannot fix both.
The rulebook is a bylaw of the law it departs from and neither text yields to the other, so no rule
reconciles them (specialis and posterior do not reach across ranks): the collision is genuine. -/
theorem conflict : GenuineConflict earlierBuiltFee investmentFee :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (k : Concession) (ha : earlierBuiltFee.applies k) (hb : investmentFee.applies k) :
    Prevails earlierBuiltFee investmentFee k :=
  (superior_beats_posterior (a := earlierBuiltFee) (b := investmentFee) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0078

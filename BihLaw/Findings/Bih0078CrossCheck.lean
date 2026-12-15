import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0078, cross-check (MH-314)

Second formalization, written without reading `BihLaw.Findings.Bih0078` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-koncesijama/` (59/13 with 16/18, 70/20 and 111/21 applied; čl. 30a added by
16/18) and
`corpus/rs/pravilnik-o-koncesionim-naknadama-i-garancijama-u-oblasti-elektroenergetike-energenata-rudarstva-i-geologije/`
(79/18).

**The law.** Zakon o koncesijama (Službeni glasnik Republike Srpske 59/13, 16/18, 70/20, 111/21):

* čl. 2: a concession is granted "uz plaćanje koncesione naknade".
* čl. 30a st. 1: "Koncesiona naknada za ustupljeno pravo u oblasti elektroenergetike, energenata,
  rudarstva i geologije utvrđuje se procentualno od vrijednosti planirane investicije koncesionara u
  rasponu od 0,5% do 5%."
* čl. 30a st. 2: "Izuzetno od stava 1. ovog člana, koncesiona naknada za ustupljeno pravo za
  preduzeća koja proizvode električnu energiju u ranije izgrađenim objektima izračunava se
  procentualno od godišnjeg prihoda ostvarenog proizvodnjom električne energije za prethodnu poslovnu
  godinu, i to: a) za hidroelektrane 0,5%, b) za termoelektrane 0,2%."
* čl. 30a st. 3: "Za preostali radni vijek energetskih objekata u kojima se proizvodi električna
  energija javna preduzeća dužna su zaključiti ugovore o koncesiji do 31. marta 2018. godine, u skladu
  sa ovim zakonom."
* čl. 31 st. 1 and čl. 30n: the competent ministries set the amount of the fee by rulebooks "o
  kriterijumima za određivanje visine koncesione naknade".

**The bylaw.** Правилник о концесионим накнадама и гаранцијама у области електроенергетике,
енергената, рударства и геологије (Službeni glasnik Republike Srpske 79/18; in force on the eighth
day after publication on 27 August 2018, čl. 15):

* čl. 2 st. 2: the fee consists of "1) концесионе накнаде за уступљено право (једнократна накнада)"
  and "2) концесионе накнаде за коришћење".
* čl. 3 st. 1: "Критеријум за одређивање концесионе накнаде за уступљено право у области
  електроенергетике, енергената, рударства и геологије је висина планиране инвестиције, исказане у
  студији економске оправданости за предметну концесију или у иницијативи за покретање поступка за
  додјелу концесије."
* čl. 3 st. 2: "Концесиона накнада за уступљено право у области електроенергетике, енергената и
  рударства утврђује се процентуално од вриједности планиране инвестиције у распону од 0,5% до 5%, како
  слиједи: 1) за инвестиције до 10.000.000 КМ је 5%, 2) за инвестиције вриједности веће од 10.000.000
  КМ до 50.000.000 КМ је 3%, 3) … веће од 50.000.000 КМ до 100.000.000 КМ је 1%, 4) за инвестиције
  веће од 100.000.000 КМ је 0,5%."

The Pravilnik has no rule for plants built earlier.

**The collision.** A concession for the remaining working life of a hydropower plant built before
the concession, whose fee for the right granted is determined after the Pravilnik entered into
force. Last business year the plant earned 100 000 000 KM from electricity; the feasibility study
plans a 20 000 000 KM investment (refurbishment). The law: 0,5 % of 100 000 000 KM = 500 000 KM. The
Pravilnik: 3 % of 20 000 000 KM = 600 000 KM. A bylaw against its law, neither yielding: genuine
(`conflict`); the law is the one to apply (`law_prevails`).

**Readings.**

* "preduzeća koja proizvode električnu energiju u ranije izgrađenim objektima": an enterprise
  producing electricity in a plant that already existed when the concession is granted (st. 3
  names the public enterprises' plants; st. 2 itself is not limited to public enterprises). The
  witness is a hydropower plant (tač. a).
* The Pravilnik governs fees determined while it is in force (from 4 September 2018); a contract
  concluded by 31 March 2018 (st. 3) predates it. The witness's fee is determined later (a contract
  concluded late, or a private producer's), which st. 3's deadline does not exclude.
* The planned investment of an earlier-built plant: a concession for an existing plant may plan
  none (refurbishment only, or nothing). With none the Pravilnik's fee is 5 % of 0 = 0 KM and the
  collision is the same (0,5 % of revenue is more). The witness plans 20 000 000 KM.
* Pravilnik čl. 2 st. 1 ("у складу са одредбама Закона …, овим правилником и уговором о концесији")
  says where the fee's rules are; it is not a clause by which čl. 3 yields to the law, so no `yields`.
* Pravilnik čl. 9 (a higher fee the tenderer itself offers in an award procedure) is an exception of
  čl. 3, not met in the witness. Added after the comparison with the first module.
* The Pravilnik might be read as implementing only čl. 30a st. 1 (new investments), leaving st. 2 to
  apply directly; its čl. 3 says "у области електроенергетике" with no such limit.
* Amounts in whole KM; "0,5%" is `1000 · fee = 5 · revenue`, "3%" is `100 · fee = 3 · investment`.
-/

namespace BihLaw.Findings.Bih0078CrossCheck

/-! Conduct: the fee for the right granted, in whole KM (`Nat`). -/

open BihLaw

inductive PlantKind where
  | hydro
  | thermal
  | other
  deriving Repr, DecidableEq

/-- A concession whose fee for the right granted is being determined. -/
structure Situation where
  /-- the concession is in the area of electricity (elektroenergetika) -/
  electricity : Bool
  /-- the concessionaire produces electricity in a plant built earlier (čl. 30a st. 2) -/
  earlierBuiltPlant : Bool
  kind : PlantKind
  /-- the fee is determined while the Pravilnik 79/18 is in force -/
  underPravilnik : Bool
  /-- revenue from electricity production in the previous business year (KM) -/
  lastYearRevenue : Nat
  /-- the planned investment in the feasibility study or initiative (KM) -/
  plannedInvestment : Nat
  /-- in the award procedure the tenderer itself offered a higher fee (Pravilnik čl. 9; added after
  the comparison with the first module) -/
  higherOffer : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o koncesijama",
    gazette := "Službeni glasnik Republike Srpske 59/13, 16/18, 70/20, 111/21", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о концесионим накнадама и гаранцијама у области електроенергетике, енергената, рударства и геологије",
    gazette := "Službeni glasnik Republike Srpske 79/18", article }

/-- The law's percentage of last year's revenue, in tenths of a percent (st. 2 tač. a, b). -/
def lawRate : PlantKind → Nat
  | .hydro => 5
  | .thermal => 2
  | .other => 0

/-- čl. 30a st. 2. Conditions: the fee for the right granted for "preduzeća koja proizvode
električnu energiju u ranije izgrađenim objektima", a hydro- or thermal power plant. Duty: the fee is
0,5 % (hydro) or 0,2 % (thermal) of last year's revenue from electricity. -/
def lawFee : Norm Situation Nat :=
  { source := lawSrc "čl. 30a st. 2",
    scope := fun s => s.electricity = true ∧ s.earlierBuiltPlant = true ∧
      (s.kind = .hydro ∨ s.kind = .thermal),
    deontic := .duty fun s c => 1000 * c = lawRate s.kind * s.lastYearRevenue }

/-- The Pravilnik's percentage of the planned investment (čl. 3 st. 2 tač. 1–4), in tenths of a
percent. -/
def pravRate (inv : Nat) : Nat :=
  if inv ≤ 10000000 then 50
  else if inv ≤ 50000000 then 30
  else if inv ≤ 100000000 then 10
  else 5

/-- Pravilnik čl. 9: "Концесиона накнада из члана 2. став 2. овог правилника може бити и већа од
накнаде утврђене на начин прописан овим правилником, у случају када у поступку додјеле концесије
понуђач сам понуди већи износ накнаде." Added after the comparison (MH-314): the first module has it,
this one had missed it; it does not touch the witness. -/
def offeredMore : Exception Situation :=
  { source := pravSrc "čl. 9", holds := fun s => s.higherOffer = true }

/-- Pravilnik čl. 3 st. 1, 2. Conditions: the fee for the right granted in the area of electricity,
determined while the Pravilnik is in force. Duty: the fee is the band's percentage of the planned
investment. Exception: čl. 9. -/
def pravFee : Norm Situation Nat :=
  { source := pravSrc "čl. 3 st. 2",
    scope := fun s => s.electricity = true ∧ s.underPravilnik = true,
    exceptions := [offeredMore],
    deontic := .duty fun s c => 1000 * c = pravRate s.plannedInvestment * s.plannedInvestment }

/-- The witness: an earlier-built hydropower plant, 100 000 000 KM revenue last year, 20 000 000 KM
planned investment, fee determined under the Pravilnik. -/
def witness : Situation :=
  { electricity := true, earlierBuiltPlant := true, kind := .hydro, underPravilnik := true,
    lastYearRevenue := 100000000, plannedInvestment := 20000000, higherOffer := false }

theorem collide : Collide lawFee pravFee witness := by
  refine ⟨⟨⟨rfl, rfl, Or.inl rfl⟩, fun e he => by cases he⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he
    simp [pravFee] at he
    subst he
    simp [offeredMore, witness]
  intro c ⟨h1, h2⟩
  have h1' : 1000 * c = 5 * 100000000 := h1
  have h2' : 1000 * c = 30 * 20000000 := h2
  omega

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled lawFee pravFee ∧ ¬ Settled pravFee lawFee :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails lawFee pravFee witness :=
  (superior_beats_posterior (a := lawFee) (b := pravFee) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- An earlier-built hydropower plant with 100 000 000 KM revenue last year and a planned
investment of 20 000 000 KM: the law sets its fee for the right granted at 500 000 KM (0,5 % of
revenue), the Pravilnik at 600 000 KM (3 % of the investment). -/
theorem conflict : GenuineConflict lawFee pravFee :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0078CrossCheck

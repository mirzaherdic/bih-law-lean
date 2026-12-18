import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0491: a pooled asset bought during the tax period: the group value of that period grows by its acquisition value (RS Zakon o porezu na dobit čl. 12 st. 4 tač. 1) vs only by the share for the months of use, the rest in the next period (Pravilnik o amortizaciji stalnih sredstava u poreske svrhe čl. 7 st. 7 and 8)

Republika Srpska: Zakon o porezu na dobit (Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25; 94/15 with
the four amending laws applied in `corpus/`, not an official consolidation) and the Minister of Finance's Правилник о
амортизацији сталних средстава у пореске сврхе (Službeni glasnik Republike Srpske 96/17), adopted 'На основу члана 12а.
став 8. Закона о порезу на добит (… бр. 94/15 и 1/17)'. Formalized in MH-597.

Delegation, read first. Law čl. 12a st. 9: 'Ministar donosi pravilnik kojim se detaljnije propisuje poreski tretman
amortizacije stalnih sredstava.' 1/17 čl. 6 inserted čl. 12a with this paragraph as st. 8; 58/19 čl. 4 inserted a new
st. 4 and renumbered it st. 9, unchanged in its words. Čl. 61 tač. 2 lists the 'Pravilnik o amortizaciji stalnih
sredstava u poreske svrhe (član 12a. stav 8)'. 'Detaljnije propisuje' is read as letting the Minister settle what the
law leaves open, not change an amount the law fixes; no clause of čl. 12 yields to the rulebook (`yields` unset).

Who wrote each provision, and when. Law čl. 12 as a whole is the text of 1/17 čl. 5 (which replaced the article; in force
1 January 2017, 1/17 čl. 22); the edit list in `scripts/corpus/amendments/` has no later edit of čl. 12 (58/19 touches
čl. 12a only, 48/24 and 114/25 neither). Rulebook čl. 7 is the 96/17 text, in force on the eighth day after publication
(čl. 11; signed 13 October 2017); `corpus/` records no amending act, but RS has no free act lists, so a later amendment
cannot be excluded. The witness's tax period is 2026, when both texts govern.

The texts.
* Law čl. 12 st. 3: depreciation 'primjenom degresivne metode na grupisana sredstva prema sljedećim amortizacionim
  stopama na grupe sredstava: 1) kompjuteri, informacioni sistemi, softveri i serveri – 40% i 2) oprema i ostala
  sredstva – 20%.' St. 4: 'Osnovicu za obračun amortizacije stalnih sredstava iz stava 3. ovog člana predstavlja
  neamortizovana vrijednost grupe sredstava u poreskom periodu, pri čemu se vrijednost grupe sredstava: 1) uvećava za
  nabavnu vrijednost sredstva, iznos ulaganja u poboljšanja, obnovu i rekonstrukciju stalnih sredstava u grupi, ukoliko
  se navedeni iznos ulaganja uključuje u nabavnu vrijednost pojedinačnih sredstava u skladu sa propisima kojima se
  uređuje računovodstvo, …'.
* Rulebook čl. 7 st. 7: 'Стална средства која су набављена у току пореског периода, односно код којих је улагање
  извршено у току пореског периода сврставају се у одговарајућу групу, почевши од првог дана у сљедећем мјесецу, у
  износу набавне вриједности, односно висини улагања која одговара сразмјерно броју мјесеци употребе у том пореском
  периоду.' St. 8: 'Преостали износ набавне вриједности сталних средстава из става 7. овог члана сврстава се у
  одговарајућу групу средстава у сљедећем пореском периоду.' (Rulebook čl. 5 and 6 are the assets of law čl. 12 st. 3
  tač. 2 and 1; čl. 7 st. 2 enters them 'почетно' at acquisition value.)

Readings the proof rests on.
* Law čl. 12 st. 4 tač. 1 fixes the increase of the group value 'u poreskom periodu' as the asset's acquisition value:
  for an asset acquired in the period, the base of that period includes its whole acquisition value. The words name the
  amount ('za nabavnu vrijednost sredstva'), not a share of it. The other reading (the law leaves open when the value
  enters, so the rulebook's split over two periods is detail) is stated in `explanation`; on it there is no conflict.
* Rulebook st. 7: the months of use are counted from the first day of the month after the acquisition to the end of the
  period ('почевши од првог дана у сљедећем мјесецу … сразмјерно броју мјесеци употребе у том пореском периоду'), so an
  asset bought during the period has at most 11 months of use in it; the share is acquisition value × months / 12. The
  rulebook says nothing on rounding: the model rounds down in fening, and the witness's share is exact.
* The tax period is the calendar year (the witness's is); the asset is put into use when bought.

Modelling choices.
* Situation: an asset of a degressive group (law čl. 12 st. 3; rulebook čl. 5, 6) acquired during the tax period, its
  acquisition value (fening) and its months of use in that period. Conduct: the amount by which the group value of that
  period grows on its account.
* Both norms fix the amount (`exactly`); two different amounts clash (`clash_exactly`).
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0491

open BihLaw BihLaw.Patterns

/-- An asset acquired during a tax period. -/
structure Acquisition where
  /-- The asset belongs to a degressive group: computers, information systems, software and servers, or equipment and
  other assets (law čl. 12 st. 3; rulebook čl. 5, 6). -/
  pooled : Bool
  /-- It was acquired during the tax period (rulebook čl. 7 st. 7; law čl. 12 st. 4 'u poreskom periodu'). -/
  acquiredInPeriod : Bool
  /-- Its acquisition value, in fening. -/
  value : Qty .fening
  /-- Its months of use in the period, counted from the first day of the next month (rulebook čl. 7 st. 7). -/
  monthsOfUse : Nat
  deriving Repr

/-- The rulebook's share for the months of use (rounded down in fening). -/
def share (a : Acquisition) : Qty .fening := ⟨a.value.val * a.monthsOfUse / 12⟩

/-- What rulebook st. 8 moves to the next period. -/
def remainder (a : Acquisition) : Qty .fening := ⟨a.value.val - (share a).val⟩

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о амортизацији сталних средстава у пореске сврхе",
    gazette := "Službeni glasnik Republike Srpske 96/17", article }

/-- Law čl. 12 st. 4 tač. 1 (with st. 3): "Osnovicu za obračun amortizacije stalnih sredstava iz stava 3. ovog člana
predstavlja neamortizovana vrijednost grupe sredstava u poreskom periodu, pri čemu se vrijednost grupe sredstava:
1) uvećava za nabavnu vrijednost sredstva …"

Conditions encoded: an asset of a degressive group acquired during the period. Compliant: the group value of that period
grows by the acquisition value. -/
def fullValue : Norm Acquisition (Qty .fening) :=
  { source := lawSrc "čl. 12 st. 4 tač. 1"
    scope := fun a => a.pooled = true ∧ a.acquiredInPeriod = true
    deontic := exactly fun a => a.value }

/-- Rulebook čl. 7 st. 7 and 8: "Стална средства која су набављена у току пореског периода … сврставају се у
одговарајућу групу, почевши од првог дана у сљедећем мјесецу, у износу набавне вриједности … која одговара сразмјерно
броју мјесеци употребе у том пореском периоду." / "Преостали износ набавне вриједности сталних средстава из става 7.
овог члана сврстава се у одговарајућу групу средстава у сљедећем пореском периоду."

Conditions encoded: an asset of a degressive group (rulebook čl. 5, 6) acquired during the period. Compliant: the group
value of that period grows by the share for the months of use. -/
def proRata : Norm Acquisition (Qty .fening) :=
  { source := rulebookSrc "čl. 7 st. 7 and 8"
    scope := fun a => a.pooled = true ∧ a.acquiredInPeriod = true
    deontic := exactly share }

/-- Witness: in July 2026 a company buys equipment (the 20 % group) for 12.000 KM and puts it into use at once; months of
use from 1 August: five. -/
def witness : Acquisition := { pooled := true, acquiredInPeriod := true, value := km 12000, monthsOfUse := 5 }

/-- The share is below the value for every asset bought during the period (at most 11 months of use) with a positive
value. -/
theorem share_lt (a : Acquisition) (hv : 0 < a.value.val) (hm : a.monthsOfUse < 12) : (share a).val < a.value.val := by
  show a.value.val * a.monthsOfUse / 12 < a.value.val
  rw [Nat.div_lt_iff_lt_mul (by decide)]
  exact Nat.mul_lt_mul_of_pos_left hm hv

theorem collide_of (a : Acquisition) (hp : a.pooled = true) (hi : a.acquiredInPeriod = true) (hv : 0 < a.value.val)
    (hm : a.monthsOfUse < 12) : Collide proRata fullValue a :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hp, hi⟩, Norm.applies_of_no_exceptions rfl ⟨hp, hi⟩,
    clash_exactly (fun h => Nat.ne_of_lt (share_lt a hv hm) (congrArg Qty.val h))⟩

theorem witness_share : share witness = km 5000 := by decide

theorem collide : Collide proRata fullValue witness := collide_of witness rfl rfl (by decide) (by decide)

/-- The witness in words: equipment bought in July 2026 for 12.000 KM enters the 20 % group. Under law čl. 12 st. 4
tač. 1 the group value for 2026 grows by 12.000 KM (2.400 KM of depreciation on its account); under rulebook čl. 7 st. 7
it grows by 5/12 of it, 5.000 KM (1.000 KM), and by the other 7.000 KM only in 2027 (st. 8). The taxpayer's 2026 base
cannot be both. The rulebook is a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior*
names the law). -/
theorem conflict : GenuineConflict proRata fullValue :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Over the two periods the rulebook enters the whole value: the texts differ in when, not in how much. -/
theorem share_add_remainder (a : Acquisition) (hm : a.monthsOfUse ≤ 12) :
    (share a).val + (remainder a).val = a.value.val := by
  have h1 : a.value.val * a.monthsOfUse ≤ 12 * a.value.val := by
    rw [Nat.mul_comm 12]
    exact Nat.mul_le_mul_left _ hm
  have h2 : (share a).val ≤ a.value.val := Nat.div_le_of_le_mul h1
  show (share a).val + (a.value.val - (share a).val) = a.value.val
  omega

/-- Control: an asset without value adds nothing under either text: nothing collides. -/
theorem no_collision_zero_value (a : Acquisition) (hv : a.value.val = 0) : ¬ Collide proRata fullValue a := by
  intro ⟨_, _, hc⟩
  apply hc a.value
  refine ⟨?_, rfl⟩
  show a.value = share a
  rw [Qty.ext_iff']
  show a.value.val = a.value.val * a.monthsOfUse / 12
  rw [hv, Nat.zero_mul, Nat.zero_div]

/-- Control: an asset depreciated individually (law čl. 12 st. 1; rulebook čl. 2, 3) is under neither text. -/
theorem no_collision_individual (a : Acquisition) (h : a.pooled = false) : ¬ Collide proRata fullValue a := by
  intro ⟨⟨⟨hp, _⟩, _⟩, _⟩
  rw [h] at hp
  exact Bool.noConfusion hp

end BihLaw.Findings.Bih0491

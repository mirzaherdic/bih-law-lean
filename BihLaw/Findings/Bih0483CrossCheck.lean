import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0483, cross-check (MH-603)

Second formalization, written without reading `BihLaw.Findings.Bih0483` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Act.** Pravilnik o primjeni Zakona o porezu na dohodak (Službene novine Federacije BiH 48/21 … 62/26), a bylaw of
the Federal Minister of Finance; čl. 1 st. 1: it "detaljnije se propisuje primjena odredaba Zakona o porezu na
dohodak". Both provisions below are of this one act, rank and legal order.

* čl. 21 st. 8 (chapter II, the monthly advance via the Porezna kartica): "Prema odredbi člana 24. stav (3) Zakona,
  dijete rastavljenih roditelja se ne može smatrati izdržavanim članom uže porodice roditelja ili staratelja sa kojim
  živi u zajedničkom domaćinstvu, ukoliko drugi roditelj plaća alimentaciju."
* čl. 21 st. 9: "Ukoliko je mjesečni iznos alimentacije, računajući i eventualne druge vlastite prihode koji se ne
  smatraju dohotkom, manji od 300,00 KM tada se, shodno odredbama člana 24. stav (4) Zakona, lični odbitak
  ravnomjerno raspoređuje na oba roditelja koja izdržavaju dijete, ukoliko se ne dogovore drugačije."
  Read as an exception to st. 8 (strictly below 300,00 KM: 'manji od').
* čl. 69 st. 2 (chapter VI, Odjeljak A "Lični odbitak"): "Dijete koje živi u zajedničkom domaćinstvu sa jednim od
  roditelja smatra se izdržavanim članom domaćinstva tog roditelja u slučaju da prihod od alimentacije tog djeteta ne
  prelazi iznos od 3.600,00 KM godišnje odnosno 300,00 KM mjesečno, a dijete nema drugih prihoda koji se ne smatraju
  dohotkom u skladu sa članom 5. Zakona." (inclusive: 'ne prelazi').
* čl. 69 st. 3: "U slučaju iz stava (2) ovog člana, lični odbitak se ravnomjerno raspoređuje ukoliko se roditelji ne
  dogovore drugačije."

Background, not encoded as a norm: Zakon o porezu na dohodak (Službene novine Federacije BiH 10/08 … 65/13) čl. 24
st. 3 makes a dependant anyone whose "dohodak i drugi prihodi koji se … ne smatraju dohotkom" in the year "ne
prelaze iznos osnovnog ličnog odbitka" (3.600,00 KM), and st. 4 splits a dependant's deduction evenly among all who
maintain him "osim ako se ne dogovore drugačije".

**Reading.** Chapter II and chapter VI do not govern different deductions: the deduction for a dependant is the
factor of the Porezna kartica (čl. 23 st. 1, čl. 24 st. 3), used both for the monthly advance (čl. 21 st. 1–2) and
for the annual base (čl. 66 st. 1, "lični odbitak utvrđen na osnovu Porezne kartice"). So the question both
provisions answer is one: does the custodial parent's personal deduction include a share for the child? Čl. 21 st. 8
says no (the child is not that parent's dependant); čl. 69 st. 2–3 say the child is that parent's dependant and the
deduction is split evenly (half to the custodial parent) unless the parents agree otherwise.

**Conduct.** The share (in percent) of the child's dependant deduction attributed to the custodial parent.

At exactly 300,00 KM a month (3.600,00 KM a year) and no other receipts, čl. 21 st. 9 does not apply ('manji od'),
so st. 8 denies the custodial parent any share, while čl. 69 st. 2 ('ne prelazi') applies and st. 3 gives half.
Same act: neither *specialis* (the conditions cross) nor *posterior* orders them, and neither contains a priority
clause: `unsettled_within_act_of_incomparable`.
-/

namespace BihLaw.Findings.Bih0483CrossCheck

open BihLaw BihLaw.Patterns

/-- A child living with one parent, the other parent possibly paying alimony, in one tax year. -/
structure Situation where
  /-- the custodial parent is a resident taxpayer of the Federation (Zakon čl. 2 st. 3 and 4; čl. 24 st. 1–2) -/
  parentResident : Bool
  /-- the parents are divorced ('dijete rastavljenih roditelja', čl. 21 st. 8) -/
  parentsDivorced : Bool
  /-- the child lives in a common household with this parent (čl. 21 st. 8, čl. 69 st. 2) -/
  livesWithParent : Bool
  /-- the other parent pays alimony for the child (čl. 21 st. 8) -/
  otherParentPaysAlimony : Bool
  /-- monthly alimony for the child (čl. 21 st. 9, čl. 69 st. 2) -/
  alimonyMonth : Qty .fening
  /-- alimony for the child in the year (čl. 69 st. 2 '3.600,00 KM godišnje') -/
  alimonyYear : Qty .fening
  /-- the child's other own receipts not counted as income (Zakon čl. 5), monthly (čl. 21 st. 9, čl. 69 st. 2) -/
  otherNonIncome : Qty .fening
  /-- the parents agreed a different split (čl. 21 st. 9, čl. 69 st. 3 'ukoliko se ne dogovore drugačije') -/
  parentsAgreedOtherwise : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- percent of the child's dependant deduction attributed to the custodial parent -/
  custodialShare : Nat
  deriving Repr, DecidableEq

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 48/21, 77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26",
    article }

/-- Čl. 21 st. 9, an exception to st. 8: "Ukoliko je mjesečni iznos alimentacije, računajući i eventualne druge
vlastite prihode koji se ne smatraju dohotkom, manji od 300,00 KM …". -/
def belowThreshold : Exception Situation :=
  { source := pravilnik "čl. 21 st. 9",
    holds := fun s => s.alimonyMonth.val + s.otherNonIncome.val < (km 300).val }

/-- Čl. 21 st. 8: "dijete rastavljenih roditelja se ne može smatrati izdržavanim članom uže porodice roditelja ili
staratelja sa kojim živi u zajedničkom domaćinstvu, ukoliko drugi roditelj plaća alimentaciju." Conditions: the
custodial parent a resident taxpayer, divorced parents, the child lives with this parent, the other pays alimony.
Exception: st. 9. Duty: no share of the child's deduction for the custodial parent. -/
def art21 : Norm Situation Conduct :=
  { source := pravilnik "čl. 21 st. 8",
    scope := fun s => s.parentResident = true ∧ s.parentsDivorced = true ∧ s.livesWithParent = true ∧
      s.otherParentPaysAlimony = true,
    exceptions := [belowThreshold],
    deontic := .duty fun _ c => c.custodialShare = 0 }

/-- Čl. 69 st. 2 and 3: the child living with one parent "smatra se izdržavanim članom domaćinstva tog roditelja u
slučaju da prihod od alimentacije tog djeteta ne prelazi iznos od 3.600,00 KM godišnje odnosno 300,00 KM mjesečno, a
dijete nema drugih prihoda koji se ne smatraju dohotkom"; then "lični odbitak se ravnomjerno raspoređuje ukoliko se
roditelji ne dogovore drugačije". Conditions: the custodial parent a resident taxpayer, the child lives with this
parent, alimony at most 300,00 KM a month and 3.600,00 KM a year (both, the narrower reading of 'odnosno'), no other
receipts, no agreement. Duty: half of the deduction to the custodial parent. -/
def art69 : Norm Situation Conduct :=
  { source := pravilnik "čl. 69 st. 2",
    scope := fun s => s.parentResident = true ∧ s.livesWithParent = true ∧
      s.alimonyMonth.val ≤ (km 300).val ∧ s.alimonyYear.val ≤ (km 3600).val ∧
      s.otherNonIncome.val = 0 ∧ s.parentsAgreedOtherwise = false,
    deontic := .duty fun _ c => c.custodialShare = 50 }

/-- A divorced mother, resident in the Federation, with whom the child lives; the father pays exactly 300,00 KM a
month (3.600,00 KM in the year); the child has no other receipts; the parents made no agreement. -/
def witness : Situation :=
  { parentResident := true, parentsDivorced := true, livesWithParent := true, otherParentPaysAlimony := true,
    alimonyMonth := km 300, alimonyYear := km 3600, otherNonIncome := km 0, parentsAgreedOtherwise := false }

theorem art21_applies : art21.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp [art21] at he
  subst he
  show ¬ ((km 300).val + (km 0).val < (km 300).val)
  decide

theorem art69_applies : art69.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide, rfl, rfl⟩

theorem clash (s : Situation) : Deontic.Clash art21.deontic art69.deontic s := by
  intro c ⟨h0, h50⟩
  have h0' : c.custodialShare = 0 := h0
  have h50' : c.custodialShare = 50 := h50
  omega

/-- Alimony of 500,00 KM: under čl. 21 st. 8, not under čl. 69 st. 2. -/
def highAlimony : Situation := { witness with alimonyMonth := km 500, alimonyYear := km 6000 }

/-- Parents never divorced: under čl. 69 st. 2, not under čl. 21 st. 8. -/
def notDivorced : Situation := { witness with parentsDivorced := false }

theorem unsettled : ¬ Settled art21 art69 ∧ ¬ Settled art69 art21 :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := highAlimony) ⟨rfl, rfl, rfl, rfl⟩
      (fun ⟨_, _, h, _⟩ => absurd h (by decide)))
    (not_moreSpecific_of (t := notDivorced) ⟨rfl, rfl, by decide, by decide, rfl, rfl⟩
      (fun ⟨_, h, _⟩ => nomatch h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness: the child of divorced parents lives with the mother and the father pays exactly 300,00 KM a month.
St. 9 of čl. 21 needs less than 300,00 KM, so st. 8 governs: the child is not the mother's dependant and she has no
share. Čl. 69 st. 2 needs no more than 300,00 KM, so the child is her dependant, and st. 3 splits the deduction
evenly: half for her. One act, crossing conditions, no priority clause: genuine. -/
theorem conflict : GenuineConflict art21 art69 :=
  ⟨witness, ⟨art21_applies, art69_applies, clash witness⟩, unsettled⟩

/-- Control: at 299,99 KM čl. 21 st. 9 defeats st. 8 (both articles then split the deduction); no collision. -/
theorem below_no_collision :
    ¬ Collide art21 art69 { witness with alimonyMonth := km 299 99 } :=
  not_collide_of_defeated_left ⟨belowThreshold, by simp [art21],
    show (km 299 99).val + (km 0).val < (km 300).val by decide⟩

/-- Control: at 300,01 KM čl. 69 st. 2 no longer applies (st. 1 then agrees with čl. 21 st. 8). -/
theorem above_outside :
    ¬ art69.applies { witness with alimonyMonth := km 300 1 } :=
  fun ⟨⟨_, _, h, _⟩, _⟩ => absurd h (by decide)

end BihLaw.Findings.Bih0483CrossCheck

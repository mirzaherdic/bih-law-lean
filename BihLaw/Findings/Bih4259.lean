import BihLaw.Defeasible

/-!
# BIH-4259 (rejected): a small protocol gift to an official in Zenica-Doboj Canton: handed to the institution (čl. 17 st. 1), or kept as a gift of small value (čl. 18 st. 2)

Zakon o prijavljivanju i postupku provjere podataka o imovini nosilaca javnih funkcija, Službene novine Zeničko-dobojskog kantona 12/26, as published. Formalized in MH-3690.

* čl. 2 tač. g: 'poklon je novac, …, stvar, pravo i usluga izvršena bez odgovarajuće naknade i svaka druga korist koja je data nosiocu javne funkcije ili bliskom srodniku, u vezi vršenja javne funkcije'
* čl. 2 tač. h: 'protokolarnim poklonom smatra se poklon predstavnika stranih zemalja i institucija Bosne i Hercegovine …, domaće ili međunarodne vladine ili nevladine organizacije, institucije ili privrednog društva prilikom službenih posjeta'
* čl. 10 st. 1: declared are 'i) protokolarni pokloni i j) poklon'.
* čl. 17 ('Protokolarni pokloni') st. 1: 'U roku od sedam dana po prijemu protokolarnog poklona, … nosilac javne funkcije protokolarni poklon mora predati instituciji u kojoj obavlja javnu funkciju.' St. 2: it becomes the property of the institution.
* čl. 18 ('Primanje poklona') st. 2: 'Poklon u vrijednosti do 20% od prosječne neto plaće … nosilac javne funkcije može zadržati i ne treba ga prijaviti.' St. 4: a gift above that value is handed over 'u roku od tri dana od dana prijema'. St. 6:
  'Izuzetno od stava (2) i (3)' no money, securities or services, whatever the value.
* čl. 24 st. 1: h) 5.000 KM 'za nepredavanje protokolarnih poklona (član 17.)'; i) 3.000 KM 'za neprijavljivanje poklona prema propisanoj proceduri iz člana 18.'

**Reading taken: čl. 18 rules on gifts other than protocol gifts.** The word 'poklon' in čl. 2 tač. h would take protocol gifts in, but wherever the law rules on both it keeps them apart: (1) two items of the list in čl. 10; (2) two articles with their
own headings, each with a whole rule of its own (handing over, period, notice by the institution to the Office: čl. 17 st. 4 and čl. 18 st. 5 say the same twice); (3) two fines. (4) If čl. 18 covered protocol gifts too, a dear one would have to be
handed over in three days by st. 4, and the seven days of čl. 17 would never be of use (`seven_days_idle_if_covered`). This is an inference, not a clause, on the pattern of BIH-3803.

**Reading not taken**: čl. 18 st. 2 for every 'poklon' of čl. 2, taken alone. Then the two collide and their conditions cross (`conflict_if_covered`). Even if čl. 18 covers protocol gifts, comparing the whole rule of čl. 18 with čl. 17 makes čl. 17
the special one, and it prevails (`settled_if_compared_whole`). A sign for this reading: the Tuzla law (22/21) čl. 17 st. 1 has the words 'osim protokolarnih poklona', which čl. 18 st. 1 here lacks; but they except from a ban on receiving, not from
the rule on keeping.
-/

namespace BihLaw.Findings.Bih4259

open BihLaw

/-- A gift in connection with the office (čl. 2 tač. g) that the official has received in Bosnia and Herzegovina. -/
structure Gift where
  /-- given at an official visit by one of those named in čl. 2 tač. h -/
  protocol : Bool
  /-- value in fening (čl. 18 st. 7), with other gifts of the same person in the year (st. 3) -/
  value : Nat
  /-- average net pay in the Federation, last published, in fening -/
  averagePay : Nat
  /-- money, cryptocurrency, security or service (čl. 18 st. 6) -/
  moneyOrService : Bool
  deriving DecidableEq, Repr

/-- What the official does: hands the gift to the institution so many days after receipt, or keeps it (`none`). -/
abbrev Conduct := Option Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosilaca javnih funkcija",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/26", article }

/-- Handed over within `n` days. -/
def handedWithin (n : Nat) : Conduct → Prop
  | some d => d ≤ n
  | none => False

/-- 'do 20% od prosječne neto plaće' (čl. 18 st. 2). -/
def small (g : Gift) : Prop := 5 * g.value ≤ g.averagePay

/-- čl. 18 st. 6 (quoted above). -/
def money18 : Exception Gift := { source := src "čl. 18 st. 6", holds := fun g => g.moneyOrService = true }

/-- čl. 17 st. 1 (quoted above). Condition: a protocol gift, of any value. Compliant: handed over within seven days. -/
def handOver : Norm Gift Conduct :=
  { source := src "čl. 17 st. 1"
    enacted := 20260606
    scope := fun g => g.protocol = true
    deontic := .duty fun _ c => handedWithin 7 c }

/-- čl. 18 st. 2, read with čl. 10, 17 and 24 (quoted above). Conditions: a small gift that is no protocol gift; exception: st. 6. Allowed: keeping it. -/
def mayKeep : Norm Gift Conduct :=
  { source := src "čl. 18 st. 2"
    enacted := 20260606
    scope := fun g => small g ∧ g.protocol = false
    exceptions := [money18]
    deontic := .permission fun _ c => c = none }

/-- No gift falls under both rules, so nothing collides: the finding is rejected. -/
theorem no_conflict : ¬ GenuineConflict handOver mayKeep :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => Bool.noConfusion (ha.1.symm.trans hb.1.2)

/-- A book worth 50 KM from a foreign delegation at an official visit; average net pay 1.700 KM (a figure for the example). -/
def book : Gift := ⟨true, 5000, 170000, false⟩

/-- The same book from a citizen, in connection with the office. -/
def citizensBook : Gift := { book with protocol := false }

/-- Both rules keep their cases. -/
theorem both_rules_have_cases : handOver.applies book ∧ mayKeep.applies citizensBook := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨(by decide : 5 * 5000 ≤ 170000), rfl⟩, ?_⟩
  intro e he
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h => cases h

/-! ## Controls: the readings not taken -/

/-- čl. 18 st. 2 for every gift of čl. 2, protocol gifts included. -/
def mayKeepAny : Norm Gift Conduct := { mayKeep with scope := small }

/-- Then the delegation's book must be handed over and may be kept; the conditions cross, and nothing settles the pair. -/
theorem conflict_if_covered : GenuineConflict handOver mayKeepAny := by
  refine ⟨book, ⟨both_rules_have_cases.1, ⟨(by decide : 5 * 5000 ≤ 170000), ?_⟩, none, rfl, fun h => h⟩, ?_⟩
  · intro e he
    cases he with
    | head => exact fun h => Bool.noConfusion h
    | tail _ h => cases h
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, 100000, 170000, false⟩) rfl (by decide : ¬ 5 * 100000 ≤ 170000))
      (not_moreSpecific_of (t := citizensBook) (by decide : 5 * 5000 ≤ 170000) (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 18 as one rule on all gifts: what it allows depends on the value. -/
def article18Whole : Norm Gift Conduct :=
  { mayKeep with scope := fun _ => True, deontic := .permission fun g c => small g ∧ c = none }

/-- Compared with the whole rule, čl. 17 is the special one and prevails. -/
theorem settled_if_compared_whole : Settled handOver article18Whole :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, citizensBook, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 18 st. 4 (quoted above) for every gift, protocol gifts included. -/
def handOverDear : Norm Gift Conduct :=
  { source := src "čl. 18 st. 4", enacted := 20260606, scope := fun g => ¬ small g, deontic := .duty fun _ c => handedWithin 3 c }

/-- Then no protocol gift would ever have the seven days of čl. 17: a small one may be kept, and a dear one is due in three. -/
theorem seven_days_idle_if_covered (g : Gift) (h : ¬ small g) :
    handOverDear.applies g ∧ ∀ c, handedWithin 3 c → handedWithin 7 c := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c hc
  cases c with
  | none => exact hc
  | some d => exact Nat.le_trans hc (by decide)

end BihLaw.Findings.Bih4259

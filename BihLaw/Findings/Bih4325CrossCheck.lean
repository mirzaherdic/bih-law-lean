import BihLaw.Defeasible

/-!
# BIH-4325, cross-check (MH-3951)

Second formalization, written from the claim and the two laws in `corpus/` without reading `BihLaw.Findings.Bih4325` or the finding's
explanation (`docs/method/cross-check.md`).

* Federal čl. 25: the permanent allowance "utvrđuje se u mjesečnom iznosu u visini razlike svih prihoda članova domaćinstva i iznosa
  najnižeg primanja domaćinstva koji se smatra dovoljnim za izdržavanje, u smislu člana 27. ovog zakona".
* Federal čl. 27 st. 1: "Propisom kantona utvrđuju se iznosi stalne novčane pomoći …, kao i prihodi koji se uzimaju u obzir". Read with
  čl. 25 the canton sets the sufficient income and which income counts; the allowance stays the difference. Read as leaving the whole amount
  to the canton it would leave čl. 25 nothing to say. This is an inference; `settled_if_amount_delegated` is the other reading.
* The sufficient income in this canton: 10 % of the average pay for each member (cantonal čl. 25 st. 1). `conflict_any_level` shows that
  the conflict does not depend on that figure.
* Cantonal čl. 27 st. 1 and 2: 17 % for one or two members, a tenth of that more for each further member, at most 23 %. Income is not mentioned.
* Cantonal čl. 145 st. 1 sends questions the law does not regulate to the federal law. The amount is regulated, so it does not reach it.
* The laws are of two legal orders, so dates do not matter and `enacted` is left out.

Amounts are in thousandths of the canton's average net pay of the previous year (čl. 9), a month.
-/

namespace BihLaw.Findings.Bih4325CrossCheck

open BihLaw

/-- A household that asks for the permanent allowance. -/
structure Household where
  members : Nat
  /-- all income of the members that counts (cantonal čl. 24; nothing of federal čl. 27 st. 3) -/
  income : Nat
  /-- 'nesposobni za rad, odnosno spriječeni u ostvarivanju prava na rad' (federal čl. 22 item 1, 23; cantonal čl. 21 a, 22) -/
  unableToWork : Bool
  /-- a family member bound by law to support them who is able to (federal čl. 22 item 3; cantonal čl. 21 c) -/
  supportedByFamily : Bool
  /-- convicted of an offence of federal čl. 7 st. 1, cantonal čl. 6 st. 1 -/
  barredByConviction : Bool
  /-- has or can have the same right under other rules (federal čl. 7 st. 2, cantonal čl. 6 st. 2) -/
  sameRightElsewhere : Bool
  /-- citizen of BiH (federal čl. 7 st. 4) -/
  citizen : Bool
  /-- residence ('prebivalište') in a municipality of the canton (federal čl. 22 st. 2, cantonal čl. 145 st. 2) -/
  resident : Bool
  /-- one of the bars on property, business or a car (cantonal čl. 25 st. 2, 4, 5) holds -/
  barredByProperty : Bool

/-- FBiH Zakon o osnovama socijalne zaštite. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

/-- Zakon o socijalnoj zaštiti of Zeničko-dobojski kanton. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)"
    article := article }

/-- The conditions both laws have, apart from the income. -/
def Household.meetsShared (h : Household) : Prop :=
  0 < h.members ∧ h.unableToWork = true ∧ h.supportedByFamily = false ∧ h.barredByConviction = false ∧
    h.sameRightElsewhere = false ∧ h.resident = true

/-- Cantonal čl. 27 st. 1: "za jednočlano i dvočlano domaćinstvo u iznosu od 17% od prosječne plaće Kantona, koji se za svakog sljedećeg
člana domaćinstva uvećava za 10% od ovog iznosa"; st. 2: not above 23 %. -/
def fixedAmount (members : Nat) : Nat := min (170 + 17 * (members - 2)) 230

/-- Cantonal čl. 27 with the conditions of čl. 21, 25 st. 1, 2, 4, 5, 6 and 145 st. 2. -/
def fixed : Norm Household Nat :=
  { source := cantonal "čl. 27 st. 1"
    scope := fun h => h.meetsShared ∧ h.income ≤ 100 * h.members ∧ h.barredByProperty = false
    deontic := .duty fun h amount => amount = fixedAmount h.members }

/-- Federal čl. 25 with the conditions of čl. 22 and 7, for a given sufficient income by number of members. The amount is the
difference: with the income it makes up the sufficient income. -/
def difference (sufficient : Nat → Nat) : Norm Household Nat :=
  { source := federal "čl. 25"
    scope := fun h => h.meetsShared ∧ h.citizen = true ∧ h.income ≤ sufficient h.members
    deontic := .duty fun h amount => amount + h.income = sufficient h.members }

/-- Cantonal čl. 25 st. 1: income is not sufficient if it "po članu domaćinstva mjesečno ne prelazi 10% od prosječne plaće Kantona". -/
def cantonLevel (members : Nat) : Nat := 100 * members

/-- A person living alone, unable to work, with the given income. -/
def single (income : Nat) : Household := ⟨1, income, true, false, false, false, true, true, false⟩

theorem collide_single (L : Nat → Nat) (i : Nat) (hc : i ≤ 100) (hL : i ≤ L 1) (hne : 170 + i ≠ L 1) :
    Collide fixed (difference L) (single i) := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨⟨Nat.zero_lt_one, rfl, rfl, rfl, rfl, rfl⟩, hc, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨Nat.zero_lt_one, rfl, rfl, rfl, rfl, rfl⟩, rfl, hL⟩, ?_⟩
  intro amount ⟨h1, h2⟩
  have h1' : amount = 170 := h1
  have h2' : amount + i = L 1 := h2
  omega

/-- A person living alone, unable to work, has an income of 5 % of the average pay. The sufficient income is 10 %: by the federal law the
allowance is the missing 5 %, by the cantonal law 17 %. Neither law gives way to the other. -/
theorem conflict : GenuineConflict fixed (difference cantonLevel) :=
  ⟨single 50, collide_single cantonLevel 50 (by decide) (by decide) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Whatever sufficient income the canton had set (also if the 17 % were meant as that income), some household gets another amount. -/
theorem conflict_any_level (L : Nat → Nat) : GenuineConflict fixed (difference L) := by
  have hu := unsettled_of_order_ne (a := fixed) (b := difference L)
    (fun e => nomatch (show Jurisdiction.canton "Zeničko-dobojski" = Jurisdiction.fbih from e)) (fun h => h) (fun h => h)
  by_cases h : L 1 = 170
  · exact ⟨single 50, collide_single L 50 (by decide) (by omega) (by omega), hu⟩
  · exact ⟨single 0, collide_single L 0 (by decide) (by omega) (by omega), hu⟩

/-! ## Controls -/

/-- The two amounts can meet by chance: two members with an income of 3 % get 17 % under both. -/
theorem no_clash_by_chance (h : Household) (hm : h.members = 2) (hi : h.income = 30) :
    ¬ Collide fixed (difference cantonLevel) h := by
  intro hc
  refine hc.2.2 170 ⟨?_, ?_⟩
  · show 170 = fixedAmount h.members
    rw [hm]; rfl
  · show 170 + h.income = 100 * h.members
    rw [hm, hi]

/-- The federal norm if čl. 27 st. 1 left the canton the whole amount, not only the sufficient income. -/
def differenceDelegating : Norm Household Nat :=
  { difference cantonLevel with yields := fun src => src = fixed.source }

theorem settled_if_amount_delegated : Settled fixed differenceDelegating := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zeničko-dobojski" from hp.1)
  | posterior => exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zeničko-dobojski" from hp.1)
  | superior =>
    rcases hp.1 with ⟨ho, _⟩ | ⟨hs, _⟩ | ho
    · exact nomatch (show Jurisdiction.fbih = Jurisdiction.canton "Zeničko-dobojski" from ho)
    · exact nomatch hs
    · exact ho
  | express =>
    rcases hp with hy | ho
    · exact hy
    · exact ho.1

end BihLaw.Findings.Bih4325CrossCheck

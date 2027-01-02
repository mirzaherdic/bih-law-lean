import BihLaw.Defeasible

/-!
# BIH-2585: which budget holds the money for the care allowance of a person with disability after 65

Examined in MH-3067; rejected.

* FBiH Zakon o osnovama socijalne zaštite … (36/99), čl. 26 as written by 14/09 čl. 16. St. 1: 'Novčanu naknadu za pomoć i njegu od drugog lica mogu
  ostvariti lica iznad 65 godina života, ako su stara i nemoćna lica'. St. 2: 'Lica sa invaliditetom koja su pravo na dodatak za njegu i pomoć od drugog
  lica ostvarila u skladu sa ovim Zakonom a prije navršene 65. godine života, ne gube to pravo ni nakon navršene 65. godine života a pravo će ostvarivati
  prema ovom Zakonu'. St. 4: 'Sredstva za ostvarivanje prava iz ovog člana osiguravaju se u budžetu kantona.'
* FBiH Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom (13/25), čl. 43 st. 2: 'Novčana sredstva za isplatu za priznata
  prava licima sa invaliditetom se u potpunosti obezbjeđuju u federalnom budžetu.' Čl. 50 st. 1 takes over the beneficiaries under the earlier rules.

**The reading.** 'Prava iz ovog člana' (st. 4) is the right čl. 26 itself gives, the 'novčana naknada' of the old and infirm in st. 1. St. 2 gives no right:
it says that a right from elsewhere in the law, the 'dodatak', is not lost. So the two rules on money speak of two benefits (`not_genuine`). Grounds:
* when 14/09 wrote čl. 26, čl. 18n st. 1 of the same law stood beside it: 'Sredstva za ostvarivanje osnovnih prava lica sa invaliditetom iz člana 18.a
  stav 1 tač. 1), 2) i 3) ovog zakona osiguravaju se u budžetu Federacije'. Item 2 is this very 'dodatak'. 14/09 changed the
  articles around it and left čl. 18n alone; it sent to the canton's rules only those whose disability arose after 65 (čl. 18d st. 4, struck by 40/18). Read to cover st. 2, st. 4 would have contradicted the law it was written into;
* st. 2 sends the person back to 'ovaj Zakon' for how the right is used, and čl. 18n was part of that;
* the two benefits have two names.
This is an inference, no clause: st. 3 names 'stav 1.' and st. 4 does not. 13/25 čl. 53 ended čl. 18a to 18p and put čl. 43 in the place of čl. 18n.

**The other reading** (st. 4 also covers st. 2) is split. Compared whole, st. 4 also covers the old and infirm, whom 13/25 does not reach, so the conditions
cross and the later law prevails (`settled_if_whole_article`). Only if st. 4 is compared for the persons of st. 2 alone is it special and earlier, and the
conflict genuine (`conflict_if_st2_alone`).
-/

namespace BihLaw.Findings.Bih2585

/-- The two benefits for care. -/
inductive Benefit where
  /-- 'novčana naknada za pomoć i njegu' of the old and infirm, 36/99 čl. 26 st. 1 -/
  | oldAndInfirm
  /-- 'dodatak za njegu i pomoć od drugog lica' of a person with disability -/
  | disability
  deriving DecidableEq

/-- One recognised benefit for a month. -/
structure Case where
  benefit : Benefit
  age : Nat
  /-- recognised before the person turned 65 -/
  recognisedBefore65 : Bool
  /-- in fening -/
  amount : Nat

/-- Where the money is secured, in fening. -/
structure Funding where
  canton : Nat
  federation : Nat

def srcOld (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

def srcNew (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 13/25, 36/26", article := article }

/-- St. 1: the benefit of the old and infirm, over 65. -/
def UnderSt1 (c : Case) : Prop := c.benefit = .oldAndInfirm ∧ 65 < c.age

/-- St. 2: the allowance of a person with disability recognised before 65, after 65. -/
def UnderSt2 (c : Case) : Prop := c.benefit = .disability ∧ c.recognisedBefore65 = true ∧ 65 ≤ c.age

/-- 36/99 čl. 26 st. 4 (quoted above), for the benefits it is read to cover. Compliant: the canton's budget holds the money. `enacted` is the entry into
force of 14/09, which wrote the article. -/
def cantonPays (covered : Case → Prop) : Norm Case Funding :=
  { source := srcOld "čl. 26 st. 4"
    enacted := 20090312
    scope := covered
    deontic := .duty fun c f => f.canton = c.amount ∧ f.federation = 0 }

/-- 13/25 čl. 43 st. 2 (quoted above), with čl. 11 st. 1 b) and čl. 50 st. 1. Condition: a recognised allowance of a person with disability, at any age.
Compliant: the federal budget holds all of it. -/
def federationPays : Norm Case Funding :=
  { source := srcNew "čl. 43 st. 2"
    enacted := 20250301
    scope := fun c => c.benefit = .disability
    deontic := .duty fun c f => f.federation = c.amount ∧ f.canton = 0 }

/-- No benefit falls under both rules. -/
theorem not_genuine : ¬ GenuineConflict (cantonPays UnderSt1) federationPays :=
  fun ⟨_, ⟨h1, h2, _⟩, _⟩ => Benefit.noConfusion (h1.1.1.symm.trans h2.1)

/-- Control: st. 4 read to cover st. 1 and 2, and compared whole. The later law prevails. -/
theorem settled_if_whole_article : Settled federationPays (cantonPays fun c => UnderSt1 c ∨ UnderSt2 c) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 ⟨.oldAndInfirm, 70, false, 1⟩ (Or.inl ⟨rfl, by decide⟩)
    exact Benefit.noConfusion h
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Control: st. 4 compared for the persons of st. 2 alone. Special and earlier against general and later: a person of 70 with the allowance since 50
would be a genuine conflict. -/
theorem conflict_if_st2_alone : GenuineConflict (cantonPays UnderSt2) federationPays := by
  refine ⟨⟨.disability, 70, true, 50000⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, ?_⟩
  · intro f ⟨⟨h1, _⟩, _, h2⟩
    exact absurd (h1.symm.trans h2) (by decide)
  · exact unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.1, ⟨.disability, 40, true, 50000⟩, rfl, fun h => absurd h.2.2 (by decide)⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih2585

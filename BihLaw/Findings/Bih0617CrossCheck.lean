import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0617, cross-check (MH-702)

Second formalization, written without reading `BihLaw.Findings.Bih0617` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-702 and the texts in
`corpus/fbih/zakon-o-pripadnosti-javnih-prihoda-u-federaciji-bosne-i-hercegovine/` (22/06 with 22/09, 35/14,
94/15 and 17/22 applied by the project, not an official consolidation) and
`corpus/fbih/pravilnik-o-nacinu-uplate-pripadnosti-i-raspodjele-javnih-prihoda-u-federaciji-bosne-i-hercegovine/`
(the Tax Administration's unofficial consolidation to 84/26).

**The law** (Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine):

* čl. 4 st. 1 tač. b (22/06, not amended): "Federaciji pripadaju prihodi, kako slijedi: … b) 100% od poreza na
  dobit preduzeća, banaka i drugih finansijskih organizacija, društava za osiguranje i reosiguranje imovine i
  lica, pravnih lica, iz oblasti elektroprivrede, pošte i telekomunikacija i pravnih lica iz oblasti igara na
  sreću i zabavnih igara kojima je to jedina djelatnost;"
* čl. 10 st. 1 tač. a (22/09): "Kantonima, pored udjela u raspodjeli prihoda iz člana 6. ovog Zakona, pripadaju
  i drugi javni prihodi, kako slijedi: a) 100% od poreza na dobit koji su uplatila sva preduzeća koja nisu
  navedena u članu 4. stav 1. tačka b) ovog Zakona.;"
* čl. 13 st. 3: the cantons may cede to the local self-government units a share of "poreza na dobit iz člana
  10. stav 1. tačka a)": the profit tax stays a cantonal revenue the canton may share, never the Federation's.
* čl. 19 st. 2: the Federal Ministry of Finance adopts the bylaws on "način uplate, pripadnost i raspodjela
  javnih prihoda": the payment rulebook is its bylaw. The Zakon o porezu na dobit čl. 1 st. 2 ("Raspodjela i
  pripadnost prihoda od poreza na dobit utvrđuje se posebnim zakonom") points to this law.

**The bylaw** (Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u FBiH, 54/20 … 84/26):

* tač. 3.1.2 (čl. 3.1 st. 2), the kinds of profit-tax revenue: "7. Porez na dobit pravnih lica iz oblasti igara
  na sreću 711917", … "10. Porez na dobit 711211".
* tač. 3.1.3 (st. 3): "Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog pravilnika uplaćuju se u korist računa
  budžeta Federacije."
* tač. 3.1.4 (st. 4): kinds 10 and 11 "uplaćuju se u korist računa javnih prihoda kantonalnog budžeta".
* tač. 3.1.5 (st. 5): "Prihode iz tačke 3.1.3. ovog pravilnika u skladu sa članom 4. stav (1) tačka b) Zakona o
  pripadnosti javnih prihoda … uplaćuju pravna lica koja su u skladu sa Klasifikacijom djelatnosti Bosne i
  Hercegovine 2010 razvrstana prema sljedećim djelatnostima koje obavljaju:" and in its table "92 Djelatnost
  kockanja i klađenja / 92.0 Djelatnost kockanja i klađenja 711917".

**The collision.** A company liable for profit tax, classified under KD BiH 2010 in class 92.0 (gambling and
betting) by the activity it performs, which also performs another activity (say it runs a café), and is none of
the other kinds čl. 4 tač. b lists (no bank or other financial organisation, insurer or reinsurer, electricity,
post or telecommunications company). Gambling is not its only activity, so čl. 4 tač. b does not list it, and
čl. 10 tač. a gives its profit tax wholly to the cantons. The rulebook's tač. 3.1.5 makes it pay its profit tax
as kind 711917, and tač. 3.1.3 sends that kind to the Federation budget account. The tax goes to the
Federation's budget or it does not: no payment honours both (`collide`). A bylaw against its law, neither
yielding: genuine (`conflict`); the law is the one to apply (`law_prevails`).

**Readings.**

* The conduct is whether the company's profit tax is paid in favour of the Federation budget account
  (`toFederationBudget`). čl. 10 tač. a is read as a rule of belonging the payment must follow ("pripadaju …
  100%"): no part to the Federation. Which cantonal account, and the canton's sharing with municipalities
  (čl. 13 st. 3; rulebook tač. 3.1.6), are not modelled: they do not touch the clash.
* "preduzeća" opening čl. 4 tač. b is read as the general word the list then specifies (profit tax of companies:
  banks …, insurers …, legal persons in …), not as a separate item "all companies": read as an item it would
  leave čl. 10 tač. a nothing, since every company would be listed.
* "kojima je to jedina djelatnost" is read with the gambling legal persons, the nearest antecedent
  (`listedArt4b`). Read with every kind of the list (`listedArt4bWide`), it only shortens the list; the witness
  is unlisted on both readings (`witness_unlisted_wide`).
* The rulebook's payers are those "razvrstana prema sljedećim djelatnostima koje obavljaju" in class 92.0
  (`kd920`); whether KD BiH 2010 classifies a unit by its main activity or by every activity it performs (the
  classification is not in the corpus) does not matter here: the witness is classified in 92.0 on either.
  The rulebook writes no condition of a sole activity.
* "u skladu sa članom 4. stav (1) tačka b) Zakona" in tač. 3.1.5 is read as naming the provision the rulebook
  implements, not as a further condition on its payers: the sentence's payers are fixed by their classification
  alone. Read as a condition (only the legal persons čl. 4 tač. b lists pay under the table), the rulebook
  conforms and nothing collides (`conforming_reading_no_collision`). The finding rests on the first reading.
* "u skladu sa" is no clause by which either text gives way to the other ('ako zakonom nije drugačije
  određeno'); `yields` stays at its default. `enacted` is left unset on both: *lex posterior* never orders a
  law and its bylaw, and which amending act last wrote each point (22/09 for čl. 10; the rulebook's tač. 3.1.5
  may have been touched by one of its 25 amending acts) is not needed.
* Not read: the FBiH law on games of chance (not in the corpus). Whether it lets a licensed organiser perform
  other activities decides how common the witness is, not whether the texts collide in it: the profit tax of
  such a company is owed and has to be paid somewhere.
-/

namespace BihLaw.Findings.Bih0617CrossCheck

open BihLaw

/-- A legal person and its profit tax for a tax period while both texts are in force (the rulebook since
8 August 2020, its tač. 13.3; the law since 2006). -/
structure Situation where
  /-- it pays profit tax ("porez na dobit koji su uplatila"; rulebook tač. 3.1.1, the Zakon o porezu na dobit) -/
  profitTaxPayer : Bool
  /-- a company ("preduzeća", čl. 10 tač. a) -/
  enterprise : Bool
  /-- "banaka i drugih finansijskih organizacija" -/
  bankOrFinancial : Bool
  /-- "društava za osiguranje i reosiguranje imovine i lica" -/
  insurer : Bool
  /-- "pravnih lica, iz oblasti elektroprivrede" -/
  electricity : Bool
  /-- "pošte i telekomunikacija" -/
  postTelecom : Bool
  /-- "pravnih lica iz oblasti igara na sreću i zabavnih igara" -/
  gamblingField : Bool
  /-- "kojima je to jedina djelatnost" -/
  gamblingOnlyActivity : Bool
  /-- classified under KD BiH 2010 in "92.0 Djelatnost kockanja i klađenja" by the activity it performs
  (rulebook tač. 3.1.5) -/
  kd920 : Bool
  deriving Repr, DecidableEq

/-- Where the profit tax is paid. -/
structure Conduct where
  /-- in favour of the Federation budget account ("u korist računa budžeta Federacije") -/
  toFederationBudget : Bool
  deriving Repr, DecidableEq

/-- Listed in čl. 4 st. 1 tač. b, "kojima je to jedina djelatnost" read with the gambling legal persons. -/
def listedArt4b (s : Situation) : Prop :=
  s.bankOrFinancial = true ∨ s.insurer = true ∨ s.electricity = true ∨ s.postTelecom = true ∨
    (s.gamblingField = true ∧ s.gamblingOnlyActivity = true)

/-- Listed in čl. 4 st. 1 tač. b, "kojima je to jedina djelatnost" read with every kind of the list (the
reading not taken). -/
def listedArt4bWide (s : Situation) : Prop :=
  (s.bankOrFinancial = true ∨ s.insurer = true ∨ s.electricity = true ∨ s.postTelecom = true ∨
    s.gamblingField = true) ∧ s.gamblingOnlyActivity = true

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20 … 84/26 (unofficial consolidation of the Tax Administration to 84/26)",
    article }

/-- čl. 10 st. 1 tač. a, read with čl. 4 st. 1 tač. b. Conditions: profit tax "koji su uplatila" companies
("sva preduzeća") "koja nisu navedena u članu 4. stav 1. tačka b)". Content: it belongs 100% to the cantons, so
no part of it is paid in favour of the Federation budget. No exception is written. -/
def cantonalProfitTax : Norm Situation Conduct :=
  { source := lawSrc "čl. 10 st. 1 tač. a; čl. 4 st. 1 tač. b"
    scope := fun s => s.profitTaxPayer = true ∧ s.enterprise = true ∧ ¬ listedArt4b s
    deontic := .duty fun _ c => c.toFederationBudget = false }

/-- Rulebook tač. 3.1.5 with tač. 3.1.2 rbr 7 and tač. 3.1.3. Conditions: a legal person paying profit tax
("uplaćuju pravna lica"), classified in KD BiH 2010 class 92.0 by the activity it performs. Content: it pays
kind 711917, and kinds 1 to 9 "uplaćuju se u korist računa budžeta Federacije". No exception is written. -/
def federalGamblingProfitTax : Norm Situation Conduct :=
  { source := rulebookSrc "tač. 3.1.5, 3.1.3 (čl. 3.1 st. 5, 3; st. 2 rbr 7, st. 4)"
    scope := fun s => s.profitTaxPayer = true ∧ s.kd920 = true
    deontic := .duty fun _ c => c.toFederationBudget = true }

/-- The witness: a company paying profit tax, classified in class 92.0, in the field of games of chance but
with another activity besides, and none of the other kinds of čl. 4 tač. b. -/
def witness : Situation :=
  { profitTaxPayer := true, enterprise := true, bankOrFinancial := false, insurer := false,
    electricity := false, postTelecom := false, gamblingField := true, gamblingOnlyActivity := false,
    kd920 := true }

theorem witness_unlisted : ¬ listedArt4b witness := by
  unfold listedArt4b witness; decide

/-- On the wider reading of "kojima je to jedina djelatnost" the witness is unlisted too. -/
theorem witness_unlisted_wide : ¬ listedArt4bWide witness := by
  unfold listedArt4bWide witness; decide

theorem collide : Collide cantonalProfitTax federalGamblingProfitTax witness := by
  refine ⟨⟨⟨rfl, rfl, witness_unlisted⟩, fun e he => by cases he⟩,
    ⟨⟨rfl, rfl⟩, fun e he => by cases he⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c.toFederationBudget = false := h1
  have h2' : c.toFederationBudget = true := h2
  rw [h1'] at h2'
  cases h2'

/-- The texts collide for every company classified in 92.0 that čl. 4 tač. b does not list, not only for the
witness. -/
theorem collide_whenever_unlisted (s : Situation) (hp : s.profitTaxPayer = true)
    (he : s.enterprise = true) (hk : s.kd920 = true) (hu : ¬ listedArt4b s) :
    Collide cantonalProfitTax federalGamblingProfitTax s := by
  refine ⟨⟨⟨hp, he, hu⟩, fun e he => by cases he⟩, ⟨⟨hp, hk⟩, fun e he => by cases he⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c.toFederationBudget = false := h1
  have h2' : c.toFederationBudget = true := h2
  rw [h1'] at h2'
  cases h2'

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled :
    ¬ Settled cantonalProfitTax federalGamblingProfitTax ∧
      ¬ Settled federalGamblingProfitTax cantonalProfitTax :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails cantonalProfitTax federalGamblingProfitTax witness :=
  (superior_beats_posterior (a := cantonalProfitTax) (b := federalGamblingProfitTax) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- A company paying profit tax, classified in 92.0, with gambling not its only activity and none of the
other kinds of čl. 4 tač. b: the law gives its profit tax wholly to the cantons, the rulebook sends it to the
Federation budget account. -/
theorem conflict : GenuineConflict cantonalProfitTax federalGamblingProfitTax :=
  ⟨witness, collide, unsettled⟩

/-! ## The reading not taken -/

/-- Rulebook tač. 3.1.5 with "u skladu sa članom 4. stav (1) tačka b)" read as a further condition: only the
legal persons čl. 4 tač. b lists pay under the table. -/
def federalGamblingProfitTaxConforming : Norm Situation Conduct :=
  { federalGamblingProfitTax with
    scope := fun s => s.profitTaxPayer = true ∧ s.kd920 = true ∧ listedArt4b s }

/-- So read, the rulebook and the law never govern the same company: no collision anywhere. -/
theorem conforming_reading_no_collision (s : Situation) :
    ¬ Collide cantonalProfitTax federalGamblingProfitTaxConforming s :=
  fun ⟨ha, hb, _⟩ => ha.1.2.2 hb.1.2.2

end BihLaw.Findings.Bih0617CrossCheck

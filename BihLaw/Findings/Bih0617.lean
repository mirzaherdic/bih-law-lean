import BihLaw.Defeasible

/-!
# BIH-0617: the profit tax of a gambling company for which gambling is not its only activity: the cantons' by the Zakon o pripadnosti javnih prihoda u FBiH (čl. 4 tač. b, čl. 10 tač. a), the Federation budget's by the payment rulebook (tač. 3.1.3, 3.1.5)

**The law.** Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 22/06,
43/08, 22/09, 35/14, 94/15, 17/22; 22/06 from the Government's register with the amending acts applied in `corpus/`,
MH-695; čl. 4 is 22/06's, čl. 10 22/09's, whose tač. a repeats 22/06's). Čl. 4 st. 1: "Federaciji pripadaju prihodi,
kako slijedi: … b) 100% od poreza na dobit preduzeća, banaka i drugih finansijskih organizacija, društava za osiguranje
i reosiguranje imovine i lica, pravnih lica, iz oblasti elektroprivrede, pošte i telekomunikacija i pravnih lica iz
oblasti igara na sreću i zabavnih igara kojima je to jedina djelatnost;". Čl. 10 st. 1: "Kantonima, pored udjela u
raspodjeli prihoda iz člana 6. ovog Zakona, pripadaju i drugi javni prihodi, kako slijedi: a) 100% od poreza na dobit
koji su uplatila sva preduzeća koja nisu navedena u članu 4. stav 1. tačka b) ovog Zakona.;".

**The rulebook.** The Federal Ministry of Finance's Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda
u Federaciji Bosne i Hercegovine (54/20 … 84/26, the Tax Administration's unofficial consolidation to 84/26 in
`corpus/`, MH-688, MH-691), the law's bylaw (čl. 19 st. 2 of the law). Tač. 3.1.2: "Vrste javnih prihoda od poreza na
dobit su: … 7. Porez na dobit pravnih lica iz oblasti igara na sreću 711917 … 10. Porez na dobit 711211". Tač. 3.1.3:
"Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog pravilnika uplaćuju se u korist računa budžeta Federacije." Tač. 3.1.5:
"Prihode iz tačke 3.1.3. ovog pravilnika u skladu sa članom 4. stav (1) tačka b) Zakona o pripadnosti javnih prihoda
… uplaćuju pravna lica koja su u skladu sa Klasifikacijom djelatnosti Bosne i Hercegovine 2010 razvrstana prema
sljedećim djelatnostima koje obavljaju: … 92 Djelatnost kockanja i klađenja 92.0 Djelatnost kockanja i klađenja
711917". Tač. 3.1.4 sends kinds 10 and 11 to the cantonal budget.

**The collision.** A company classified in 92.0 that organises games of chance and also carries on another activity (a
hotel, a restaurant) is not a legal person "iz oblasti igara na sreću i zabavnih igara kojima je to jedina djelatnost",
nor any other legal person čl. 4 tač. b lists, so its profit tax belongs to the canton (čl. 10 tač. a). The rulebook
makes it pay that tax as kind 711917 to the account of the Federation budget (tač. 3.1.5 with 3.1.3). One payment goes
to one budget's account.

Modelling choices.
* **The conduct** is the budget whose account the profit tax is paid to (`Budget`). The law addresses no payer: it
  says to whom the tax belongs ("pripadaju"). Read as a norm of conduct, it requires that the tax reach the budget it
  belongs to; the payer routes it, and the rulebook (the law's bylaw on payment) puts the routing on the payer. That
  reading is written in the finding's explanation.
* **The situation** has the conditions of both norms and nothing else: whether the payer is a company ("preduzeće",
  čl. 10 tač. a), whether it is a legal person "iz oblasti igara na sreću i zabavnih igara" and whether that is its only
  activity (čl. 4 tač. b), whether it falls under another item of čl. 4 tač. b (banks and other financial
  organisations, insurance and reinsurance companies, electricity, post and telecommunications; one field, since the
  witness is none of them on any reading of the list), and whether it is classified in class 92.0 of the
  Klasifikacija djelatnosti BiH 2010 (tač. 3.1.5). How a legal person is classified (by its main activity, or by every
  activity it carries on) the rulebook leaves to the classification, which is not in `corpus/`: the witness is
  classified in 92.0 on either reading.
* **'kojima je to jedina djelatnost'** is read as attaching at least to the gambling item, the nearest antecedent; read
  as attaching to every item it attaches to the gambling item too, and the witness is none of the other items, so the
  result is the same.
* **Priority data.** A law against its bylaw: specialis and posterior do not reach across ranks, and neither text says
  it yields to the other (tač. 3.1.5 says it pays "u skladu sa članom 4. stav (1) tačka b)", which is a claim of
  conformity, not a clause of priority): `unsettled_of_rank_ne`. The law prevails by `superior` (`law_prevails`), which
  is what makes the bylaw unlawful where they collide.
-/

namespace BihLaw.Findings.Bih0617

open BihLaw

/-- The budget whose account a payment of profit tax is credited to. -/
inductive Budget where
  /-- the account of the Federation budget ("računa budžeta Federacije", tač. 3.1.3) -/
  | federation
  /-- the account of public revenues of the cantonal budget ("računa javnih prihoda kantonalnog budžeta", tač. 3.1.4) -/
  | canton
  deriving DecidableEq

/-- A legal person paying profit tax for one period. -/
structure Payer where
  /-- It pays the profit tax due under the Zakon o porezu na dobit (rulebook tač. 3.1.1; law čl. 10 tač. a "porez na
  dobit koji su uplatila"). -/
  paysProfitTax : Bool
  /-- It is a company: "preduzeća" (čl. 10 tač. a). -/
  company : Bool
  /-- It is a legal person "iz oblasti igara na sreću i zabavnih igara" (čl. 4 tač. b). -/
  gambling : Bool
  /-- Games of chance and entertainment games are its only activity: "kojima je to jedina djelatnost" (čl. 4 tač. b). -/
  onlyActivity : Bool
  /-- It falls under another item of čl. 4 tač. b: banks and other financial organisations, insurance and reinsurance
  companies, legal persons in electricity, post and telecommunications. -/
  otherListed : Bool
  /-- It is classified in "92.0 Djelatnost kockanja i klađenja" of the Klasifikacija djelatnosti Bosne i Hercegovine
  2010 among the activities it carries on (tač. 3.1.5). -/
  classified920 : Bool

/-- Listed in čl. 4 st. 1 tač. b: a legal person of an item other than gambling, or a legal person in games of chance
and entertainment games for which that is its only activity. -/
def listed (s : Payer) : Prop := s.otherListed = true ∨ (s.gambling = true ∧ s.onlyActivity = true)

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22",
    article }

def bylawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26",
    article }

/-- Law čl. 10 st. 1 tač. a, read with čl. 4 st. 1 tač. b: "Kantonima … pripadaju … a) 100% od poreza na dobit koji
su uplatila sva preduzeća koja nisu navedena u članu 4. stav 1. tačka b) ovog Zakona."; čl. 4 st. 1 tač. b: "…
pravnih lica iz oblasti igara na sreću i zabavnih igara kojima je to jedina djelatnost;".

Conditions encoded: a company paying its profit tax that čl. 4 st. 1 tač. b does not list (`listed`). Compliant: the
tax is paid to the cantonal budget, to which it belongs. No exception is written elsewhere in the act; čl. 5 leaves the
kinds of revenue and their instruments to special federal laws, not their belonging. -/
def cantons : Norm Payer Budget :=
  { source := lawSrc "čl. 10 tač. a",
    enacted := 20060509,
    scope := fun s => s.paysProfitTax = true ∧ s.company = true ∧ ¬ listed s,
    deontic := .duty fun _ b => b = .canton }

/-- Rulebook tač. 3.1.5: "Prihode iz tačke 3.1.3. ovog pravilnika … uplaćuju pravna lica koja su u skladu sa
Klasifikacijom djelatnosti Bosne i Hercegovine 2010 razvrstana prema sljedećim djelatnostima koje obavljaju: … 92.0
Djelatnost kockanja i klađenja 711917", with tač. 3.1.3: "Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog pravilnika
uplaćuju se u korist računa budžeta Federacije." (711917 is rbr 7 of tač. 3.1.2).

Conditions encoded: a legal person classified in 92.0 paying its profit tax (a company is a legal person; the rulebook
asks nothing more). Compliant: the tax is paid to the account of the Federation budget. -/
def rulebook : Norm Payer Budget :=
  { source := bylawSrc "čl. 3.1 st. 5",
    enacted := 20200808,
    scope := fun s => s.paysProfitTax = true ∧ s.classified920 = true,
    deontic := .duty fun _ b => b = .federation }

/-- The witness: a company classified in 92.0 that runs a casino and also a hotel, paying its profit tax. It is a legal
person in games of chance, but that is not its only activity, and it is no bank, insurer, electricity, post or
telecommunications company. -/
def witness : Payer :=
  { paysProfitTax := true, company := true, gambling := true, onlyActivity := false, otherListed := false,
    classified920 := true }

theorem witness_not_listed : ¬ listed witness := by
  intro h
  rcases h with h | ⟨_, h⟩ <;> exact Bool.noConfusion h

/-- Both norms govern the witness, and one payment cannot go to the account of the cantonal budget and to that of the
Federation budget. -/
theorem collide : Collide cantons rulebook witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, witness_not_listed⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Budget.noConfusion (h1.symm.trans h2)⟩

/-- The witness in words: a company classified in 92.0 that runs a casino and a hotel and pays its profit tax. Gambling
is not its only activity, so čl. 4 tač. b does not list it and čl. 10 tač. a gives its profit tax to the canton; the
rulebook, by its class 92.0, makes it pay that tax as kind 711917 to the Federation budget. A law against its bylaw: no
reconciling rule decides. -/
theorem conflict : GenuineConflict cantons rulebook :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply (superior), which makes the rulebook unlawful in the witness. -/
theorem law_prevails : Prevails cantons rulebook witness := by
  refine ⟨collide.1, collide.2.1, ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Rank.noConfusion h.2.1
  | posterior => exact Rank.noConfusion h.2.1
  | superior =>
    rcases h.1 with ⟨_, h⟩ | h | h
    · exact absurd h (by decide)
    · cases h.1
    · exact h
  | express =>
    rcases h with h | ⟨h, _⟩ <;> exact h

/-- Control: a legal person in games of chance for which that is its only activity is listed in čl. 4 tač. b, so the
law does not give its profit tax to the canton, and nothing collides. -/
theorem no_collision_if_only_activity (s : Payer) (hg : s.gambling = true) (ho : s.onlyActivity = true) :
    ¬ Collide cantons rulebook s := by
  intro ⟨⟨⟨_, _, hl⟩, _⟩, _, _⟩
  exact hl (Or.inr ⟨hg, ho⟩)

/-- Control: a legal person not classified in 92.0 is outside the row of tač. 3.1.5, and nothing collides. -/
theorem no_collision_if_not_920 (s : Payer) (h : s.classified920 = false) : ¬ Collide cantons rulebook s := by
  intro ⟨_, ⟨⟨_, hc⟩, _⟩, _⟩
  rw [h] at hc
  exact Bool.noConfusion hc

end BihLaw.Findings.Bih0617

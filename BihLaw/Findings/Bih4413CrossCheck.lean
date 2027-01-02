import BihLaw.Defeasible

/-!
# BIH-4413, cross-check (MH-3972)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o socijalnoj skrbi of Kanton 10 (5/98, 6/23), čl. 1–105, 231–243;
Zakon o osnovama socijalne zaštite … of the Federation (36/99 with its amendments), čl. 1–53, 97–109.

**Claim.** Maintenance aid for the owner of property that could be sold or let, or for a household that gave property
away: refused (cantonal čl. 25, 26, 32) against a right under three conditions, none about property (federal čl. 22 st. 1).

## Readings

* *One right.* The cantonal 'pomoć za uzdržavanje' is read as the federal 'stalna novčana pomoć': the same kind of
  person, want of income and of relatives able to maintain them; cantonal čl. 19 st. 1 gives it under the conditions
  'propisanim ovim i Federalnim Zakonom'. An inference. Were it a further right under federal čl. 19 st. 3, the
  canton could limit it freely (`no_collision_separate`).
* *'Ovim i Federalnim Zakonom'* joins the conditions of both laws, so the cantonal bars still apply. Only if the
  words put the federal conditions in the place of the cantonal bars would nothing collide
  (`no_collision_if_federal_replaces`).
* *Federal čl. 19 st. 2* leaves conditions to the canton 'ukoliko to nije uređeno ovim zakonom'. Čl. 22 st. 1 itself
  lists the conditions of this right. Čl. 27 st. 1 leaves to the canton the amount and which income counts.
* *Property and income.* Cantonal čl. 26 does not add a sum to the income; it bars the aid because income could be had.
  If it is taken as a rule on which income counts (federal čl. 27 st. 1), the owner has enough income and does not meet
  federal condition 2 (`no_collision_if_counted`). The gift of čl. 32 leaves nothing to count, so `conflict` does
  not depend on this.
* *Cantonal čl. 32* bars the aid only for the period in which the aid would add up to the base of the property tax. The
  gift and the sale are separate limbs; only the gift is proved, as a sale leaves money.

**Changed after the comparison with the first module.** As committed blind, the two findings of the centre that čl. 26
asks for were one `Bool` field; they are open terms now, as the first module has them, and the theorem on the owner takes
them as a hypothesis. The theorem on the gift, `conflict_gift` then, is unchanged but for its name.
-/

namespace BihLaw.Findings.Bih4413CrossCheck

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi",
    gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article }

def fed (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom",
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article }

inductive Odluka where
  | priznato
  | odbijeno
  deriving DecidableEq, Repr

/-- A person who asks for the aid, or for whose household it is asked. -/
structure Podnosilac where
  /-- Citizen of BiH (cantonal čl. 15 st. 1; federal čl. 7 st. 4). -/
  drzavljanin : Bool
  /-- Residence in the canton before the request (cantonal čl. 15 st. 1; federal čl. 22 st. 2). -/
  prebivaliste : Bool
  /-- Convicted of a crime named in federal čl. 7 st. 1. -/
  osudjen : Bool
  /-- Uses or can use the same right under other rules (federal čl. 7 st. 2). -/
  istoPravoDrugdje : Bool
  /-- Unfit for work or prevented from working (federal čl. 22 st. 1 tač. 1, čl. 23). -/
  nesposobanIliSprijecen : Bool
  /-- Income below what is enough for maintenance (federal čl. 22 st. 1 tač. 2; cantonal čl. 19 st. 1, 20). -/
  nedovoljnoPrihoda : Bool
  /-- No relative bound by law to maintain the person, or none able to (federal čl. 22 st. 1 tač. 3). -/
  nemaObveznika : Bool
  /-- Owns property (cantonal čl. 26 st. 1). -/
  imaImovinu : Bool
  /-- The property is a child's and the centre exempted it (cantonal čl. 26 st. 2). -/
  izuzetaImovinaDjeteta : Bool
  /-- 'darovali svoju imovinu' (cantonal čl. 32). -/
  darovaoImovinu : Bool
  /-- The period of cantonal čl. 32 is still running. -/
  razdobljeClana32 : Bool

/-- Federal čl. 7 st. 1, 2 and 4: persons convicted of the named crimes, persons who use or can use the same right
under other rules, and persons who are not citizens cannot exercise the rights of the law. -/
def iskljuceni : Exception Podnosilac :=
  { source := fed "čl. 7 st. 1, 2, 4",
    holds := fun s => s.osudjen = true ∨ s.istoPravoDrugdje = true ∨ s.drzavljanin = false }

/-- Cantonal čl. 26 st. 2: "Iznimno od stavka 1. ovoga članka imovina djeteta može se izuzeti od opterećenja ili
otuđenja, o čemu odlučuje nadežni centar za socijalnu skrb." -/
def imovinaDjeteta : Exception Podnosilac :=
  { source := k10 "čl. 26 st. 2", holds := fun s => s.izuzetaImovinaDjeteta = true }

/-- Cantonal čl. 26 st. 1, what the property could bring. -/
def moguciPrihod : OpenTerm Podnosilac :=
  { term := "prihode može ostvariti prodajom imovine ili davanjem u zakup ili najam imovine",
    source := k10 "čl. 26 st. 1", decidedBy := "the centre for social care, under appeal and court review",
    why := "a forecast for which the law gives no measure" }

/-- Cantonal čl. 26 st. 1, which property counts. -/
def izvanPotreba : OpenTerm Podnosilac :=
  { term := "imovine koja ne služi njoj ni članovima njezine obitelji za podmirenje osnovnih životnih potreba",
    source := k10 "čl. 26 st. 1", decidedBy := "the centre for social care, under appeal and court review",
    why := "the law does not say which property serves the basic needs" }

/-- Cantonal čl. 25: "Pravo na pomoć za uzdržavanje nema samac niti član obitelji koji: • može sam sebe uzdržavati, …";
čl. 26 st. 1: "Smatra se da u smislu članka 25. ovoga Zakona osoba može sama sebe uzdržavati ako prihode može ostvariti
prodajom imovine ili davanjem u zakup ili najam imovine koja ne služi njoj ni članovima njezine obitelji za podmirenje
osnovnih životnih potreba." -/
def odbijanjeVlasniku : Norm Podnosilac Odluka :=
  { source := k10 "čl. 25, 26 st. 1",
    scope := fun s => s.drzavljanin = true ∧ s.prebivaliste = true ∧ s.imaImovinu = true ∧
      moguciPrihod.Holds s ∧ izvanPotreba.Holds s,
    exceptions := [imovinaDjeteta],
    deontic := .duty fun _ o => o = .odbijeno }

/-- Cantonal čl. 32: "Samac ili obitelj koji su ostvarili sredstva prodajom imovine ili su darovali svoju imovinu nemaju
pravo na pomoć za uzdržavanje za razdoblje za koje iznos pomoći odgovara visini osnovice za plaćanje poreza na promet
nekretninama." -/
def odbijanjeDarovatelju : Norm Podnosilac Odluka :=
  { source := k10 "čl. 32",
    scope := fun s => s.drzavljanin = true ∧ s.prebivaliste = true ∧ s.darovaoImovinu = true ∧
      s.razdobljeClana32 = true,
    deontic := .duty fun _ o => o = .odbijeno }

/-- Federal čl. 22 st. 1: "Pravo na stalnu novčanu i drugu materijalnu pomoć imaju lica i porodice, pod sljedećim
uvjetima: 1) da su nesposobni za rad, odnosno spriječeni u ostvarivanju prava na rad, 2) da nemaju dovoljno prihoda za
izdržavanje, 3) da nemaju članova porodice koji su po zakonu obavezni da ih izdržavaju ili ako ih imaju, da ta lica nisu
u mogućnosti da izvršavaju obavezu izdržavanja." -/
def pravo : Norm Podnosilac Odluka :=
  { source := fed "čl. 22 st. 1",
    scope := fun s => s.prebivaliste = true ∧ s.nesposobanIliSprijecen = true ∧ s.nedovoljnoPrihoda = true ∧
      s.nemaObveznika = true,
    exceptions := [iskljuceni],
    deontic := .permission fun _ o => o = .priznato }

/-- Owns a plot that could be let. -/
def vlasnik : Podnosilac :=
  { drzavljanin := true, prebivaliste := true, osudjen := false, istoPravoDrugdje := false,
    nesposobanIliSprijecen := true, nedovoljnoPrihoda := true, nemaObveznika := true, imaImovinu := true,
    izuzetaImovinaDjeteta := false, darovaoImovinu := false, razdobljeClana32 := false }

/-- Gave the plot away. -/
def darovatelj : Podnosilac :=
  { vlasnik with imaImovinu := false, darovaoImovinu := true, razdobljeClana32 := true }

/-- A person of 70 without income or relatives able to maintain them owns a plot that could be let. The canton deems
them able to maintain themselves and refuses, if the centre finds that the plot could bring income and serves no basic
need; they meet all three federal conditions. -/
theorem conflict_owner (h : Determined [moguciPrihod, izvanPotreba] vlasnik) :
    GenuineConflict pravo odbijanjeVlasniku := by
  refine ⟨vlasnik, ⟨⟨by simp [pravo, vlasnik], by simp [pravo, iskljuceni, vlasnik]⟩,
    ⟨⟨rfl, rfl, rfl, h _ (.head _), h _ (.tail _ (.head _))⟩, by simp [odbijanjeVlasniku, imovinaDjeteta, vlasnik]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [pravo, odbijanjeVlasniku, k10, fed]) (fun h => h) (fun h => h)⟩
  exact ⟨.priznato, rfl, by simp⟩

/-- The same person gave the plot away last month: cantonal čl. 32 refuses for its period. -/
theorem conflict : GenuineConflict pravo odbijanjeDarovatelju := by
  refine ⟨darovatelj, ⟨⟨by simp [pravo, darovatelj, vlasnik], by simp [pravo, iskljuceni, darovatelj, vlasnik]⟩,
    ⟨by simp [odbijanjeDarovatelju, darovatelj, vlasnik], by simp [odbijanjeDarovatelju]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [pravo, odbijanjeDarovatelju, k10, fed]) (fun h => h) (fun h => h)⟩
  exact ⟨.priznato, rfl, by simp⟩

/-- The federal right if what the property could bring counts as income that is enough. -/
def pravoUzImovinu : Norm Podnosilac Odluka :=
  { pravo with scope := fun s => pravo.scope s ∧ (moguciPrihod.Holds s → s.izuzetaImovinaDjeteta = true) }

theorem no_collision_if_counted (s : Podnosilac) : ¬ Collide pravoUzImovinu odbijanjeVlasniku s := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.mem_cons_self ..) (ha.1.2 hb.1.2.2.2.1)

/-- The cantonal bar if the reference of čl. 19 st. 1 puts the federal conditions in its place. -/
def odbijanjeUzFederalni : Norm Podnosilac Odluka :=
  { odbijanjeVlasniku with exceptions := [imovinaDjeteta, { source := k10 "čl. 19 st. 1", holds := pravo.scope }] }

theorem no_collision_if_federal_replaces (s : Podnosilac) : ¬ Collide pravo odbijanjeUzFederalni s := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)) ha.1

/-- Decisions on two separate rights: the federal aid and a further cantonal one. -/
def pravoOdvojeno : Norm Podnosilac (Odluka × Odluka) :=
  { source := pravo.source, scope := pravo.scope, exceptions := pravo.exceptions,
    deontic := .permission fun _ o => o.1 = .priznato ∧ o.2 = .odbijeno }

def odbijanjeOdvojeno : Norm Podnosilac (Odluka × Odluka) :=
  { source := odbijanjeVlasniku.source, scope := odbijanjeVlasniku.scope, exceptions := odbijanjeVlasniku.exceptions,
    deontic := .duty fun _ o => o.2 = .odbijeno }

theorem no_collision_separate (s : Podnosilac) : ¬ Collide pravoOdvojeno odbijanjeOdvojeno s := by
  intro ⟨_, _, o, h, hn⟩
  exact hn h.2

end BihLaw.Findings.Bih4413CrossCheck

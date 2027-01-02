import BihLaw.Defeasible

/-!
# BIH-4412, cross-check (MH-3972)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o socijalnoj skrbi of Kanton 10 (5/98, 6/23), čl. 1–105, 231–243;
Zakon o osnovama socijalne zaštite … of the Federation (36/99 with its amendments), čl. 1–53, 97–109.

**Claim.** Maintenance aid for a mother with a baby, registered as unemployed, who turns down a job: refused (cantonal
čl. 25, 27, 28) against a right (federal čl. 22 st. 1, 23 tač. 4).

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
* *The cantonal exceptions* (čl. 28) name five groups; a parent of a small child is none of them. Čl. 30 lets the federal
  law say otherwise who is 'potpuno nesposoban za rad'. Federal čl. 23 joins two groups, 'nesposobnim za rad, odnosno
  spriječenim', and the parent of tač. 4 is of the second, so čl. 30 does not bring her into čl. 28.
* *Who is a beneficiary.* Federal čl. 12 and 15 speak of persons unfit for work; čl. 22 and 23 extend this right
  expressly to those prevented from working, and would say nothing of parents if čl. 12 shut them out.
-/

namespace BihLaw.Findings.Bih4412CrossCheck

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

/-- A parent who asks for the aid. -/
structure Roditelj where
  /-- Citizen of BiH (cantonal čl. 15 st. 1; federal čl. 7 st. 4). -/
  drzavljanin : Bool
  /-- Residence in the canton before the request (cantonal čl. 15 st. 1; federal čl. 22 st. 2). -/
  prebivaliste : Bool
  /-- Convicted of a crime named in federal čl. 7 st. 1. -/
  osudjen : Bool
  /-- Uses or can use the same right under other rules (federal čl. 7 st. 2). -/
  istoPravoDrugdje : Bool
  /-- Cares for a child up to one year of age (federal čl. 23 tač. 4). -/
  dijeteDoGodine : Bool
  /-- No relative bound by law to maintain the parent, or none able to (federal čl. 22 st. 1 tač. 3, 23 tač. 4;
  cantonal čl. 25 bullet 2, čl. 29). -/
  nemaObveznika : Bool
  /-- Income below what is enough for maintenance (federal čl. 22 st. 1 tač. 2; cantonal čl. 19 st. 1, 20). -/
  nedovoljnoPrihoda : Bool
  /-- 'uredno prijavljena kod službe za zapošljavanje' -/
  prijavljen : Bool
  /-- 'odbije ponuđeno zaposlenje neovisno o stručnoj spremi' -/
  odbioPosao : Bool
  /-- One of the five groups of cantonal čl. 28. -/
  grupaClana28 : Bool

/-- Federal čl. 7 st. 1, 2 and 4: persons convicted of the named crimes, persons who use or can use the same right
under other rules, and persons who are not citizens cannot exercise the rights of the law. -/
def iskljuceni : Exception Roditelj :=
  { source := fed "čl. 7 st. 1, 2, 4",
    holds := fun s => s.osudjen = true ∨ s.istoPravoDrugdje = true ∨ s.drzavljanin = false }

/-- Cantonal čl. 28: "Odredbe iz članka 27. ovoga Zakona ne odnose se na: • potpuno radno nesposobnu osobu, • dijete od
15. do navršene 18. godine života, …, • studente …, • osobu s trajnim smetnjama …, • osobu koja u obitelji čuva
invalidnu ili teško oboljelu osobu, …" -/
def clan28 : Exception Roditelj :=
  { source := k10 "čl. 28", holds := fun s => s.grupaClana28 = true }

/-- Cantonal čl. 25: "Pravo na pomoć za uzdržavanje nema samac niti član obitelji koji: • može sam sebe uzdržavati, …";
čl. 27: "Smatra se da u smislu članka 25. ovoga Zakona osoba može sama sebe uzdržavati ako je uredno prijavljena kod
službe za zapošljavanje te odbije ponuđeno zaposlenje neovisno o stručnoj spremi, …" -/
def odbijanje : Norm Roditelj Odluka :=
  { source := k10 "čl. 25, 27, 28",
    scope := fun s => s.drzavljanin = true ∧ s.prebivaliste = true ∧ s.prijavljen = true ∧ s.odbioPosao = true,
    exceptions := [clan28],
    deontic := .duty fun _ o => o = .odbijeno }

/-- Federal čl. 22 st. 1: "Pravo na stalnu novčanu i drugu materijalnu pomoć imaju lica i porodice, pod sljedećim
uvjetima: 1) da su nesposobni za rad, odnosno spriječeni u ostvarivanju prava na rad, 2) da nemaju dovoljno prihoda za
izdržavanje, 3) da nemaju članova porodice koji su po zakonu obavezni da ih izdržavaju …"; čl. 23: "Nesposobnim za rad,
odnosno spriječenim … smatra se lice: … 4) roditelji, … koji se stara o jednom ili više djece do jedne godine života,
a nema članove porodice ni srodnike koje su po zakonu obavezni da ga izdržavaju ili ako ih ima, da ta lica nisu u
mogućnosti …" -/
def pravo : Norm Roditelj Odluka :=
  { source := fed "čl. 22 st. 1; čl. 23 tač. 4",
    scope := fun s => s.prebivaliste = true ∧ s.dijeteDoGodine = true ∧ s.nemaObveznika = true ∧
      s.nedovoljnoPrihoda = true,
    exceptions := [iskljuceni],
    deontic := .permission fun _ o => o = .priznato }

def witness : Roditelj :=
  { drzavljanin := true, prebivaliste := true, osudjen := false, istoPravoDrugdje := false, dijeteDoGodine := true,
    nemaObveznika := true, nedovoljnoPrihoda := true, prijavljen := true, odbioPosao := true, grupaClana28 := false }

/-- A mother without income or relatives able to maintain her cares alone for a child of six months. She is registered
as unemployed and turns down a job. The canton deems her able to maintain herself and refuses the aid; the Federation
counts her as prevented from working and gives her the right. -/
theorem conflict : GenuineConflict pravo odbijanje := by
  refine ⟨witness, ⟨⟨by simp [pravo, witness], by simp [pravo, iskljuceni, witness]⟩,
    ⟨by simp [odbijanje, witness], by simp [odbijanje, clan28, witness]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [pravo, odbijanje, k10, fed]) (fun h => h) (fun h => h)⟩
  exact ⟨.priznato, rfl, by simp⟩

/-- The cantonal bar if the reference of čl. 19 st. 1 puts the federal conditions in its place. -/
def odbijanjeUzFederalni : Norm Roditelj Odluka :=
  { odbijanje with exceptions := [clan28, { source := k10 "čl. 19 st. 1", holds := pravo.scope }] }

theorem no_collision_if_federal_replaces (s : Roditelj) : ¬ Collide pravo odbijanjeUzFederalni s := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)) ha.1

/-- Decisions on two separate rights: the federal aid and a further cantonal one. -/
def pravoOdvojeno : Norm Roditelj (Odluka × Odluka) :=
  { source := pravo.source, scope := pravo.scope, exceptions := pravo.exceptions,
    deontic := .permission fun _ o => o.1 = .priznato ∧ o.2 = .odbijeno }

def odbijanjeOdvojeno : Norm Roditelj (Odluka × Odluka) :=
  { source := odbijanje.source, scope := odbijanje.scope, exceptions := odbijanje.exceptions,
    deontic := .duty fun _ o => o.2 = .odbijeno }

theorem no_collision_separate (s : Roditelj) : ¬ Collide pravoOdvojeno odbijanjeOdvojeno s := by
  intro ⟨_, _, o, h, hn⟩
  exact hn h.2

end BihLaw.Findings.Bih4412CrossCheck

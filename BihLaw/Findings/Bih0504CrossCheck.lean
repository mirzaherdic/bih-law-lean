import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0504, cross-check (MH-612)

Second formalization, written without reading `BihLaw.Findings.Bih0504` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23,
20/25), chapter XI ("PERIOD OPOREZIVANJA, OBRAČUNAVANJA I PLAĆANJA PDV-A"):

* čl. 38 st. 1: "Poreski period za koji se obračunava PDV je jedan kalendarski mjesec."
* čl. 39 st. 1: "Obveznici su dužni svoju PDV obavezu obračunatu za određeni poreski period navesti u mjesečnoj PDV
  prijavi."; st. 2: "Prijavu iz stava 1. ovog člana obveznik podnosi do 10-og u mjesecu po isteku poreskog
  perioda."; st. 3: "Obveznik podnosi prijavu za PDV bez obzira da li je obavezan platiti PDV u periodu za koji je
  prijava podnesena."
* čl. 61 st. 4: "UIO može uslovno dati rješenje za dobrovoljnu registraciju licu koje kupuje i izgrađuje objekte i
  vrši unapređenja zemljišta u svrhu prodaje obvezniku."; st. 7: "UIO može bliže propisati postupak dobrovoljne
  registracije prema ovom članu."

*Reading.* Čl. 38–39 bind every registered taxpayer (čl. 57 st. 3 'registrirani obveznici'), a voluntarily
registered one included; no exception in chapter XI or elsewhere. Čl. 61 st. 4 lets the Authority grant the
registration conditionally and st. 7 to prescribe its procedure; read as not a power to set another tax period
(čl. 38 has no 'ako nije drugačije propisano'). Duty: a monthly return for each calendar month, by the 10th of the
next month, whether or not tax is due.

**Bylaw.** Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05, …, 45/26),
čl. 88a:

* st. 1: "Lica koja prodaju nepokretnu imovinu registriranom poreznom obvezniku mogu podnijeti zahtjev za
  dobrovoljnu registraciju za PDV. …"
* st. 2: "Na osnovu člana 61. stav (4) i (7) Zakona, odredbe iz Glave XI Zakona se ne primjenjuju. Umjesto toga,
  porezni period se određuje kao period od dana kada se građevinsko zemljište ili objekat kupi ili od dana kad
  započne sa gradnjom do 30 dana po nastanku porezne obaveze."

*Reading.* For a person registered under st. 1, the tax period runs from the purchase (or start of construction)
to 30 days after the tax point; chapter XI, the monthly return included, does not apply. Permission: no monthly
return for a calendar month inside that period.

**Priority.** A state law and its implementing bylaw (law čl. 70 st. 2); neither yields (the bylaw names its
basis, but no clause of the law gives way to it). Different ranks: genuine.

**Conduct.** Whether the person files a VAT return for calendar month `m` (as its tax period) by the 10th of the
following month.
-/

namespace BihLaw.Findings.Bih0504CrossCheck

open BihLaw

/-- A registered person and one calendar month `m` that has ended. -/
structure Situation where
  /-- the person is registered for VAT (a registered taxpayer) during month `m` -/
  registered : Bool
  /-- the registration is the voluntary one of bylaw čl. 88a st. 1 (seller of immovable property to a registered
  taxpayer; law čl. 61 st. 4) -/
  voluntaryRealEstate : Bool
  /-- month `m` lies inside the period from the purchase or start of construction to 30 days after the tax
  point -/
  insideSpecialPeriod : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- a VAT return for calendar month `m` is filed by the 10th of the next month -/
  filesMonthlyReturn : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 38 st. 1 and čl. 39 st. 1–3: "Poreski period … je jedan kalendarski mjesec."; "Obveznici su dužni …
navesti u mjesečnoj PDV prijavi."; "… podnosi do 10-og u mjesecu po isteku poreskog perioda."; "… bez obzira da li
je obavezan platiti PDV …". Condition: a registered taxpayer, a calendar month ended. Duty: file the monthly
return. -/
def lawMonthly : Norm Situation Conduct :=
  { source := zakon "čl. 38 st. 1; čl. 39 st. 1-3",
    scope := fun s => s.registered = true,
    deontic := .duty fun _ c => c.filesMonthlyReturn = true }

/-- Bylaw čl. 88a st. 2: "odredbe iz Glave XI Zakona se ne primjenjuju. Umjesto toga, porezni period se određuje
kao period od dana kada se građevinsko zemljište ili objekat kupi ili od dana kad započne sa gradnjom do 30 dana po
nastanku porezne obaveze." Conditions: registered under st. 1, month inside that period. Permission: no monthly
return. -/
def bylawSpecialPeriod : Norm Situation Conduct :=
  { source := pravilnik "čl. 88a st. 2",
    scope := fun s => s.registered = true ∧ s.voluntaryRealEstate = true ∧ s.insideSpecialPeriod = true,
    deontic := .permission fun _ c => c.filesMonthlyReturn = false }

/-- A builder voluntarily registered to sell a new building to a registered company; a month of construction
before the sale. -/
def witness : Situation :=
  { registered := true, voluntaryRealEstate := true, insideSpecialPeriod := true }

theorem clash (s : Situation) : Deontic.Clash lawMonthly.deontic bylawSpecialPeriod.deontic s :=
  ⟨⟨false⟩, rfl, Bool.noConfusion⟩

theorem unsettled : ¬ Settled lawMonthly bylawSpecialPeriod ∧ ¬ Settled bylawSpecialPeriod lawMonthly :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a person voluntarily registered under bylaw čl. 88a st. 1 to sell a building to a registered
taxpayer; a calendar month of construction, after registration and before the sale, has ended. Law čl. 38–39
oblige every registered taxpayer to file a return for that month by the 10th of the next, tax due or not; bylaw
čl. 88a st. 2 disapplies chapter XI and makes the whole construction period one tax period, so no return for the
month. Law against bylaw, no yielding clause: genuine. -/
theorem conflict : GenuineConflict bylawSpecialPeriod lawMonthly :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      ⟨⟨false⟩, rfl, Bool.noConfusion⟩⟩,
    ⟨unsettled.2, unsettled.1⟩⟩

/-- Control: a month outside the special period (after it ends) is under the law alone; no collision. -/
theorem no_collision_outside :
    ¬ Collide bylawSpecialPeriod lawMonthly { witness with insideSpecialPeriod := false } := by
  intro ⟨⟨⟨_, _, h⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0504CrossCheck

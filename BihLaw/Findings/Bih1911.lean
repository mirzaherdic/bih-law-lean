import BihLaw.Defeasible

/-!
# BIH-1911 (rejected): record books of office work: 'vode se i u elektronskom obliku' (FBiH Pravilnik o kancelarijskom poslovanju čl. 7 st. 6) and electronic keeping under technical conditions (čl. 39 st. 1)

Rejected in MH-1396. Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 96/19, 91/23).

* Čl. 7 st. 1: the books 'vode se u vidu knjige s tvrdim koricama'. St. 6: 'Knjige evidencija i obrasci utvrđeni ovim pravilnikom vode se i u elektronskom
  obliku, s tim da izgled, sadržaj i način vođenja, te tehničke karakteristike odgovaraju uslovima propisanim zakonom, kao i ovim pravilnikom.'
* Čl. 39 st. 1: 'Podaci iz knjiga evidencije mogu se voditi elektronski, pod uslovom da su osigurani odgovarajući tehnički uslovi i pretpostavke koje su u
  skladu s propisima za obavljanje kancelarijskog poslovanja.' St. 2: 'U slučaju elektronskog vođenja knjiga evidencije neophodno je osigurati zaštitu …'.
* Čl. 76 st. 2: 'Ukoliko organi i pravne osobe na koje se primjenjuje ovaj pravilnik vrše elektronsko kancelarijsko poslovanje, …'.

**Reading followed.** Čl. 7 st. 6 admits the electronic form beside the bound book of st. 1 and ties it to the conditions of 'ovim pravilnikom', which are
those of čl. 39. Čl. 39 st. 2 ('U slučaju') and čl. 76 st. 2 ('Ukoliko') speak of electronic keeping as something a body may or may not do; they would make
no sense if st. 6 obliged every body to it. Then st. 6 and čl. 39 say the same (`not_genuine`).

**Reading not followed.** St. 6 obliges every body to keep the books electronically too, whatever its means: a genuine conflict (`genuine_if_mandatory`).
-/

namespace BihLaw.Findings.Bih1911

open BihLaw

/-- A body or legal person that applies the rulebook (čl. 1). -/
structure Body where
  /-- 'osigurani odgovarajući tehnički uslovi i pretpostavke' -/
  conditionsSecured : Bool
  deriving DecidableEq, Repr

/-- How it keeps the record books. -/
structure Keeping where
  electronic : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

/-- Čl. 7 st. 6 as read here: the electronic form is admitted too, 's tim da' it meets the conditions of the law and of this rulebook. -/
def alsoElectronic : Norm Body Keeping :=
  { source := src "čl. 7 st. 6"
    scope := fun _ => True
    deontic := .permission fun b k => k.electronic = true → b.conditionsSecured = true }

/-- Čl. 39 st. 1, 'mogu se voditi elektronski': a body with the conditions may keep them so, and need not. -/
def option : Norm Body Keeping :=
  { source := src "čl. 39 st. 1"
    scope := fun b => b.conditionsSecured = true
    deontic := .permission fun _ _ => True }

/-- Čl. 39 st. 1, 'pod uslovom da su osigurani …': no electronic keeping without the conditions. -/
def limit : Norm Body Keeping :=
  { source := src "čl. 39 st. 1"
    scope := fun _ => True
    deontic := .duty fun b k => k.electronic = true → b.conditionsSecured = true }

/-- **BIH-1911 is no conflict**: what čl. 7 st. 6 admits is what čl. 39 st. 1 admits, under the same conditions. -/
theorem not_genuine : ¬ GenuineConflict alsoElectronic limit ∧ ¬ GenuineConflict alsoElectronic option :=
  ⟨fun ⟨_, ⟨_, _, _, ha, hn⟩, _⟩ => hn ha, fun ⟨_, ⟨_, _, h⟩, _⟩ => h⟩

/-- Čl. 7 st. 6 read as a duty of every body (not followed). -/
def mandatory : Norm Body Keeping :=
  { source := src "čl. 7 st. 6"
    scope := fun _ => True
    deontic := .duty fun _ k => k.electronic = true }

/-- What the other reading gives. Witness: a municipality without the technical conditions. -/
theorem genuine_if_mandatory : GenuineConflict mandatory limit :=
  ⟨⟨false⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      fun _ h => Bool.noConfusion (h.2 h.1)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1911

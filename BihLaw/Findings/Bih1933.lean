import BihLaw.Defeasible

/-!
# BIH-1933 (rejected): basic record books of office work in Zapadnohercegovački kanton: 'vode se i u elektronskom obliku' (FBiH Pravilnik o kancelarijskom poslovanju čl. 7 st. 6) and 'mogu se voditi i elektronički' (ŽZH Pravilnik o uredskom poslovanju čl. 22 st. 1)

Rejected in MH-1400. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

* Federal čl. 7 st. 6 (91/23): 'Knjige evidencija i obrasci utvrđeni ovim pravilnikom vode se i u elektronskom obliku, s tim da izgled, sadržaj i način vođenja, te
  tehničke karakteristike odgovaraju uslovima propisanim zakonom, kao i ovim pravilnikom.'
* Federal čl. 39 st. 1 (also 91/23): 'Podaci iz knjiga evidencije mogu se voditi elektronski, pod uslovom da su osigurani odgovarajući tehnički uslovi …'.
* Cantonal čl. 22 st. 1: 'Podaci iz osnovnih knjiga evidencije mogu se voditi i elektronički, pod uvjetom da su osigurani odgovarajući tehnički uvjeti …'.

**Reading followed**, that of BIH-1911 (MH-1396): čl. 7 st. 6 admits the electronic form beside the bound book of st. 1. The same rulebook says 'mogu' in čl. 39 st. 1
and treats electronic keeping as a thing a body may or may not do (čl. 39 st. 2 'U slučaju elektronskog vođenja', čl. 76 st. 2 'Ukoliko organi … vrše
elektronsko kancelarijsko poslovanje'). Then both rulebooks leave the choice to the body, on the same condition, and nothing collides (`not_genuine`).

**Reading not followed.** Čl. 7 st. 6 obliges every body to keep the books electronically too: the canton's choice to keep them on paper only would then be a genuine
conflict (`genuine_if_mandatory`).

Not examined here: whether one electronic book can follow the printed forms of both rulebooks ('da obrasci te elektroničke evidencije odgovaraju obrascima
predviđenim ovim pravilnikom'); that is a question of the forms, and the same on paper.
-/

namespace BihLaw.Findings.Bih1933

open BihLaw

/-- An administrative body in the canton that keeps the basic record books. -/
structure Body where
  /-- 'osigurani odgovarajući tehnički uslovi', 'tehnički uvjeti' -/
  conditionsSecured : Bool
  deriving DecidableEq, Repr

structure Keeping where
  /-- the books are kept in electronic form too -/
  electronic : Bool
  deriving DecidableEq, Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 7 st. 6 as read here, with čl. 39 st. 1: the electronic form is admitted where the conditions are met. -/
def fbihAdmits : Norm Body Keeping :=
  { source := fbih "čl. 7 st. 6"
    enacted := 20191228
    scope := fun _ => True
    deontic := .permission fun b k => k.electronic = true → b.conditionsSecured = true }

/-- Cantonal čl. 22 st. 1, 'mogu se voditi i elektronički': a body with the conditions may, and need not. -/
def cantonOption : Norm Body Keeping :=
  { source := canton "čl. 22 st. 1"
    enacted := 20210214
    scope := fun b => b.conditionsSecured = true
    deontic := .permission fun _ _ => True }

/-- Cantonal čl. 22 st. 1, 'pod uvjetom da su osigurani …': not without the conditions. -/
def cantonLimit : Norm Body Keeping :=
  { source := canton "čl. 22 st. 1"
    enacted := 20210214
    scope := fun _ => True
    deontic := .duty fun b k => k.electronic = true → b.conditionsSecured = true }

/-- **The rejection**: what the federal rule admits, the cantonal one admits on the same condition. -/
theorem not_genuine : ¬ GenuineConflict fbihAdmits cantonOption ∧ ¬ GenuineConflict fbihAdmits cantonLimit :=
  ⟨fun ⟨_, ⟨_, _, h⟩, _⟩ => h, fun ⟨_, ⟨_, _, _, ha, hn⟩, _⟩ => hn ha⟩

/-! ## The reading not taken -/

/-- Čl. 7 st. 6 as a duty of every body. -/
def fbihMandatory : Norm Body Keeping :=
  { fbihAdmits with deontic := .duty fun _ k => k.electronic = true }

/-- Witness: a municipality that has the technical means and keeps its registers on paper only. -/
theorem genuine_if_mandatory : GenuineConflict fbihMandatory cantonOption :=
  ⟨⟨true⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    ⟨false⟩, trivial, fun h => Bool.noConfusion h⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1933

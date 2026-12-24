import BihLaw.Findings.Bih1633

/-!
# BIH-1640 (rejected): barriers in existing buildings in Kanton 10: removed within two years of the law of 2016 (K10 Zakon o građenju čl. 10 st. 3) vs the federal decree's two years, to 4. 8. 2011 (FBiH Uredba 48/09 čl. 65 st. 1, čl. 60 st. 1)

Examined in MH-1210, after its twin BIH-1633 (MH-1209), whose module holds the federal norms (čl. 65 st. 1 and čl. 60 st. 1, quoted there).

**The cantonal law.** Zakon o građenju (Narodne novine Hercegbosanske županije 3/16), in force 17. 5. 2016 (published 9. 5. 2016; čl. 101, the
eighth day).
* čl. 10 st. 1: 'Građevine javne i poslovne namjene moraju se projektirati i graditi tako da se osobama smanjene pokretljivosti osigurava nesmetan
  pristup, kretanje, boravak i rad.'
* st. 3: 'U građevinama iz stavka 1. ovoga članka za koje je izdana građevinska dozvola, odnosno koje su izgrađene prije donošenja ovoga
  Zakona, arhitektonske barijere koje onemogućavaju pristup i kretanje osobama s poteškoćama u kretanju uklonit će se u roku od dvije godine od
  stupanja na snagu ovoga Zakona.'
* st. 4: 'Nalog za uklanjanje arhitektonskih barijera u smislu stavka (3) ovoga članka daje mjerodavni organ.' St. 5: the owner or the investor
  answers for the removal. St. 6: the Government prescribes the conditions and the manner of access, not the period.
* čl. 2 st. 1 tač. 19: 'Poslovni objekti su građevine namijenjene za obavljanje poslovnih djelatnosti …'; tač. 24: a building of public use
  serves, among others, 'pružanje usluga u trgovini, ugostiteljstvu i turizmu (zgrada trgovine, restorana, hotela, putničkih agencija, i si.)'.

**Why rejected: a period for performing a duty is an outer limit, not leave to wait.** St. 3 commands ('uklonit će se') and says nowhere that the
owner may keep the barrier until the last day, or that another act's earlier date is put off. Whoever meets čl. 65 st. 1 in time has met st. 3
too (`compatible`).

**What the outer limit adds.** The reason of the twins, blocks of flats, is missing here: st. 3 covers only the buildings of st. 1, public and
business ones. The clause still has work of its own, unlike the time limit of BIH-0632:
* the law's public and business buildings have no size limit; the decree lists its own (čl. 5 st. 2) and leaves out those below a size, such as
  a travel agency under 200 m2 ('putnička agencija površine od 200 m2 i više'). For these the cantonal period is the only one
  (`small_only_cantonal`);
* it makes the removal a duty under the canton's law, which its authority can order (st. 4).

`conflict_if_leave` records the reading not taken; on it the finding should be reopened.

Modelling choices. As in BIH-1633; the building carries in addition whether it is a public or business building in the sense of the cantonal
law, which is wider than the decree's list.
-/

namespace BihLaw.Findings.Bih1640

open BihLaw

/-- A building in Kanton 10 standing on 4. 8. 2009. -/
structure Site where
  /-- `publicOrBusiness` in it is the decree's list (čl. 5 st. 2). -/
  building : Bih1633.Building
  /-- 'javne i poslovne namjene' in the sense of the cantonal law (čl. 2 st. 1 tač. 19 and 24). -/
  lawPublicOrBusiness : Bool
  deriving DecidableEq, Repr

/-- A norm of the decree, read on sites. -/
def onSite (n : Norm Bih1633.Building Date) : Norm Site Date :=
  { source := n.source, enacted := n.enacted, scope := fun s => n.scope s.building
    deontic := .duty fun _ d => d ≤ Bih1633.decreeEnd }

/-- Čl. 65 st. 1 of the decree: `Bih1633.decree`. -/
def decree : Norm Site Date := onSite Bih1633.decree

/-- Čl. 60 st. 1 of the decree: `Bih1633.penal`. -/
def penal : Norm Site Date := onSite Bih1633.penal

def cantonalSource : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o građenju",
    gazette := "Narodne novine Hercegbosanske županije 3/16", article := "čl. 10 st. 3" }

/-- Two years from 17. 5. 2016. -/
def cantonalEnd : Date := ⟨2018, 5, 17⟩

/-- Čl. 10 st. 3 with st. 1 (quoted above). Conditions encoded: a public or business building of the cantonal law; the permit issued or the
building built before the law; a barrier. Compliant: removed by 17. 5. 2018. -/
def cantonal : Norm Site Date :=
  { source := cantonalSource
    enacted := 20160517
    scope := fun s => s.lawPublicOrBusiness = true ∧ s.building.beforeCantonalLaw = true ∧ s.building.barrier = true
    deontic := .duty fun _ d => d ≤ cantonalEnd }

/-- Every day that is in time under the decree is in time under the cantonal law. -/
theorem compatible (d : Date) (h : d ≤ Bih1633.decreeEnd) : d ≤ cantonalEnd :=
  Nat.le_trans h (by decide)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict cantonal decree :=
  Patterns.not_genuine_of_no_clash fun s => Bih1633.no_clash cantonalEnd Bih1633.decreeEnd s

theorem not_genuine_penal : ¬ GenuineConflict cantonal penal :=
  Patterns.not_genuine_of_no_clash fun s => Bih1633.no_clash cantonalEnd Bih1633.decreeEnd s

/-- A company's hotel on the decree's list, with steps at its only entrance. -/
def hotel : Site := { building := Bih1633.shop, lawPublicOrBusiness := true }

/-- All three norms govern it: the theorems above are not vacuous. -/
theorem all_govern : cantonal.applies hotel ∧ decree.applies hotel ∧ penal.applies hotel :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩⟩

/-- A travel agency of 100 m2 with a barrier. -/
def smallAgency : Site :=
  { building := { publicOrBusiness := false, flats := 0, beforeCantonalLaw := true, barrier := true, legalPerson := true }
    lawPublicOrBusiness := true }

/-- The cantonal period governs it and čl. 65 st. 1 does not: read as an outer limit, the clause still has work of its own. -/
theorem small_only_cantonal : cantonal.applies smallAgency ∧ ¬ decree.applies smallAgency :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩

/-- The reading not taken: the period as leave to keep the barrier up to its last day. -/
def asLeave : Norm Site Date :=
  { cantonal with deontic := .permission fun _ d => d ≤ cantonalEnd }

/-- On that reading a barrier removed on 1. 6. 2017 is in time under the one act and late under the other. -/
theorem conflict_if_leave : GenuineConflict asLeave decree :=
  ⟨hotel, ⟨Norm.applies_of_no_exceptions rfl all_govern.1.1, all_govern.2.1, ⟨2017, 6, 1⟩, by decide, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1640

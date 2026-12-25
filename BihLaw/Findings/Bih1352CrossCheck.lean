import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1352, cross-check (MH-1322)

Second formalization, written without reading `BihLaw.Findings.Bih1352` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1322 and the texts in `corpus/`.

**The texts.**

* USK čl. 79: "Odredba člana 42. ovog Zakona o prijemu državnog službenika u radni odnos na određeno vrijeme shodno se primjenjuje i na
  namještenike."
* USK čl. 42 st. 5: admission under st. 1 and 2 is by a public competition on the body's website and in one daily; "Prijava se podnosi u
  roku od osam dana od dana posljednje objave javnog konkursa."
* FBiH čl. 30 st. 7: "Postupak prijema namještenika u radni odnos na određeno vrijeme provodi se prema odredbama čl. od 23. do 26.
  ovog Zakona."
* FBiH čl. 23 st. 4: "Rok za javni oglas ne može biti kraći od 15 dana računajući od dana objavljivanja oglasa prema stavu
  2. ovog člana" (st. 2: in at least three dailies).

**Readings.**

* The canton's period is fixed by the law itself: applications are filed within eight days, so the last day is the eighth after the
  last publication. The federal period is a floor.
* The two count from different days when the advertisement does not appear everywhere at once. The federal floor is read in the
  way kindest to compliance, from the first publication: then a last publication seven or more days after the first
  could satisfy both (`razmak_no_clash`). The conflict is there whenever the publications lie closer together (`clash_of_razmak`),
  and always if the federal floor runs from the last of its three publications.

**Priority.** Two legal orders (canton and Federation), both laws; no clause of either yields to the other: USK čl. 84 st. 1 and
FBiH čl. 16 st. 1 speak of 'ovim Zakonom', and USK čl. 95 st. 1 (contrary regulations cease to apply) cannot reach a law of the
Federation. FBiH čl. 79 told the cantons to repeal their own laws on these employees; that does not settle a later cantonal law.
-/

namespace BihLaw.Findings.Bih1352CrossCheck

open BihLaw

/-- The canton's law. In force since 16. 8. 2017 (čl. 99; published 8. 8. 2017). -/
def usk (clan : String) : Source where
  jurisdiction := .canton "Unsko-sanski"
  rank := .law
  act := "Zakon o državnoj službi u Unsko-sanskom kantonu"
  gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25"
  article := clan

/-- The Federation's law. -/
def fbih (clan : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 49/05, 103/21"
  article := clan

/-- Where the employee works. -/
inductive Organ where
  /-- an administrative body or organization of Unsko-sanski kanton -/
  | kantonalnaUprava
  /-- an administrative body of a city or municipality of the canton (USK čl. 93, 'ako posebnim zakonom nije drugačije
  propisano'; FBiH čl. 1) -/
  | opcinskaUprava
  /-- another body: courts, prosecutors, services of the assemblies (USK čl. 93, FBiH čl. 73: 'ako posebnim zakonom nije
  drugačije' determined) -/
  | drugiOrgan
  deriving Repr, DecidableEq

/-- Bodies both laws govern of their own terms. USK čl. 1: "organima uprave i upravnim organizacijama Unsko-sanskog
kantona"; čl. 93 adds "gradskim i općinskim organima uprave". FBiH čl. 1: "organima državne uprave Federacije Bosne i
Hercegovine …, kantona, grada i općina". The bodies reached only by an extension clause that a special law may displace are left
out of both norms alike. -/
def Organ.uprava : Organ → Prop
  | .drugiOrgan => False
  | _ => True

/-- Why the employee is taken on for a fixed term. -/
inductive Osnov where
  /-- replacing an absent employee (USK čl. 42 st. 2, FBiH čl. 30 st. 6) -/
  | zamjenaOdsutnog
  /-- temporary work (USK čl. 42 st. 1 'privremenih poslova'; FBiH čl. 30 st. 1 'izvanrednih, ili privremenih, ili
  povremenih poslova') -/
  | privremeniPoslovi
  /-- work whose volume grew for a time (both), unforeseen or not (FBiH: 'privremeno i nepredviđeno') -/
  | povecanObim (nepredvidjen : Bool)
  /-- an urgent need (USK only: 'zbog potrebe hitnog i neodložnog vršenja određenih poslova') -/
  | hitnost
  deriving Repr, DecidableEq

/-- A public advertisement for fixed-term employment. Days are counted on one calendar. -/
structure Situation where
  organ : Organ
  odredjenoVrijeme : Bool
  osnov : Osnov
  mjeseci : Nat
  misljenjeSindikata : Bool
  upraznjenoMjestoZaTePoslove : Bool
  /-- the day the advertisement was first published -/
  prvaObjava : Nat
  /-- the day it was last published -/
  posljednjaObjava : Nat
  deriving Repr, DecidableEq

/-- USK čl. 42 st. 1 and 2, applied 'shodno' to employees (čl. 79): 'najduže do godinu dana' for the work of st. 1; for a
replacement until the absent person's return. -/
def Situation.uslovUsk (s : Situation) : Prop :=
  s.organ.uprava ∧ s.odredjenoVrijeme = true ∧ (s.osnov = .zamjenaOdsutnog ∨ s.mjeseci ≤ 12)

/-- FBiH čl. 30 st. 1 to 4 and 6: a replacement; or the work of st. 1, for two years at most, on the union's opinion (st. 3) and
with no vacant post for that work (st. 4). -/
def Situation.uslovFbih (s : Situation) : Prop :=
  s.organ.uprava ∧ s.odredjenoVrijeme = true ∧
    (s.osnov = .zamjenaOdsutnog ∨
      ((s.osnov = .privremeniPoslovi ∨ s.osnov = .povecanObim true) ∧ s.mjeseci ≤ 24 ∧
        s.misljenjeSindikata = true ∧ s.upraznjenoMjestoZaTePoslove = false))

/-- The conduct: the last day on which applications are received.

USK čl. 42 st. 5 with čl. 79: the eighth day after the last publication. -/
def rokUsk : Norm Situation Nat where
  source := usk "čl. 42 st. 5; čl. 79"
  enacted := 20170816
  scope s := s.uslovUsk ∧ s.prvaObjava ≤ s.posljednjaObjava
  deontic := .duty fun s dan => dan = s.posljednjaObjava + 8

/-- FBiH čl. 23 st. 4 with čl. 30 st. 7: not before the fifteenth day after publication. -/
def rokFbih : Norm Situation Nat where
  source := fbih "čl. 23 st. 4; čl. 30 st. 7"
  scope s := s.uslovFbih ∧ s.prvaObjava ≤ s.posljednjaObjava
  deontic := .duty fun s dan => s.prvaObjava + 15 ≤ dan

/-- Publications less than seven days apart leave no last day that honours both. -/
theorem clash_of_razmak (s : Situation) (h : s.posljednjaObjava < s.prvaObjava + 7) :
    Deontic.Clash rokUsk.deontic rokFbih.deontic s := by
  intro dan ⟨hu, hf⟩
  have hu' : dan = s.posljednjaObjava + 8 := hu
  have hf' : s.prvaObjava + 15 ≤ dan := hf
  omega

/-- Control: publications seven or more days apart can satisfy both on the kinder reading. -/
theorem razmak_no_clash (s : Situation) (h : s.prvaObjava + 7 ≤ s.posljednjaObjava) :
    ¬ Deontic.Clash rokUsk.deontic rokFbih.deontic s := by
  intro hc
  refine hc (s.posljednjaObjava + 8) ⟨rfl, ?_⟩
  show s.prvaObjava + 15 ≤ s.posljednjaObjava + 8
  omega

/-- A cantonal ministry advertises the replacement of an absent employee; the advertisement appears on its website and in the
dailies on one day. -/
def witness : Situation :=
  ⟨.kantonalnaUprava, true, .zamjenaOdsutnog, 6, true, false, 0, 0⟩

/-- In the witness applications close on day 8 under the canton's law and not before day 15 under the federal one. -/
theorem conflict : GenuineConflict rokUsk rokFbih :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨trivial, rfl, Or.inl rfl⟩, Nat.le_refl _⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨trivial, rfl, Or.inl rfl⟩, Nat.le_refl _⟩,
      clash_of_razmak witness (by decide)⟩,
    unsettled_of_order_ne (by decide) id id⟩

end BihLaw.Findings.Bih1352CrossCheck

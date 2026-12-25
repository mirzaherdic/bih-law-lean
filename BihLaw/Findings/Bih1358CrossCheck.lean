import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1358, cross-check (MH-1322)

Second formalization, written without reading `BihLaw.Findings.Bih1358` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1322 and the texts in `corpus/`.

**The texts.**

* USK čl. 42 st. 7: "Žalba protiv rješenja o prijemu u državnu službu na određeno vrijeme ne odgađa izvršenje rješenja"; čl. 79 applies
  čl. 42 'shodno' to employees.
* FBiH čl. 26 st. 1: a candidate who was not admitted may appeal against the notice or the decision within eight days; st. 2: "Žalba
  iz stava 1. ovog člana zadržava izvršenje rješenja o prijemu u radni odnos."
* FBiH čl. 30 st. 7: čl. 23 to 26 govern admission for a fixed term too; čl. 25 st. 3: the employee starts work once the decision is final.

**Readings.**

* 'Ne odgađa izvršenje' lets the head carry the decision out while the appeal is pending: the admitted candidate starts work.
  It is a permission; nothing in čl. 42 orders the head to do so.
* Inside the canton's law čl. 74 st. 4 (the appeal delays the decision) and čl. 77 st. 3 (work starts once the decision is final)
  say the opposite for employees in general, and čl. 77 st. 2 tač. d shows that čl. 77 knows fixed-term admissions. Čl. 79 with
  čl. 42 st. 7 is the special rule for the fixed term and is taken to prevail there; čl. 74 and 77 are for the open-ended admission.
  On the other reading čl. 42 st. 7 would have no effect for employees, though čl. 79 carries čl. 42 over without an exception.

**Priority.** Two legal orders (canton and Federation), both laws; no clause of either yields to the other: USK čl. 84 st. 1 and
FBiH čl. 16 st. 1 speak of 'ovim Zakonom', and USK čl. 95 st. 1 (contrary regulations cease to apply) cannot reach a law of the
Federation. FBiH čl. 79 told the cantons to repeal their own laws on these employees; that does not settle a later cantonal law.
-/

namespace BihLaw.Findings.Bih1358CrossCheck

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

/-- An admission decision and an appeal against it. -/
structure Situation where
  organ : Organ
  odredjenoVrijeme : Bool
  osnov : Osnov
  mjeseci : Nat
  misljenjeSindikata : Bool
  upraznjenoMjestoZaTePoslove : Bool
  /-- the appellant is a candidate who was not admitted (FBiH čl. 26 st. 1) -/
  zaliSeNeprimljeniKandidat : Bool
  /-- days from receipt of the decision or notice to the appeal -/
  danZalbe : Nat
  /-- the appeal is not yet decided -/
  zalbaUToku : Bool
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

/-- What the head does with the decision while the appeal is pending. -/
inductive Postupanje where
  | izvrsi
  | sacekaOdluku
  deriving Repr, DecidableEq

/-- USK čl. 42 st. 7 with čl. 79: the appeal does not delay the decision, so it may be carried out. The canton's own period
to appeal is eight days (čl. 28 st. 4, čl. 74 st. 4). -/
def izvrsenjeUsk : Norm Situation Postupanje where
  source := usk "čl. 42 st. 7; čl. 79"
  enacted := 20170816
  scope s := s.uslovUsk ∧ s.zalbaUToku = true ∧ s.danZalbe ≤ 8
  deontic := .permission fun _ c => c = .izvrsi ∨ c = .sacekaOdluku

/-- FBiH čl. 26 st. 2 with čl. 30 st. 7: the appeal of a candidate who was not admitted, filed within eight days, holds the decision
back. -/
def zadrzavanjeFbih : Norm Situation Postupanje where
  source := fbih "čl. 26 st. 2; čl. 30 st. 7"
  scope s := s.uslovFbih ∧ s.zalbaUToku = true ∧ s.zaliSeNeprimljeniKandidat = true ∧ s.danZalbe ≤ 8
  deontic := .duty fun _ c => c = .sacekaOdluku

/-- A cantonal ministry admits an employee to replace an absent one; a candidate who was not admitted appeals on the fifth day and
the appeal is pending. -/
def witness : Situation :=
  ⟨.kantonalnaUprava, true, .zamjenaOdsutnog, 6, true, false, true, 5, true⟩

/-- In the witness the canton lets the ministry put the admitted employee to work at once; the federal law forbids it until the appeal
is decided. -/
theorem conflict : GenuineConflict izvrsenjeUsk zadrzavanjeFbih :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨trivial, rfl, Or.inl rfl⟩, rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨trivial, rfl, Or.inl rfl⟩, rfl, rfl, by decide⟩,
      .izvrsi, Or.inl rfl, by simp⟩,
    unsettled_of_order_ne (by decide) id id⟩

end BihLaw.Findings.Bih1358CrossCheck

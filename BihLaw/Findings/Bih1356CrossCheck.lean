import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1356, cross-check (MH-1322)

Second formalization, written without reading `BihLaw.Findings.Bih1356` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1322 and the texts in `corpus/`.

**The texts.**

* USK čl. 62 st. 3: "Rješenje o suspenziji donosi rukovodilac organa državne službe i protiv istog državni službenik može izjaviti žalbu
  Odboru državne službe za žalbe u roku od tri dana od dana prijema rješenja." St. 1 lists the grounds (tač. a to e).
* USK čl. 84 st. 1: the provisions on 'suspenziju' "primjenjuju se i na namještenike …, ako ovim Zakonom nije drugačije propisano"; nothing
  in čl. 67 to 83 speaks of suspension.
* FBiH čl. 68 st. 1 and 2: suspension under čl. 65 and 66 is by a decision of the head; against it the employee may appeal "drugostepenoj
  komisiji u roku od osam dana od dana prijema rješenja."
* FBiH čl. 65 and 66: the grounds, all with criminal proceedings begun under čl. 64 st. 1 (on the facts of a disciplinary breach, čl. 53).

**Readings.**

* The federal grounds are narrower. A suspension for a disciplinary proceeding alone (USK čl. 62 st. 1 tač. e, or the second half
  of tač. a and b) has no federal counterpart and is outside the federal norm. The witness lies in grounds common to both.
* The laws differ in the body too: the Board for appeals of the Federation against the commission the canton's government appoints (FBiH
  čl. 62 st. 2). The conflict stands on the length alone (`conflict_rok`).

**Priority.** Two legal orders (canton and Federation), both laws; no clause of either yields to the other: USK čl. 84 st. 1 and
FBiH čl. 16 st. 1 speak of 'ovim Zakonom', and USK čl. 95 st. 1 (contrary regulations cease to apply) cannot reach a law of the
Federation. FBiH čl. 79 told the cantons to repeal their own laws on these employees; that does not settle a later cantonal law.
-/

namespace BihLaw.Findings.Bih1356CrossCheck

open BihLaw BihLaw.Patterns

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

/-- A suspended employee, with the facts the two lists of grounds ask about. -/
structure Situation where
  organ : Organ
  namjestenik : Bool
  /-- the head of the body decided the suspension by a 'rješenje' -/
  rjesenjeRukovodioca : Bool
  krivicniPostupak : Bool
  /-- on the same facts as a disciplinary breach (FBiH čl. 64 st. 1) -/
  isteCinjeniceKaoPovreda : Bool
  /-- the offence was committed in carrying out official duties -/
  uVrsenjuDuznosti : Bool
  /-- the offence has marks of corruption -/
  korupcija : Bool
  /-- prison of at least five years may be imposed -/
  zaprijecenoPetGodina : Bool
  /-- caught in such an offence (FBiH čl. 66 tač. 2) -/
  zatecen : Bool
  /-- evidence points to the offence (FBiH čl. 66 tač. 3) -/
  dokazi : Bool
  pritvor : Bool
  /-- prohibition measures that hinder the work (USK čl. 62 st. 1 tač. d) -/
  mjereZabrane : Bool
  /-- a proceeding for a serious breach that has the marks of an offence committed in official duties or of corruption (USK čl. 62
  st. 1 tač. a and b) -/
  postupakTeskaPovredaObiljezja : Bool
  /-- a disciplinary proceeding for a serious breach punishable by the end of employment, where staying at work could harm the
  service (USK čl. 62 st. 1 tač. e) -/
  postupakTeskaPovredaPrestanak : Bool
  deriving Repr, DecidableEq

/-- USK čl. 62 st. 1 tač. a to e. -/
def Situation.osnovUsk (s : Situation) : Prop :=
  (s.krivicniPostupak = true ∧ (s.uVrsenjuDuznosti = true ∨ s.korupcija = true ∨ s.zaprijecenoPetGodina = true)) ∨
    s.postupakTeskaPovredaObiljezja = true ∨ s.pritvor = true ∨ s.mjereZabrane = true ∨
    s.postupakTeskaPovredaPrestanak = true

/-- FBiH čl. 65 tač. 1 and 2 and čl. 66 tač. 1 to 3, under their common opening words. -/
def Situation.osnovFbih (s : Situation) : Prop :=
  s.krivicniPostupak = true ∧ s.isteCinjeniceKaoPovreda = true ∧
    (s.uVrsenjuDuznosti = true ∨ s.pritvor = true ∨ s.zaprijecenoPetGodina = true ∨ s.zatecen = true ∨ s.dokazi = true)

/-- The body that decides on the appeal. -/
inductive DrugiStepen where
  | odborZaZalbe
  | drugostepenaKomisija
  deriving Repr, DecidableEq

/-- The appeal allowed: how long, and to whom. -/
structure Zalba where
  rok : Qty .calendarDay
  tijelo : DrugiStepen
  deriving DecidableEq

/-- The conditions both rules share. -/
def Situation.suspendovan (s : Situation) : Prop :=
  s.organ.uprava ∧ s.namjestenik = true ∧ s.rjesenjeRukovodioca = true

/-- USK čl. 62 st. 3 with čl. 84 st. 1: three days, to the Board for appeals. -/
def zalbaUsk : Norm Situation Zalba where
  source := usk "čl. 62 st. 3; čl. 84 st. 1"
  enacted := 20170816
  scope s := s.suspendovan ∧ s.osnovUsk
  deontic := .duty fun _ z => z.rok = days 3 ∧ z.tijelo = .odborZaZalbe

/-- FBiH čl. 68 st. 2: eight days, to the second-instance commission. -/
def zalbaFbih : Norm Situation Zalba where
  source := fbih "čl. 68 st. 2"
  scope s := s.suspendovan ∧ s.osnovFbih
  deontic := .duty fun _ z => z.rok = days 8 ∧ z.tijelo = .drugostepenaKomisija

/-- Criminal proceedings are begun against an employee of a cantonal ministry for an offence in official duties, on facts that are
also a serious breach; the head suspends the employee. -/
def witness : Situation where
  organ := .kantonalnaUprava
  namjestenik := true
  rjesenjeRukovodioca := true
  krivicniPostupak := true
  isteCinjeniceKaoPovreda := true
  uVrsenjuDuznosti := true
  korupcija := false
  zaprijecenoPetGodina := false
  zatecen := false
  dokazi := false
  pritvor := false
  mjereZabrane := false
  postupakTeskaPovredaObiljezja := false
  postupakTeskaPovredaPrestanak := false

theorem usk_scope : zalbaUsk.scope witness :=
  ⟨⟨trivial, rfl, rfl⟩, Or.inl ⟨rfl, Or.inl rfl⟩⟩

theorem fbih_scope : zalbaFbih.scope witness :=
  ⟨⟨trivial, rfl, rfl⟩, rfl, rfl, Or.inl rfl⟩

/-- In the witness USK čl. 62 st. 1 tač. a and FBiH čl. 65 tač. 1 both ground the suspension, and the appeal against it has three
days under one law and eight under the other. -/
theorem conflict : GenuineConflict zalbaUsk zalbaFbih := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl usk_scope, Norm.applies_of_no_exceptions rfl fbih_scope, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro z ⟨hu, hf⟩
  exact absurd (hu.1.symm.trans hf.1) (by decide)

/-- The same with the bodies left out: the lengths alone collide. -/
theorem conflict_rok :
    GenuineConflict { zalbaUsk with deontic := .duty fun _ (z : Zalba) => z.rok = days 3 }
      { zalbaFbih with deontic := .duty fun _ (z : Zalba) => z.rok = days 8 } := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl usk_scope, Norm.applies_of_no_exceptions rfl fbih_scope, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro z ⟨hu, hf⟩
  exact absurd (Eq.trans (Eq.symm (show z.rok = days 3 from hu)) (show z.rok = days 8 from hf)) (by decide)

end BihLaw.Findings.Bih1356CrossCheck

import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1343, cross-check (MH-1322)

Second formalization, written without reading `BihLaw.Findings.Bih1343` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1322 and the texts in `corpus/`.

**The texts.**

* USK čl. 71: "Organ državne službe može na osnovu pisanog sporazuma sa drugim organom državne službe uz saglasnost namještenika ili
  na pisani zahtjev namještenika preuzeti namještenika sa istog ili sličnog radnog mjesta."
* USK čl. 73: "Ako se upražnjeno radno mjesto namještenika ne popuni na način utvrđen u članu 70. i 71. ovog Zakona radno
  mjesto se popunjava putem javnog oglasa …"
* USK čl. 6 st. 2: employment without a public advertisement only where the law expressly provides it; čl. 71 is such a case.
* FBiH čl. 21 st. 1: "Popuna upražnjenog radnog mjesta u organu državne službe prvo se vrši putem preuzimanja namještenika iz
  drugog organa državne službe o čemu se objavljuje interni oglas." St. 2: every employee of the bodies in the Federation may
  apply; st. 3: at least 10 days.
* FBiH čl. 23 st. 1: "Ako se upražnjeno radno mjesto namještenika ne može popuniti putem internog oglasa onda se popuna tog
  radnog mjesta vrši putem javnog oglašavanja."
* FBiH čl. 74 st. 1 tač. 5: a fine for the head who fills the post "preuzimanjem namještenika iz drugog organa državne
  službe bez objavljivanja internog oglasa (član 21.)".

**Readings.**

* The canton's law has no internal advertisement, so čl. 71 allows the take-over with none. Tač. 5 shows that the federal
  advertisement is a condition of the take-over, not a formality beside it.
* Federal cases without the advertisement: a surplus employee is moved to another body (čl. 39 st. 3 tač. 2); an external transfer
  (čl. 27) under čl. 35a of the FBiH Zakon o državnoj službi, on a transfer of powers to Bosnia and Herzegovina. Both are exceptions
  below. A transfer inside the body (čl. 19, USK čl. 70) is no take-over from another body.

**Priority.** Two legal orders (canton and Federation), both laws; no clause of either yields to the other: USK čl. 84 st. 1 and
FBiH čl. 16 st. 1 speak of 'ovim Zakonom', and USK čl. 95 st. 1 (contrary regulations cease to apply) cannot reach a law of the
Federation. FBiH čl. 79 told the cantons to repeal their own laws on these employees; that does not settle a later cantonal law.
-/

namespace BihLaw.Findings.Bih1343CrossCheck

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

/-- A vacant post of an employee is to be filled. -/
structure Situation where
  organ : Organ
  /-- 'upražnjeno radno mjesto namještenika' -/
  upraznjeno : Bool
  /-- it was not filled by a transfer inside the body (USK čl. 70, FBiH čl. 19) -/
  bezInternogPremjestaja : Bool
  /-- 'na osnovu pisanog sporazuma sa drugim organom državne službe' -/
  pisaniSporazum : Bool
  /-- 'uz saglasnost namještenika' -/
  saglasnost : Bool
  /-- 'na pisani zahtjev namještenika' -/
  pisaniZahtjev : Bool
  /-- 'sa istog ili sličnog radnog mjesta' -/
  istoIliSlicno : Bool
  /-- the employee was declared surplus (FBiH čl. 39) -/
  prekobrojan : Bool
  /-- a transfer of powers under čl. 35a of the FBiH Zakon o državnoj službi -/
  prijenosNadleznosti : Bool
  deriving Repr, DecidableEq

/-- A way to fill the post, and whether an internal advertisement went before it. -/
inductive Popuna where
  | preuzimanje (interniOglas : Bool)
  | javniOglas (interniOglasBezUspjeha : Bool)
  deriving Repr, DecidableEq

/-- USK čl. 71: the body may take the employee over on a written agreement with the other body and the employee's consent, or on
the employee's written request. No advertisement is asked for. -/
def preuzimanjeUsk : Norm Situation Popuna where
  source := usk "čl. 71"
  enacted := 20170816
  scope s := s.organ.uprava ∧ s.upraznjeno = true ∧ s.istoIliSlicno = true ∧
    ((s.pisaniSporazum = true ∧ s.saglasnost = true) ∨ s.pisaniZahtjev = true)
  deontic := .permission fun _ c => ∃ o, c = .preuzimanje o

/-- USK čl. 73: a post not filled under čl. 70 and 71 is filled by a public advertisement, with no internal one before it. Read as
leave to go to the public advertisement at once. -/
def javniOglasUsk : Norm Situation Popuna where
  source := usk "čl. 73"
  enacted := 20170816
  scope s := s.organ.uprava ∧ s.upraznjeno = true ∧ s.bezInternogPremjestaja = true
  deontic := .permission fun _ c => ∃ o, c = .javniOglas o

/-- FBiH čl. 21 st. 1 (with čl. 23 st. 1 and čl. 74 st. 1 tač. 5): first the take-over from another body, on an internal
advertisement; a public advertisement only when the internal one did not fill the post. -/
def interniOglasFbih : Norm Situation Popuna where
  source := fbih "čl. 21 st. 1"
  scope s := s.organ.uprava ∧ s.upraznjeno = true ∧ s.bezInternogPremjestaja = true
  exceptions :=
    [ { source := fbih "čl. 39 st. 3 tač. 2", holds := fun s => s.prekobrojan = true },
      { source := fbih "čl. 27", holds := fun s => s.prijenosNadleznosti = true } ]
  deontic := .duty fun _ c => c = .preuzimanje true ∨ c = .javniOglas true

/-- A post in a cantonal ministry is vacant and nobody inside can be moved to it; another cantonal body agrees in writing to
give up its employee, who does the same work and consents. Nobody is surplus and no powers are transferred. -/
def witness : Situation :=
  ⟨.kantonalnaUprava, true, true, true, true, false, true, false, false⟩

theorem fbih_applies : interniOglasFbih.applies witness := by
  refine ⟨⟨trivial, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [interniOglasFbih, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> (intro h; cases h)

/-- In the witness the canton lets the ministry take the employee over with no advertisement (čl. 71). The federal law requires the
internal one first (čl. 21 st. 1) and fines the head who leaves it out (čl. 74 st. 1 tač. 5). -/
theorem conflict : GenuineConflict preuzimanjeUsk interniOglasFbih :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨trivial, rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩, fbih_applies,
      .preuzimanje false, ⟨false, rfl⟩, by simp⟩,
    unsettled_of_order_ne (by decide) id id⟩

/-- The second half of the claim: a public advertisement at once (USK čl. 73), with no internal one before it. -/
theorem conflict_javni_oglas : GenuineConflict javniOglasUsk interniOglasFbih :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨trivial, rfl, rfl⟩, fbih_applies,
      .javniOglas false, ⟨false, rfl⟩, by simp⟩,
    unsettled_of_order_ne (by decide) id id⟩

/-- Control: for a surplus employee the federal law asks for no advertisement, and nothing collides. -/
theorem prekobrojan_no_conflict (s : Situation) (h : s.prekobrojan = true) :
    ¬ GenuineConflictAt preuzimanjeUsk interniOglasFbih s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_cons_self _ _, h⟩)

end BihLaw.Findings.Bih1343CrossCheck

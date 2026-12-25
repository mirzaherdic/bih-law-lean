import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1456, cross-check (MH-1351)

Second formalization, written without reading `BihLaw.Findings.Bih1456` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1351 and the texts in `corpus/`.

**The texts.**

* ZZH čl. 128 st. 1: "Protiv rješenja Županijske upravne inspekcije donesenog na temelju stavka 1. članka 114. ovoga Zakona, rukovoditelj
  tijela uprave, odnosno upravne organizacije, kao i gradonačelnik i općinski načelnik i pravna osoba s javnim ovlastima, mogu … izjaviti
  žalbu ministru pravosuđa i uprave Županije." No distinction by the law applied; čl. 124 st. 1 and 126 st. 1 tač. 5 give that inspection
  the general administrative procedure, a federal law.
* FBiH čl. 144 st. 2: the cantonal administrative inspection 'postupa u skladu sa odredbama čl. od 117. do 143.'; čl. 126 st. 2 tač. 2:
  "ako je rješenje donio kantonalni inspektor, a odnosi se na primjenu federalnog zakona žalba se izjavljuje nadležnom federalnom
  inspektoru, a ako se rješenje odnosi na primjenu kantonalnog zakona … kantonalnom ministru čiji je inspektor donio rješenje".
* ZUP čl. 224 st. 4: appeals against first-instance decisions of cantonal administrative bodies 'donesenih na osnovu federalnih zakona i
  drugih federalnih propisa' are decided by the competent federal administrative body.

**Readings.**

* FBiH čl. 144 st. 1 tač. 1 and 3: over matters of federal law the cantonal inspection inspects city and municipal bodies and legal
  persons with powers entrusted by a cantonal law, not cantonal bodies (tač. 2). Its order over a federal law is lawful only there; the
  federal norm is limited to that.
* Čl. 117: 'ali samo u pitanjima koja zakonom o organiziranju tih inspekcija nisu drugačije uređena' stands after 'inspekcije organizirane
  u okviru posebnih uprava za inspekcije' and answers čl. 18 st. 2 ('koje su posebnim zakonom organizirane u okviru posebnih uprava'). The
  administrative inspection is in the Ministry of Justice and Administration (ZZH čl. 124 st. 1), so the reservation does not reach it. If
  it did (the ZZH law itself organises this inspection), čl. 126 would give way, but ZUP čl. 224 st. 4 has no such reservation, and by ZUP
  čl. 2 only a federal law may depart from it: `conflict_zup` stands on it alone.
* Čl. 141 (appeal to the Federal Minister of Justice) is among čl. 117 to 143, but speaks of orders of the federal administrative
  inspector. Čl. 126 st. 2 tač. 2 names the cantonal inspector and is the one that fits. Read for the cantonal inspection with the
  necessary changes, čl. 141 could name the cantonal minister; čl. 144 does not say 'analogno', as čl. 135 and 136 do.
* The appeal is a right; where it is used, its addressee is fixed. The conduct is the body the appeal goes to and that decides it.
-/

namespace BihLaw.Findings.Bih1456CrossCheck

open BihLaw

/-- Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine. -/
def fbih (clan : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/05", article := clan }

/-- Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj, the text with 6/20 applied. -/
def zzh (clan : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 9/06, 6/20", article := clan }

/-- Zakon o upravnom postupku. -/
def zup (clan : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := clan }

/-- The law whose application the order concerns. -/
inductive Primijenjeni where
  | federalni
  | kantonalni
  deriving Repr, DecidableEq

/-- Where the inspection was made. -/
inductive Nadzirani where
  | kantonalnoTijelo
  | gradskoIliOpcinskoTijelo
  /-- a legal person whose public powers a cantonal law entrusted -/
  | pravnaOsobaKantonalniZakon
  /-- a legal person whose public powers a federal law entrusted -/
  | pravnaOsobaFederalniZakon
  deriving Repr, DecidableEq

/-- An appeal of the inspected body or legal person against an order made after an inspection. -/
structure Situation where
  /-- the order is of the ZZH administrative inspection (ZZH čl. 124, 125) -/
  zupanijskaUpravnaInspekcija : Bool
  /-- it orders measures of FBiH čl. 126 st. 1 / ZZH čl. 114 st. 1, at first instance -/
  rjesenjeOMjerama : Bool
  primijenjeni : Primijenjeni
  nadzirani : Nadzirani
  /-- the inspection is in a special inspection administration whose law regulates the appeal (FBiH čl. 117, 18 st. 2) -/
  posebnaUpravaDrugacije : Bool
  deriving Repr, DecidableEq

/-- Who receives and decides the appeal. -/
inductive Organ where
  | kantonalniMinistarPravosudjaIUprave
  | nadlezniFederalniInspektor
  | drugiFederalniOrgan
  | drugi
  deriving Repr, DecidableEq

/-- The federal inspector acts within a federal administrative body (FBiH čl. 137, 138). -/
def Organ.Federalni (o : Organ) : Prop := o = .nadlezniFederalniInspektor ∨ o = .drugiFederalniOrgan

/-- FBiH čl. 144 st. 1 tač. 1, 3: whom the cantonal administrative inspection inspects over matters of federal law. -/
def podFederalnimPitanjima (n : Nadzirani) : Prop := n = .gradskoIliOpcinskoTijelo ∨ n = .pravnaOsobaKantonalniZakon

/-- ZZH čl. 128 st. 1 with čl. 114 st. 1, 124 st. 1: any order on measures of the ZZH administrative inspection, whatever the law it
applies; the appeal goes to the cantonal minister. As written by 6/20, in force since 19. 3. 2020. -/
def zupanijska : Norm Situation Organ where
  source := zzh "čl. 128 st. 1"
  enacted := 20200319
  scope s := s.zupanijskaUpravnaInspekcija = true ∧ s.rjesenjeOMjerama = true
  deontic := .duty fun _ o => o = .kantonalniMinistarPravosudjaIUprave

/-- FBiH čl. 126 st. 2 tač. 2 (first case) with čl. 144 st. 1, 2 and 117: an order on measures of the cantonal administrative inspection
over the application of a federal law, where čl. 144 lets it inspect that; the appeal goes to the competent federal inspector. In force
since 28. 6. 2005. -/
def federalna : Norm Situation Organ where
  source := fbih "čl. 126 st. 2 tač. 2"
  enacted := 20050628
  scope s := s.zupanijskaUpravnaInspekcija = true ∧ s.rjesenjeOMjerama = true ∧ s.primijenjeni = .federalni ∧
    podFederalnimPitanjima s.nadzirani
  exceptions := [{ source := fbih "čl. 117", holds := fun s => s.posebnaUpravaDrugacije = true }]
  deontic := .duty fun _ o => o = .nadlezniFederalniInspektor

/-- ZUP čl. 224 st. 4: a first-instance decision of a cantonal administrative body on the basis of a federal law; a federal administrative
body decides the appeal. -/
def upravniPostupak : Norm Situation Organ where
  source := zup "čl. 224 st. 4"
  scope s := s.zupanijskaUpravnaInspekcija = true ∧ s.rjesenjeOMjerama = true ∧ s.primijenjeni = .federalni ∧
    podFederalnimPitanjima s.nadzirani
  deontic := .duty fun _ o => o.Federalni

/-- The cantonal administrative inspector orders a municipal body to put right how it applied the Zakon o upravnom postupku; the municipal
mayor appeals. -/
def svjedok : Situation := ⟨true, true, .federalni, .gradskoIliOpcinskoTijelo, false⟩

/-- In the witness the cantonal law sends the appeal to the cantonal minister, the federal law to the competent federal inspector. Two
legal orders; neither clause gives way to the other law. -/
theorem conflict : GenuineConflict zupanijska federalna := by
  refine ⟨svjedok, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨rfl, rfl, rfl, Or.inl rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    cases List.mem_singleton.1 he
    intro (hx : svjedok.posebnaUpravaDrugacije = true)
    exact absurd hx (by decide)
  · intro o ho
    exact absurd (ho.1.symm.trans ho.2) (by decide)

/-- The same against ZUP čl. 224 st. 4 alone, whatever čl. 117 of the organisation law reserves. -/
theorem conflict_zup : GenuineConflict zupanijska upravniPostupak := by
  refine ⟨svjedok, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro o ho
  have h1 : o = .kantonalniMinistarPravosudjaIUprave := ho.1
  have h2 : o.Federalni := ho.2
  subst h1
  cases h2 with
  | inl h => exact absurd h (by decide)
  | inr h => exact absurd h (by decide)

/-- Control: the competent federal inspector keeps both federal rules together. -/
theorem federalne_saglasne : ∃ o : Organ, o = .nadlezniFederalniInspektor ∧ o.Federalni := ⟨_, rfl, Or.inl rfl⟩

/-- Control: over a cantonal law neither federal norm governs, and nothing collides. -/
theorem kantonalni_zakon {s : Situation} (h : s.primijenjeni = .kantonalni) :
    ¬ Collide zupanijska federalna s ∧ ¬ Collide zupanijska upravniPostupak s :=
  ⟨fun hc => absurd (h.symm.trans hc.2.1.1.2.2.1) (by decide), fun hc => absurd (h.symm.trans hc.2.1.1.2.2.1) (by decide)⟩

end BihLaw.Findings.Bih1456CrossCheck

import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1453, cross-check (MH-1351)

Second formalization, written without reading `BihLaw.Findings.Bih1453` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1351 and the texts in `corpus/`.

**The texts.**

* FBiH čl. 120 st. 1, 2: "Inspektor ima iskaznicu, …"; "Federalni ministar pravde propisuje oblik i sadržaj iskaznice, a iskaznicu
  inspektoru izdaje rukovodilac organa uprave u čijoj je nadležnosti pojedina inspekcija."
* ZZH čl. 108 st. 1, 2: the same card; "Ministar pravosuđa i uprave Županije propisuje oblik i sadržaj iskaznice, …".
* FBiH čl. 117: čl. 118 to 134 apply to the inspections organised in 'organi uprave' (by čl. 2 st. 1 those of the Federation, the
  cantons, the cities and the municipalities) and in special inspection administrations, 'ali samo u pitanjima koja zakonom o
  organiziranju tih inspekcija nisu drugačije uređena'. ZZH čl. 105 says the same of its čl. 106 to 123.
* FBiH čl. 154: the canton must align its rules on administration with the federal law within three months.

**Readings.**

* The card is one, and each law gives its form and content to one named minister. The conduct is who prescribes them for the inspector's
  card. If 'propisuje' did not exclude another minister, both could prescribe and nothing would collide (`bez_iskljucivosti`); but a
  provision that names the body competent for a thing excludes the others, and st. 2 parts prescribing (one minister) from issuing (each
  head of a body), which only makes sense for one form for all.
* 'Zakon o organiziranju tih inspekcija' is read widely: any law on organising the inspection, also inside a ministry, that regulates the
  card. (With čl. 18 st. 2, 'posebnim zakonom organizirane u okviru posebnih uprava', it may mean only the special administrations; the
  wide reading favours no conflict.) So the inspectors of the cantonal inspection administration (Zakon o inspekcijama ŽZH 4/09, 12/25,
  čl. 49 st. 2) and the education inspectors (Zakon o prosvjetnoj inspekciji 7/14, čl. 5 st. 1), whose laws regulate the card, are out.
  The general ZZH law is not such a law for the witness's inspection: it organises none but the administrative inspection (čl. 124).
-/

namespace BihLaw.Findings.Bih1453CrossCheck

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

/-- The level of the body the inspection belongs to. -/
inductive Razina where
  | federalna
  | kantonalna
  | gradskaIliOpcinska
  deriving Repr, DecidableEq

/-- An inspection for whose inspector a card is made. -/
structure Situation where
  /-- the inspection is organised in a body, or a special administration, of this level (FBiH čl. 2, 117; ZZH čl. 2, 105) -/
  razina : Razina
  /-- the body is in Županija Zapadnohercegovačka -/
  uZapadnohercegovackoj : Bool
  /-- the official is an inspector, not one authorised for single tasks (FBiH čl. 118 st. 4, ZZH čl. 106 st. 4) -/
  inspektor : Bool
  /-- a law on organising that inspection regulates the card's form and content (FBiH čl. 117, ZZH čl. 105) -/
  posebanZakonUredjuje : Bool
  deriving Repr, DecidableEq

/-- Whose regulation sets the form and content of the card. -/
inductive Propisivac where
  | federalniMinistarPravde
  | kantonalniMinistarPravosudjaIUprave
  | drugi
  deriving Repr, DecidableEq

/-- 'ali samo u pitanjima koja zakonom o organiziranju tih inspekcija nisu drugačije uređena'. -/
def posebanZakon (src : Source) : Exception Situation where
  source := src
  holds s := s.posebanZakonUredjuje = true

/-- FBiH čl. 120 st. 2 with čl. 117 and 2: any inspector of an administrative body in the Federation; the Federal Minister of Justice
prescribes the card. In force since 28. 6. 2005. -/
def federalna : Norm Situation Propisivac where
  source := fbih "čl. 120 st. 2"
  enacted := 20050628
  scope s := s.inspektor = true
  exceptions := [posebanZakon (fbih "čl. 117")]
  deontic := .duty fun _ p => p = .federalniMinistarPravde

/-- ZZH čl. 108 st. 2 with čl. 105 and 2: an inspector of a cantonal, city or municipal body in ZZH; the cantonal minister prescribes
the card. In force since 7. 10. 2006. -/
def kantonalna : Norm Situation Propisivac where
  source := zzh "čl. 108 st. 2"
  enacted := 20061007
  scope s := s.inspektor = true ∧ s.uZapadnohercegovackoj = true ∧ s.razina ≠ .federalna
  exceptions := [posebanZakon (zzh "čl. 105")]
  deontic := .duty fun _ p => p = .kantonalniMinistarPravosudjaIUprave

/-- Without a special law on the point, both norms' exceptions are out. -/
theorem applies_of {n : Norm Situation Propisivac} {s : Situation} {src : Source} (hn : n.exceptions = [posebanZakon src])
    (h : n.scope s) (hz : s.posebanZakonUredjuje = false) : n.applies s := by
  refine ⟨h, fun e he => ?_⟩
  rw [hn] at he
  cases List.mem_singleton.1 he
  intro hx
  exact absurd (hz.symm.trans hx) (by decide)

/-- The norms collide for every inspector of a cantonal, city or municipal body of the canton whose card no special law regulates. -/
theorem collide_all {s : Situation} (h : kantonalna.scope s) (hz : s.posebanZakonUredjuje = false) :
    Collide federalna kantonalna s := by
  refine ⟨applies_of rfl h.1 hz, applies_of rfl h hz, fun p hp => ?_⟩
  exact absurd (hp.1.symm.trans hp.2) (by decide)

/-- An inspector for the registers of births, marriages and deaths in the canton's Ministry of the Interior. (The federal rulebook on that
inspection, 63/12, 101/13, 1/21, čl. 4 st. 2, has the cantonal inspectors' cards made after the federal card rulebook, 15/08.) -/
def svjedok : Situation := ⟨.kantonalna, true, true, false⟩

/-- For the witness's card the federal law names the Federal Minister of Justice, the cantonal law the cantonal minister of justice and
administration. Two legal orders, and neither clause gives way to the other law. -/
theorem conflict : GenuineConflict federalna kantonalna :=
  ⟨svjedok, collide_all ⟨rfl, rfl, by decide⟩ rfl, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where a law on organising the inspection regulates the card, nothing collides. -/
theorem poseban_zakon {s : Situation} (h : s.posebanZakonUredjuje = true) : ¬ Collide federalna kantonalna s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Control: if each clause only empowered its minister beside others (the conduct being the set of ministers who prescribe), both could be
kept. The finding rests on the clauses naming the one who prescribes. -/
theorem bez_iskljucivosti : ∃ propisuju : Propisivac → Prop,
    propisuju .federalniMinistarPravde ∧ propisuju .kantonalniMinistarPravosudjaIUprave :=
  ⟨fun _ => True, trivial, trivial⟩

end BihLaw.Findings.Bih1453CrossCheck

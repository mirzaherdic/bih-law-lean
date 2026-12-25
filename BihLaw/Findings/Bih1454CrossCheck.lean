import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1454, cross-check (MH-1351)

Second formalization, written without reading `BihLaw.Findings.Bih1454` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1351 and the texts in `corpus/`.

**The texts.**

* FBiH čl. 131 st. 1, 2: "O svim izvršenim inspekcijskim pregledima i preduzetim upravnim mjerama iz čl. 125. i 130. ovog Zakona
  inspektor je dužan voditi evidenciju."; "Federalni ministri, svaki u oblasti iz svoje nadležnosti, propisuju sadržaj i način vođenja
  evidencije iz stava 1. ovog člana."
* ZZH čl. 119 st. 1, 2: the same record of the same inspections and measures (čl. 113, 118); "Županijski ministri, svaki u oblasti iz
  svoje nadležnosti, propisuju sadržaj i način vođenja evidencije iz stavka 1. ovoga članka."
* FBiH čl. 117: čl. 118 to 134 apply to the inspections organised in 'organi uprave' (by čl. 2 st. 1 those of the Federation, the
  cantons, the cities and the municipalities) and in special inspection administrations, 'ali samo u pitanjima koja zakonom o
  organiziranju tih inspekcija nisu drugačije uređena'. ZZH čl. 105 says the same of its čl. 106 to 123.
* FBiH čl. 154: the canton must align its rules on administration with the federal law within three months.

**Readings.**

* The record is one, kept by the inspector, and each law gives its content and manner of keeping to one minister, the one competent in the
  field. The conduct is who prescribes them. If the clauses only empowered their ministers beside others, both could be kept
  (`bez_iskljucivosti`); a provision that names the competent body excludes the others.
* 'Svaki u oblasti iz svoje nadležnosti': the field must be one of a federal minister (for the federal norm) and of a cantonal minister
  (for the cantonal one). The federal clause does not limit itself to inspections over federal laws, nor to federal inspectors.
* 'Zakon o organiziranju tih inspekcija' is read widely, as any law on organising the inspection that regulates its record; that favours
  no conflict. So the cantonal inspection administration (Zakon o inspekcijama ŽZH 4/09, 12/25, čl. 30 st. 3) and the education
  inspection (Zakon o prosvjetnoj inspekciji 7/14, čl. 6 st. 2) are out.
-/

namespace BihLaw.Findings.Bih1454CrossCheck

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

/-- An inspector's record of the inspections made and measures taken. -/
structure Situation where
  /-- the inspection is organised in a body, or a special administration, of this level (FBiH čl. 2, 117; ZZH čl. 2, 105) -/
  razina : Razina
  /-- the body is in Županija Zapadnohercegovačka -/
  uZapadnohercegovackoj : Bool
  /-- the record is of inspections and measures of st. 1 -/
  evidencijaIzStava1 : Bool
  /-- the field is within a federal minister's competence -/
  oblastFederalnogMinistra : Bool
  /-- the field is within a cantonal minister's competence -/
  oblastKantonalnogMinistra : Bool
  /-- a law on organising that inspection regulates the record (FBiH čl. 117, ZZH čl. 105) -/
  posebanZakonUredjuje : Bool
  deriving Repr, DecidableEq

/-- Whose regulation sets the record's content and manner of keeping. -/
inductive Propisivac where
  | nadlezniFederalniMinistar
  | nadlezniKantonalniMinistar
  | drugi
  deriving Repr, DecidableEq

/-- 'ali samo u pitanjima koja zakonom o organiziranju tih inspekcija nisu drugačije uređena'. -/
def posebanZakon (src : Source) : Exception Situation where
  source := src
  holds s := s.posebanZakonUredjuje = true

/-- FBiH čl. 131 st. 2 with st. 1, čl. 117 and 2: the record of any inspector of an administrative body in the Federation, in a federal
minister's field; that minister prescribes it. In force since 28. 6. 2005. -/
def federalna : Norm Situation Propisivac where
  source := fbih "čl. 131 st. 2"
  enacted := 20050628
  scope s := s.evidencijaIzStava1 = true ∧ s.oblastFederalnogMinistra = true
  exceptions := [posebanZakon (fbih "čl. 117")]
  deontic := .duty fun _ p => p = .nadlezniFederalniMinistar

/-- ZZH čl. 119 st. 2 with st. 1, čl. 105 and 2: the record of an inspector of a cantonal, city or municipal body in ZZH, in a cantonal
minister's field; that minister prescribes it. In force since 7. 10. 2006. -/
def kantonalna : Norm Situation Propisivac where
  source := zzh "čl. 119 st. 2"
  enacted := 20061007
  scope s := s.evidencijaIzStava1 = true ∧ s.oblastKantonalnogMinistra = true ∧ s.uZapadnohercegovackoj = true ∧ s.razina ≠ .federalna
  exceptions := [posebanZakon (zzh "čl. 105")]
  deontic := .duty fun _ p => p = .nadlezniKantonalniMinistar

/-- Without a special law on the point, both norms' exceptions are out. -/
theorem applies_of {n : Norm Situation Propisivac} {s : Situation} {src : Source} (hn : n.exceptions = [posebanZakon src])
    (h : n.scope s) (hz : s.posebanZakonUredjuje = false) : n.applies s := by
  refine ⟨h, fun e he => ?_⟩
  rw [hn] at he
  cases List.mem_singleton.1 he
  intro hx
  exact absurd (hz.symm.trans hx) (by decide)

/-- The norms collide for every such record in a field of both a federal and a cantonal minister that no special law regulates. -/
theorem collide_all {s : Situation} (hf : federalna.scope s) (hk : kantonalna.scope s) (hz : s.posebanZakonUredjuje = false) :
    Collide federalna kantonalna s := by
  refine ⟨applies_of rfl hf hz, applies_of rfl hk hz, fun p hp => ?_⟩
  exact absurd (hp.1.symm.trans hp.2) (by decide)

/-- The record of an inspector for the registers of births, marriages and deaths in the canton's Ministry of the Interior. (The Federal
Minister of the Interior has prescribed its book also for the cantonal inspectors: rulebook 63/12, 101/13, 1/21, čl. 23.) -/
def svjedok : Situation := ⟨.kantonalna, true, true, true, true, false⟩

/-- For the witness's record the federal law names the Federal Minister of the Interior, the cantonal law the cantonal one. Two legal
orders, and neither clause gives way to the other law. -/
theorem conflict : GenuineConflict federalna kantonalna :=
  ⟨svjedok, collide_all ⟨rfl, rfl⟩ ⟨rfl, rfl, rfl, by decide⟩ rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where a law on organising the inspection regulates the record, nothing collides. -/
theorem poseban_zakon {s : Situation} (h : s.posebanZakonUredjuje = true) : ¬ Collide federalna kantonalna s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Control: if each clause only empowered its minister beside others (the conduct being the set of ministers who prescribe), both could be
kept. The finding rests on the clauses naming the one who prescribes. -/
theorem bez_iskljucivosti : ∃ propisuju : Propisivac → Prop,
    propisuju .nadlezniFederalniMinistar ∧ propisuju .nadlezniKantonalniMinistar :=
  ⟨fun _ => True, trivial, trivial⟩

end BihLaw.Findings.Bih1454CrossCheck

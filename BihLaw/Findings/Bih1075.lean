import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1075: secondary schools to unite their management and administration "Danom stupanja na snagu ovoga zakona", a day more than three years before the duty was written

Formalized in MH-921. Twin of BIH-1067 (primary school law čl. 4a st. 1), on the same reading.

Srednjobosanski kanton, Zakon o srednjoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04; 17/04 applied in
`corpus/`, no official consolidated text; the amending law 15/12 is missing), čl. 9a st. 1, inserted by 17/04 čl. 4 ("Iza
člana 9. dodaje se novi član 9a. koji glasi:"): "Danom stupanja na snagu ovoga zakona, ujedinit će se rukovodstvo i uprava u
svim školama koje koriste istu školsku zgradu, i u područnim školama u kojima rukovodstvo i uprava nisu jedinstveni s matičnom
školom, ili gdje se nastava izvodi prema više nastavnih planova i programa."

**The reading.** Inside the act, "ovaj zakon" is the Zakon o srednjoj školi, whose entry into force čl. 127 fixes: "Ovaj zakon
stupa na snagu osmoga dana od dana objavljivanja u "Službenim novinama Srednjobosanskog kantona"." Issue 11/01 is of 24 August
2001, so that day is 1 September 2001 (`Reading.act`). The duty entered the act with 17/04, published on 30 December 2004 and
in force the next day (its čl. 21). 17/04 confirms the amending law the High Representative enacted by the Decision of
7 July 2004, in force since 4 August 2004 (čl. 21 again); even counted from that Decision the duty came almost three years
after the day it names. The other readings take "ovoga zakona" for the amending law, in the Canton's version
(`Reading.amendingLaw`) or in the High Representative's (`Reading.decision`); the duty is then meetable
(`amendingLaw_meetable`, `decision_meetable`), and that is evidently what was meant. The finding rests on the first reading,
as BIH-0556 and BIH-0443 do.

**A duty, not an automatic effect.** "ujedinit će se" could be taken to unite the schools by operation of law. St. 2 speaks against it:
the united schools "imat će jednog direktora i pomoćnika direktora …, jedan upravni odbor škole i jedan sekretarijat", and
their running "uredit će se i organizirati"; somebody has to appoint, dismiss and organise. The act states duties
in the future tense elsewhere too (čl. 5 st. 1 "upotrebljavat će se", čl. 6 st. 1 "osigurat će se").
-/

namespace BihLaw.Findings.Bih1075

open BihLaw

/-- 11/01: the issue of 24 August 2001 (`meta.json`), in force on the eighth day after publication (čl. 127). -/
def published11 : Date := ⟨2001, 8, 24⟩
def inForce11 : Date := published11.addDays 8
theorem inForce11_eq : inForce11 = ⟨2001, 9, 1⟩ := by decide +kernel

/-- The High Representative's Decision of 7 July 2004: the first day the paragraph existed as a text. -/
def decisionDay : Date := ⟨2004, 7, 7⟩
/-- In force on 4 August 2004 (17/04 čl. 21). -/
def inForceDecision : Date := ⟨2004, 8, 4⟩

/-- 17/04: the issue of 30 December 2004, in force the next day (its čl. 21). -/
def published17 : Date := ⟨2004, 12, 30⟩
def inForce17 : Date := published17.addDays 1
theorem inForce17_eq : inForce17 = ⟨2004, 12, 31⟩ := by decide +kernel

/-- Whose entry into force "Danom stupanja na snagu ovoga zakona" names. -/
inductive Reading where
  /-- the act the paragraph stands in -/
  | act
  /-- the amending law as the High Representative enacted it -/
  | decision
  /-- the amending law 17/04 -/
  | amendingLaw
  deriving DecidableEq

def namedDay : Reading → Date
  | .act => inForce11
  | .decision => inForceDecision
  | .amendingLaw => inForce17

/-- A secondary school, with the schools it is to be united with, on a day. -/
structure Situation where
  /-- it uses the same school building as another school -/
  sharesBuilding : Bool
  /-- it is a branch school whose management and administration are not one with those of its main school -/
  separateBranch : Bool
  /-- teaching follows more than one curriculum there -/
  severalCurricula : Bool
  /-- the management and administration were already one before the paragraph was written -/
  alreadyUnited : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

/-- čl. 9a st. 1 (quoted above).

Conditions encoded: the schools share a building, or it is a branch school not united with its main school, or teaching follows
several curricula; on a day the paragraph governs (from 17/04's entry into force, 31 December 2004). No exception is written
elsewhere in the act (the amending law 15/12 is missing from the corpus).

Complying (conduct: the day the management and administration are united): schools already united need nothing (counting it as
complying only helps compliance); otherwise they are united on the day the paragraph names, a calendar day not before the
Decision that first contained the paragraph (7 July 2004), since nobody carries out a duty that is not yet written. Any later
bound only makes compliance harder. -/
def uniteAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 9a st. 1"
    enacted := 20041231
    scope := fun s =>
      (s.sharesBuilding = true ∨ s.separateBranch = true ∨ s.severalCurricula = true) ∧ inForce17 ≤ s.day
    deontic := .duty fun s d => s.alreadyUnited = true ∨ (d.Valid ∧ d = namedDay r ∧ decisionDay ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def unite : Norm Situation Date := uniteAt .act

/-- The witness: two schools in one building, each with its own management and administration, on 31 December 2004. -/
def witness : Situation :=
  { sharesBuilding := true, separateBranch := false, severalCurricula := false, alreadyUnited := false,
    day := ⟨2004, 12, 31⟩ }

/-- The witness in words: the paragraph governs the two schools from the day it enters into force. Complying would need them
united on 1 September 2001 and not before 7 July 2004, and no day is both. -/
theorem defect : ImpossibleDuty unite := by
  refine (impossibleDuty_iff (n := unite) rfl).2
    ⟨witness, ⟨⟨Or.inl rfl, by decide +kernel⟩, by simp [unite, uniteAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · subst h1
    exact absurd h2 (by decide +kernel)

/-- Control: if "ovoga zakona" is 17/04, uniting on 31 December 2004 complies in every situation the paragraph governs. -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (uniteAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := uniteAt .amendingLaw) rfl
    fun _ _ => ⟨inForce17, Or.inr ⟨by decide +kernel, rfl, by decide +kernel⟩⟩

/-- Control: so does uniting on 4 August 2004, if it is the High Representative's amending law. -/
theorem decision_meetable : ¬ ImpossibleDuty (uniteAt .decision) :=
  not_impossibleDuty_of_meetable (n := uniteAt .decision) rfl
    fun _ _ => ⟨inForceDecision, Or.inr ⟨by decide +kernel, rfl, by decide +kernel⟩⟩

end BihLaw.Findings.Bih1075

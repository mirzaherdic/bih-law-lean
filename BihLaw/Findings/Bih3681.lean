import BihLaw.Defeasible

/-!
# BIH-3681: first-instance court for a juvenile tried together with an adult: basic (RS courts law čl. 30) vs second-instance court (RS law on juveniles čl. 15 st. 2 with čl. 79 st. 2)

Formalized in MH-2654. "ZS": Zakon o sudovima Republike Srpske (37/12, published 27. 4. 2012, in force on the eighth day after, 5. 5. 2012; 44/15 and 100/17 left čl. 30
alone). "ZM": Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (13/10, published 22. 2. 2010, in force 2. 3. 2010, applied from 1. 1. 2011; 61/13 and 68/20
left čl. 13, 15 and 79 alone). The FBiH twin is BIH-2285, where the dates and clauses are different.

* ZS čl. 30: 'Osnovni sud nadležan je da u prvom stepenu sudi: a) u krivičnim predmetima: … 4) za bilo koji krivični postupak protiv maloljetnika,'
* ZM čl. 15 st. 1 and 2: 'За сва кривична дјела учињена од стране малољетника надлежан је да одлучује суд првог степена.' 'Суд другог степена надлежан је да одлучује о жалбама против
  одлука првостепених судова, а у случајевима из члана 79. став 2. овог закона, суди у првом степену.'
* ZM čl. 79 st. 2: 'Изузетно, након окончаног припремног поступка, а на образложен приједлог тужиоца, поступак према малољетнику може се спојити с поступком против пунољетног лица …
  само ако је спајање поступка неопходно за свестрано разјашњење ствари. О спајању поступка одлучује судија за малољетнике.'

**The courts.** The court above the basic one is the district court (ZS čl. 31 st. 2 a). The conduct is which court tries the juvenile's part at first instance.

**No reservation in item 4.** Item 1 of the same list has one ('ako posebnim zakonom nije određena nadležnost drugog suda'), and so has čl. 31 st. 1 a); item 4 has none, so `yields` is unset.
Read with the reservation of item 1, or if čl. 31 st. 3 ž) ('druge poslove određene zakonom') let the ZM's rule in, nothing would collide: `no_collision_if_reservation`.

**Priority.** The ZM's rule is strictly narrower, the ZS is later: *specialis* and *posterior* point opposite ways. No clause of the ZS orders it before or after other laws.

**Čl. 11 of the ZM**, in the text of 68/20 (in force 21. 7. 2020, later than the ZS): after three laws it names, 'и други прописи примјењују се ако овим законом није другачије прописано'. Whether 'други прописи' reaches the
ZS is open. If it does, the ZS gives way wherever the ZM says otherwise, and nothing collides: `no_collision_if_art11`. If it only names the laws that fill the gaps of the ZM (its title: 'Сходна примјена одредаба
других закона'), the conflict is genuine. The theorem `conflict` takes the second reading; the text does not decide.
-/

namespace BihLaw.Findings.Bih3681

/-- Criminal proceedings against one defendant, ready for trial at first instance. Ages in completed years. -/
structure Trial where
  ageAtOffence : Nat
  ageNow : Nat
  /-- The offence was committed together with an adult (ZM čl. 79 st. 1). -/
  withAdult : Bool
  /-- The preparatory proceedings are finished (ZM čl. 79 st. 2). -/
  preparatoryFinished : Bool
  /-- The prosecutor made a reasoned motion for joinder (ZM čl. 79 st. 2). -/
  motion : Bool
  /-- The judge for juveniles joined the case with the adult's, and it was not separated again (ZM čl. 79 st. 2, 4). -/
  joined : Bool
  deriving Repr

/-- The court that tries this defendant at first instance. -/
inductive Court where
  | basic
  | district
  deriving DecidableEq, Repr

/-- A juvenile: 14 to 17 at the time of the offence (ZM čl. 2 and 3; the ZS has no definition). -/
def Trial.juvenile (s : Trial) : Prop := 14 ≤ s.ageAtOffence ∧ s.ageAtOffence < 18

def juvenileLawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

/-- The ground for joinder, judged by the judge for juveniles without appeal (ZM čl. 79 st. 2 and 5). -/
def necessary : OpenTerm Trial :=
  { term := "неопходно за свестрано разјашњење ствари"
    source := juvenileLawSource "čl. 79 st. 2"
    decidedBy := "the judge for juveniles, on the prosecutor's motion; no appeal (čl. 79 st. 5)"
    why := "the law gives no criteria" }

/-- ZS čl. 30, item a) 4) (quoted above). Condition: criminal proceedings against a juvenile ('bilo koji'). Compliant: the basic court. -/
def basicCourt : Norm Trial Court :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o sudovima Republike Srpske",
        gazette := "Službeni glasnik Republike Srpske 37/12, 44/15, 100/17", article := "čl. 30" }
    enacted := 20120505
    scope := fun s => s.juvenile
    deontic := .duty fun _ c => c = .basic }

/-- ZM čl. 15 st. 2 with čl. 79 st. 2 (quoted above). Conditions: a juvenile, under 23 at the trial (čl. 14), an offence together with an adult,
preparatory proceedings finished, the prosecutor's motion, joinder necessary and ordered. Compliant: the second-instance court. -/
def secondInstanceCourt : Norm Trial Court :=
  { source := juvenileLawSource "čl. 15 st. 2, čl. 79 st. 2"
    enacted := 20100302
    scope := fun s => s.juvenile ∧ s.ageNow < 23 ∧ s.withAdult = true ∧ s.preparatoryFinished = true ∧ s.motion = true ∧
      necessary.Holds s ∧ s.joined = true
    deontic := .duty fun _ c => c = .district }

/-- A 17-year-old charged with an adult with one theft; the cases were joined. -/
def witness : Trial :=
  { ageAtOffence := 17, ageNow := 17, withAdult := true, preparatoryFinished := true, motion := true, joined := true }

/-- The narrower norm is that of the ZM: a juvenile tried alone falls under the ZS rule only. -/
theorem special : PrevailsBy .specialis secondInstanceCourt basicCourt :=
  ⟨rfl, rfl, fun _ h => h.1, { witness with withAdult := false }, by show Trial.juvenile _; unfold Trial.juvenile; decide,
    fun h => Bool.false_ne_true h.2.2.1⟩

/-- The ZS is the later law. -/
theorem later : PrevailsBy .posterior basicCourt secondInstanceCourt :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem governed (h : Determined [necessary] witness) : secondInstanceCourt.scope witness :=
  ⟨by unfold Trial.juvenile; decide, by decide, rfl, rfl, rfl, h necessary (List.Mem.head _), rfl⟩

theorem collide (h : Determined [necessary] witness) : Collide basicCourt secondInstanceCourt witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl (governed h).1, Norm.applies_of_no_exceptions rfl (governed h), ?_⟩
  intro c ⟨h1, h2⟩
  rw [h1] at h2
  exact Court.noConfusion h2

/-- The witness in words: a 17-year-old and an adult are charged with one theft; after the preparatory proceedings the judge for juveniles finds joinder necessary and joins the
cases on the prosecutor's motion. ZS čl. 30 gives the trial of the juvenile to the basic court, ZM čl. 15 st. 2 to the court of second instance. The ZM is special, the ZS later. -/
theorem conflict (h : Determined [necessary] witness) : GenuineConflict basicCourt secondInstanceCourt :=
  ⟨witness, collide h, (unsettled_specialis_posterior special later).2, (unsettled_specialis_posterior special later).1⟩

/-! ## Other readings -/

/-- The ZS rule with an exception for every case in which the ZM's rule governs. -/
def basicCourtUnless (src : Source) : Norm Trial Court :=
  { basicCourt with exceptions := [{ source := src, holds := secondInstanceCourt.scope }] }

theorem no_collision_if_excepted (src : Source) (s : Trial) : ¬ Collide (basicCourtUnless src) secondInstanceCourt s :=
  fun h => not_collide_of_defeated_left ⟨_, List.Mem.head _, h.2.1.1⟩ h

/-- If 'други прописи' in čl. 11 of the ZM reaches the ZS, the ZS does not apply where the ZM says otherwise. -/
theorem no_collision_if_art11 (s : Trial) :
    ¬ Collide (basicCourtUnless (juvenileLawSource "čl. 11")) secondInstanceCourt s :=
  no_collision_if_excepted _ s

/-- If item 4 were read with the reservation item 1 has for special laws. -/
theorem no_collision_if_reservation (s : Trial) :
    ¬ Collide (basicCourtUnless basicCourt.source) secondInstanceCourt s :=
  no_collision_if_excepted _ s

/-- 'Postupak protiv maloljetnika' read as proceedings against juveniles alone. -/
def onlyAlone : Norm Trial Court :=
  { basicCourt with scope := fun s => s.juvenile ∧ s.joined = false }

/-- On that reading the joined trial falls under the ZM only and nothing collides. -/
theorem no_collision_if_joined_trial_apart (s : Trial) : ¬ Collide onlyAlone secondInstanceCourt s := by
  intro ⟨h1, h2, _⟩
  have e : s.joined = true := h2.1.2.2.2.2.2.2
  exact Bool.false_ne_true (h1.1.2.symm.trans e)

end BihLaw.Findings.Bih3681

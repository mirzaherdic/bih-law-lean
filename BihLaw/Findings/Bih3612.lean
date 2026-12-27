import BihLaw.Defeasible

/-!
# BIH-3612: first-instance court for a juvenile tried together with an adult in Republika Srpska: basic court (courts law čl. 30 tač. a) vs second-instance court (law on juveniles čl. 15 st. 2 with čl. 79 st. 2)

Formalized in MH-2440, on the model of BIH-2285 (Federation). "ZS": Zakon o sudovima Republike Srpske (37/12, published 27. 4. 2012, in force on the
eighth day; 44/15 and 100/17 left čl. 30 as it was). "ZM": Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (13/10, in
force 1. 1. 2011 by its čl. 201; 61/13 and 68/20 left čl. 13 to 15 and 79 as they were).

* ZS čl. 30: 'Osnovni sud nadležan je da u prvom stepenu sudi: a) u krivičnim predmetima: … 4) za bilo koji krivični postupak protiv maloljetnika,'
* ZM čl. 15 st. 2: 'Суд другог степена надлежан је да одлучује о жалбама против одлука првостепених судова, а у случајевима из члана 79. став 2. овог
  закона, суди у првом степену.'
* ZM čl. 79 st. 2: 'Изузетно, након окончаног припремног поступка, а на образложен приједлог тужиоца, поступак према малољетнику може се спојити с
  поступком против пунољетног лица и спровести по одредбама овог закона само ако је спајање поступка неопходно за свестрано разјашњење ствари. О
  спајању поступка одлучује судија за малољетнике.'

**The courts.** The court that decides on appeals from the basic court is the district court (ZS čl. 31 st. 2 tač. a). The conduct is which court
tries the juvenile's part at first instance.

**No clause in the ZS.** Item 1 of the same list has a reservation ('ako posebnim zakonom nije određena nadležnost drugog suda'), item 4 has none, and
the ZS has no article on contrary laws (unlike FBiH čl. 80 st. 2, BIH-2285).

**Priority.** The ZM rule is strictly narrower and earlier, the ZS rule general and later: the two rules of priority point opposite ways.

**The open question: ZM čl. 11.** 'Одредбе Кривичног законика …, Закона о кривичном поступку …, Закона о извршењу … и други прописи примјењују се ако
овим законом није другачије прописано.' If 'други прописи' takes in the ZS, čl. 30 does not apply where the ZM names another court, and nothing
collides (`no_collision_if_art11`). Its present wording is of 68/20, later than the ZS. The theorem `conflict` takes the other reading: the article
('Сходна примјена одредаба других закона') says how the criminal laws fill the gaps of the ZM and is no clause on the competence of courts.
-/

namespace BihLaw.Findings.Bih3612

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
  /-- The judge for juveniles joined the case with the adult's (ZM čl. 79 st. 2), and it was not separated again (st. 4). -/
  joined : Bool
  /-- The offence carries more than ten years or long-term imprisonment (ZS čl. 31 st. 1 tač. a). -/
  overTenYears : Bool
  deriving Repr

/-- The court that tries this defendant at first instance. -/
inductive Court where
  | basic
  | district
  deriving DecidableEq, Repr

/-- A juvenile: 14 to 17 at the time of the offence (ZM čl. 2 st. 3; the ZS has no definition). -/
def Trial.juvenile (s : Trial) : Prop := 14 ≤ s.ageAtOffence ∧ s.ageAtOffence < 18

def courtsLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o sudovima Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 37/12, 44/15, 100/17", article }

def juvenileLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

/-- The ground for joinder, judged by the judge for juveniles without appeal (ZM čl. 79 st. 2 and 5). -/
def necessary : OpenTerm Trial :=
  { term := "ако је спајање поступка неопходно за свестрано разјашњење ствари"
    source := juvenileLaw "čl. 79 st. 2"
    decidedBy := "the judge for juveniles, on the prosecutor's motion; no appeal (čl. 79 st. 5)"
    why := "the law gives no criteria" }

/-- ZS čl. 30 tač. a, item 4 (quoted above). Condition: criminal proceedings against a juvenile ('bilo koji'). Compliant: the basic court. -/
def basicCourt : Norm Trial Court :=
  { source := courtsLaw "čl. 30 tač. a"
    enacted := 20120505
    scope := fun s => s.juvenile
    deontic := .duty fun _ c => c = .basic }

/-- ZM čl. 15 st. 2 with čl. 79 st. 2 (quoted above). Conditions: a juvenile, under 23 at the trial (čl. 14), an offence together with an adult,
preparatory proceedings finished, the prosecutor's motion, joinder necessary and ordered. Compliant: the second-instance court. -/
def secondInstanceCourt : Norm Trial Court :=
  { source := juvenileLaw "čl. 15 st. 2, čl. 79 st. 2"
    enacted := 20110101
    scope := fun s => s.juvenile ∧ s.ageNow < 23 ∧ s.withAdult = true ∧ s.preparatoryFinished = true ∧ s.motion = true ∧
      necessary.Holds s ∧ s.joined = true
    deontic := .duty fun _ c => c = .district }

/-- A 17-year-old charged with an adult with one aggravated murder (Krivični zakonik Republike Srpske čl. 125 st. 1); the cases were joined. -/
def witness : Trial :=
  { ageAtOffence := 17, ageNow := 17, withAdult := true, preparatoryFinished := true, motion := true, joined := true, overTenYears := true }

/-- The same with an offence of up to ten years. -/
def lighter : Trial := { witness with overTenYears := false }

/-- The narrower norm is that of the ZM: a juvenile tried alone falls under the ZS rule only. -/
theorem special : PrevailsBy .specialis secondInstanceCourt basicCourt :=
  ⟨rfl, rfl, fun _ h => h.1, { witness with withAdult := false }, by show Trial.juvenile _; unfold Trial.juvenile; decide,
    fun h => Bool.false_ne_true h.2.2.1⟩

/-- The ZS is the later law. -/
theorem later : PrevailsBy .posterior basicCourt secondInstanceCourt :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem unsettled : ¬ Settled basicCourt secondInstanceCourt ∧ ¬ Settled secondInstanceCourt basicCourt :=
  And.symm (unsettled_specialis_posterior special later)

/-- Wherever the ZM rule governs, the two name different courts. -/
theorem collide_of_scope {s : Trial} (h : secondInstanceCourt.scope s) : Collide basicCourt secondInstanceCourt s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h.1, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c ⟨h1, h2⟩
  rw [h1] at h2
  exact Court.noConfusion h2

theorem governed {s : Trial} (hj : s.ageAtOffence = 17) (hn : s.ageNow = 17) (ha : s.withAdult = true)
    (hp : s.preparatoryFinished = true) (hm : s.motion = true) (hs : s.joined = true) (h : Determined [necessary] s) :
    secondInstanceCourt.scope s :=
  ⟨by unfold Trial.juvenile; omega, by omega, ha, hp, hm, h necessary (List.Mem.head _), hs⟩

/-- The witness in words: a 17-year-old and an adult are charged with one aggravated murder; after the preparatory proceedings the judge for juveniles
finds joinder necessary and joins the cases on the prosecutor's motion. ZS čl. 30 gives the trial of the juvenile to the basic court, ZM čl. 15 st. 2
to the district court as the court of second instance. -/
theorem conflict (h : Determined [necessary] witness) : GenuineConflict basicCourt secondInstanceCourt :=
  ⟨witness, collide_of_scope (governed rfl rfl rfl rfl rfl rfl h), unsettled⟩

/-- The same for an offence of up to ten years: neither text makes the penalty a condition. -/
theorem conflict_lighter (h : Determined [necessary] lighter) : GenuineConflict basicCourt secondInstanceCourt :=
  ⟨lighter, collide_of_scope (governed rfl rfl rfl rfl rfl rfl h), unsettled⟩

/-! ## Other readings -/

/-- ZM čl. 11 read as reaching the ZS: other regulations apply only where the ZM does not provide otherwise, and in these cases it does. -/
def art11 : Exception Trial :=
  { source := juvenileLaw "čl. 11", holds := secondInstanceCourt.scope }

/-- On that reading nothing collides: the district court tries the joined case. The same follows if item 4 is read with the reservation of item 1. -/
theorem no_collision_if_art11 (s : Trial) : ¬ Collide { basicCourt with exceptions := [art11] } secondInstanceCourt s :=
  fun h => h.1.2 art11 (List.Mem.head _) h.2.1.1

/-- ZM čl. 15 st. 2 read as reaching only offences the district court tries for the adult ('судијом надлежног суда', čl. 79 st. 3). -/
def onlyOverTen : Norm Trial Court :=
  { secondInstanceCourt with scope := fun s => secondInstanceCourt.scope s ∧ s.overTenYears = true }

/-- That narrower reading does not remove the conflict. -/
theorem conflict_if_only_over_ten (h : Determined [necessary] witness) : GenuineConflict basicCourt onlyOverTen := by
  have hs := governed (s := witness) rfl rfl rfl rfl rfl rfl h
  have hc := collide_of_scope hs
  have sp : PrevailsBy .specialis onlyOverTen basicCourt :=
    ⟨rfl, rfl, fun _ h => h.1.1, { witness with withAdult := false },
      by show Trial.juvenile _; unfold Trial.juvenile; decide, fun h => Bool.false_ne_true h.1.2.2.1⟩
  exact ⟨witness, ⟨hc.1, Norm.applies_of_no_exceptions rfl ⟨hs, rfl⟩, hc.2.2⟩, And.symm (unsettled_specialis_posterior sp later)⟩

/-- 'Krivični postupak protiv maloljetnika' read as proceedings against juveniles alone. -/
def onlyAlone : Norm Trial Court :=
  { basicCourt with scope := fun s => s.juvenile ∧ s.joined = false }

/-- On that reading the joined trial falls under the ZM only and nothing collides. -/
theorem no_collision_if_joined_trial_apart (s : Trial) : ¬ Collide onlyAlone secondInstanceCourt s := by
  intro ⟨h1, h2, _⟩
  have e : s.joined = true := h2.1.2.2.2.2.2.2
  exact Bool.false_ne_true (h1.1.2.symm.trans e)

end BihLaw.Findings.Bih3612

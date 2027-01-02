import BihLaw.Defeasible

/-!
# BIH-4195: identity of a witness under threat: to be disclosed at the latest when the witness testifies (RS Zakon o zaštiti svjedoka u krivičnom postupku čl. 12 st. 8) vs the court may keep the data confidential for up to 30 years (čl. 13 st. 1)

Examined in MH-3674: **no conflict**. Čl. 12 st. 8 says what the defence learns, čl. 13 what becomes public. This is an inference from the law's words, no clause.

**The law** (Službeni glasnik Republike Srpske 48/03):
* čl. 12 ('Ограничење права оптуженог и његовог браниоца да прегледа списе и документацију') st. 8: 'Суд је обавезан да, чим то буде могуће, како би се одбрана припремила за испитивање свједока, открије податке на које се односи рјешење из става 1. овог
  члана. Ови подаци морају бити откривени најкасније у вријеме када свједок даје исказ на главном претресу.'
* čl. 13 ('Додатне мјере за обезбјеђење анонимности свједока') st. 1: where there is reason to fear that the witness would be endangered 'ако се неки или сви лични подаци свједока објелодане' and that the danger will last after the testimony, 'суд може, по
  службеној дужности или на приједлог странака или браниоца, одлучити да лични подаци свједока остану повјерљиви у трајању за које се одреди да је то потребно, а највише 30 година након што одлука постане правоснажна'.

**Why čl. 13 is read towards the public**
1. The words. Čl. 12 speaks of 'откривање', for the preparation of the defence; the condition of čl. 13 is that the data 'објелодане', are made public.
2. Counsel may propose the measure (st. 1), also for a witness of the defence.
3. A witness whose identity the defence never learns has rules of their own, čl. 14 to 23: a graver danger, a panel of three, an appeal (čl. 17), a promise that the identity is disclosed to nobody but the panel and the recorder (čl. 19 st. 2 b), written
  questions. Čl. 23 forbids a judgment resting only on such testimony, and names čl. 11 and 14 to 22, not čl. 13. If čl. 13 hid the witness from the defence for 30 years without any of this, those articles would be of little use.
4. Practice on the same words of the state law (21/03, čl. 12 st. 8, 13 st. 1): the Court of BiH, X-KR-07/419 (Bundalo and others, first instance), made the data secret for at most 20 years after finality under čl. 12 and 13, also for
  witnesses of the defence, who testified in the courtroom or from another room while the public was kept from their names and pictures.

Against it: čl. 13 does not say from whom the data are kept, and the heading and st. 2 (a screen, a changed voice) can also serve against the accused. With that reading the two collide (`conflict_if_also_from_defence`).

The state (čl. 12, 13), Federation (čl. 13, 14) and Brčko (čl. 12, 13) laws use nearly the same words; no finding on them exists yet.
-/

namespace BihLaw.Findings.Bih4195

open BihLaw

/-- The main trial, for a witness under threat. -/
structure Trial where
  /-- the data were kept confidential by a ruling under čl. 12 st. 1 -/
  earlierRuling : Bool
  /-- the witness is testifying -/
  testifying : Bool
  /-- making the data public would seriously endanger the witness or the family, also after the testimony (čl. 13 st. 1) -/
  lastingDanger : Bool
  deriving Repr

/-- What the court does with the personal data of the witness. -/
structure Handling where
  shownToDefence : Bool
  madePublic : Bool
  deriving Repr, DecidableEq

inductive Reading where
  | towardsPublic
  | alsoFromDefence
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti svjedoka u krivičnom postupku", gazette := "Službeni glasnik Republike Srpske 48/03", article }

/-- Čl. 12 st. 8 (quoted above). Conditions: a ruling under st. 1, the witness testifies. Compliant: the defence learns the data. -/
def discloseToDefence : Norm Trial Handling :=
  { source := src "čl. 12 st. 8"
    enacted := 20030701
    scope := fun s => s.earlierRuling = true ∧ s.testifying = true
    deontic := .duty fun _ c => c.shownToDefence = true }

/-- Čl. 13 st. 1 (quoted above). Condition: the lasting danger, which the court finds. Allowed: the data are not made public. Read towards the public, čl. 13 gives no leave to keep back from the defence what čl. 12 st. 8 has it learn. -/
def keepConfidential (r : Reading) : Norm Trial Handling :=
  { source := src "čl. 13 st. 1"
    enacted := 20030701
    scope := fun s => s.lastingDanger = true
    deontic := .permission fun s c => c.madePublic = false ∧
      (r = .towardsPublic → s.earlierRuling = true → s.testifying = true → c.shownToDefence = true) }

/-- No case collides: the court shows the data to the defence and keeps them from everyone else. -/
theorem not_genuine : ¬ GenuineConflict discloseToDefence (keepConfidential .towardsPublic) := by
  intro ⟨_, ⟨h12, _, c, hc, hn⟩, _⟩
  exact hn (hc.2 rfl h12.1.1 h12.1.2)

/-- One handling keeps čl. 12 st. 8 and makes full use of the power of čl. 13. -/
theorem both_honoured (s : Trial) (r : Reading) : ∃ c : Handling, c.madePublic = false ∧ c.shownToDefence = true ∧
    (c.madePublic = false ∧ (r = .towardsPublic → s.earlierRuling = true → s.testifying = true → c.shownToDefence = true)) :=
  ⟨⟨true, false⟩, rfl, rfl, rfl, fun _ _ _ => rfl⟩

/-- Control, the reading not taken: if čl. 13 also let the court keep the data from the defence, the two would collide and nothing would settle them (one act, crossing conditions). -/
theorem conflict_if_also_from_defence : GenuineConflict discloseToDefence (keepConfidential .alsoFromDefence) := by
  refine ⟨⟨true, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ⟨false, false⟩, ⟨rfl, fun h => Reading.noConfusion h⟩,
      fun h => Bool.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, true, false⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := ⟨false, true, true⟩) rfl (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih4195

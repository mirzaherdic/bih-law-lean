import BihLaw.Defeasible

/-!
# BIH-4194: personal data of a witness under threat after the indictment: kept from the defence by order of the judge (RS Zakon o zaštiti svjedoka u krivičnom postupku čl. 12 st. 1) vs the defence may inspect all files and evidence (Zakon o krivičnom postupku čl. 55 st. 3)

Formalized in MH-3674. The result rests on one open term and on a reading of čl. 156 of the procedure law (`Reading`); no words decide the reading.

**The witness law** ("W", 48/03, in force 1. 7. 2003, čl. 27), čl. 12, headed 'Ограничење права оптуженог и његовог браниоца да прегледа списе и документацију':
* st. 1: 'Изузетно, ако би откривање неких или свих личних података свједока или других података допринијело откривању идентитета свједока и озбиљно довело у опасност свједока под пријетњом, судија за претходни поступак може, на приједлог тужиоца,
  рјешењем одредити да неки или сви лични подаци свједока остану повјерљиви и након подизања оптужнице.'
* st. 8: the data must be disclosed at the latest when the witness testifies at the main trial.
* čl. 3 st. 1: who is a witness under threat. Čl. 3 st. 4: 'Заштићени свједок је онај свједок који се саслушава према одредбама члана 14. до 23. овог закона.'

**The procedure law** ("ZKP", 53/12 of 11. 6. 2012, in force on the eighth day after publication, čl. 430):
* čl. 55 st. 3: 'Након подизања оптужнице, бранилац, осумњичени, односно оптужени имају право увида у све списе и доказе.' St. 1 has an exception for the investigation, st. 3 none.
* čl. 156, headed 'Заштићени свједок': 'На положај заштићеног свједока у поступку пред судом примјењују се одредбе посебног закона.'

**Priority.** W is the earlier and special rule, ZKP the later and general one: the two rules point opposite ways.

**Readings of čl. 156**
* `.protectedOnly`, the theorem's: 'заштићени свједок' is the term of the special law itself, a witness heard under its čl. 14 to 23. ZKP does not define it. Then čl. 156 does not reach the witness under threat of čl. 12.
* `.everyWitnessOfW`: the words mean every witness the special law protects. ZKP names no other reference to that law, so without this reading it would ignore most of it, and čl. 242 has the indictment name witnesses by 'псеудонима заштићених свједока'.
  Then ZKP gives way to W and nothing collides (`no_collision_if_reference_covers`). A fair reading, and the main objection.
-/

namespace BihLaw.Findings.Bih4194

open BihLaw

/-- Data in the file which the defence asks to see. -/
structure Request where
  /-- the indictment has been filed -/
  indicted : Bool
  /-- they are personal data of a witness, or would help to find out who the witness is -/
  identifies : Bool
  /-- the witness is one under threat (W čl. 3 st. 1) -/
  underThreat : Bool
  /-- the witness is heard under W čl. 14 to 23 -/
  protectedHearing : Bool
  /-- the prosecutor has moved that the data stay confidential -/
  motion : Bool
  /-- the witness testifies or has testified at the main trial -/
  testified : Bool
  deriving Repr

/-- Whether the defence is shown the data. -/
abbrev Shown := Bool

inductive Reading where
  | protectedOnly
  | everyWitnessOfW
  deriving Repr, DecidableEq

def wSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti svjedoka u krivičnom postupku", gazette := "Službeni glasnik Republike Srpske 48/03", article }

def zkpSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске", gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article }

/-- The danger that disclosure would bring. -/
def seriousDanger : OpenTerm Request :=
  { term := "озбиљно довело у опасност", source := wSource "čl. 12 st. 1"
    decidedBy := "the judge for the preliminary proceedings; no appeal (čl. 12 st. 4), the court may revoke the ruling (st. 6)"
    why := "the law gives no measure of the danger that disclosure must bring" }

/-- W čl. 12 st. 1 (quoted above). Conditions: after the indictment, data that help to identify a witness under threat, the prosecutor's motion, a serious danger. Exception: st. 8, once the witness testifies. Allowed: the data are not shown. -/
def keepConfidential : Norm Request Shown :=
  { source := wSource "čl. 12 st. 1"
    enacted := 20030701
    scope := fun s => s.indicted = true ∧ s.identifies = true ∧ s.underThreat = true ∧ s.motion = true ∧ seriousDanger.Holds s
    exceptions := [{ source := wSource "čl. 12 st. 8", holds := fun s => s.testified = true }]
    deontic := .permission fun _ c => c = false }

/-- ZKP čl. 55 st. 3 (quoted above): the right of the defence, as the duty of whoever holds the file. Condition: the indictment. Exception: čl. 156, for the witnesses it reaches. Compliant: the data are shown. -/
def inspectAll (r : Reading) : Norm Request Shown :=
  { source := zkpSource "čl. 55 st. 3"
    enacted := 20120619
    scope := fun s => s.indicted = true
    exceptions := [{ source := zkpSource "čl. 156",
                     holds := fun s => s.identifies = true ∧ (s.protectedHearing = true ∨ (r = .everyWitnessOfW ∧ s.underThreat = true)) }]
    deontic := .duty fun _ c => c = true }

/-- Indicted; the name and address of a witness under threat, not heard under čl. 14 to 23; the prosecutor's motion; the main trial has not reached the witness. -/
def witness : Request := ⟨true, true, true, false, true, false⟩

theorem keep_applies (h : Determined [seriousDanger] witness) : keepConfidential.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩, ?_⟩
  intro e he
  cases List.mem_singleton.1 he
  exact fun h => Bool.noConfusion h

theorem inspect_applies : (inspectAll .protectedOnly).applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  cases List.mem_singleton.1 he
  exact fun h => h.2.elim (fun h => Bool.noConfusion h) (fun h => Reading.noConfusion h.1)

/-- W čl. 12 is the special rule, ZKP the later one. -/
theorem rules_point_apart (r : Reading) : PrevailsBy .specialis keepConfidential (inspectAll r) ∧ PrevailsBy .posterior (inspectAll r) keepConfidential :=
  ⟨⟨rfl, rfl, fun _ h => h.1, { witness with underThreat := false }, rfl, fun h => Bool.noConfusion h.2.2.1⟩,
    rfl, rfl, (by decide : (zkpSource "").act ≠ (wSource "").act), (by decide : 0 < 20030701), (by decide : 20030701 < 20120619)⟩

/-- The witness in words: an indictment has been filed. The family of a witness is threatened because of the testimony, and the judge, on the prosecutor's motion, finds that disclosing the witness's name and address would seriously endanger them. Before
the witness is heard, defence counsel asks to see the whole file. W čl. 12 lets the judge keep the name and address back; ZKP čl. 55 st. 3 gives counsel all files and evidence. -/
theorem conflict (h : Determined [seriousDanger] witness) : GenuineConflict keepConfidential (inspectAll .protectedOnly) :=
  ⟨witness, ⟨keep_applies h, inspect_applies, false, rfl, fun hc => Bool.noConfusion hc⟩,
    unsettled_specialis_posterior (rules_point_apart _).1 (rules_point_apart _).2⟩

/-! ## Controls -/

/-- If čl. 156 reaches every witness the special law protects, nothing collides. -/
theorem no_collision_if_reference_covers (s : Request) : ¬ Collide keepConfidential (inspectAll .everyWitnessOfW) s :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) ⟨h.1.1.2.1, .inr ⟨rfl, h.1.1.2.2.1⟩⟩

/-- For a witness heard under W čl. 14 to 23 nothing collides on either reading. -/
theorem no_collision_for_protected (r : Reading) (s : Request) (hp : s.protectedHearing = true) : ¬ Collide keepConfidential (inspectAll r) s :=
  fun h => h.2.1.2 _ (List.mem_singleton.2 rfl) ⟨h.1.1.2.1, .inl hp⟩

/-- The collision ends when the witness testifies (W čl. 12 st. 8). -/
theorem no_collision_after_testimony (r : Reading) (s : Request) (ht : s.testified = true) : ¬ Collide keepConfidential (inspectAll r) s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) ht

end BihLaw.Findings.Bih4194

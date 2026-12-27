import BihLaw.Defeasible

/-!
# BIH-3829: a taxpayer's appeal against a Brčko ruling that assesses additional tax after a control of the return: it does not suspend enforcement (Zakon o Poreznoj upravi čl. 45 st. 3) and it does (čl. 47 st. 3)

Zakon o Poreznoj upravi Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 11/20. Formalized in MH-78.

* čl. 43 st. 1: "O izvršenoj kontroli sačinjava se zapisnik …"
* čl. 44: "Rješenje o utvrđivanju poreznih obaveza donosi se u roku od osam dana: a) od dana dostavljanja zapisnika poreznom obvezniku, ukoliko
  nije uložen prigovor; b) od dana prijema prigovora."
* čl. 45 st. 1: "Na rješenja o utvrđivanju poreznih obaveza porezni obveznik ima pravo žalbe u roku od osam dana od dana dostavljanja rješenja."
* čl. 45 st. 3: "Žalba ne odlaže izvršenje rješenja."
* čl. 46 st. 3 b): "po usklađivanju iznosa porezne obaveze prijavljene u poreznoj prijavi na osnovu rezultata kontrole porezne prijave i svih
  informacija kojima raspolaže Porezna uprava;" c): "po podnošenju porezne prijave koju je Porezna uprava pripremila po službenoj dužnosti …"
* čl. 46 st. 4: "U slučaju iz stava 3 tački b) i c) ovog člana Porezna uprava donosi rješenje o utvrđivanju dodatne porezne obaveze."
* čl. 47 st. 1: "Protiv rješenja iz člana 46 stava 4 ovog zakona, žalbu može uložiti porezni obveznik …"; st. 3: "Žalba odlaže izvršenje rješenja."

**The reading.** Čl. 45 speaks of the ruling of čl. 44, which has the same name and stands just before it in the chapter on control: a ruling issued
on the record of a control. Čl. 47 speaks of rulings under čl. 46 st. 4. The conditions cross. A control may end in a ruling where no return was filed,
so that there is no declared amount to adjust (čl. 38 st. 2: a control also rests on books, stocks and other evidence); a ruling on a return the
Administration made itself (c) needs no control. A ruling that adjusts a declared amount to the results of a control falls under both.

**The reading not taken** (`Reading.everyAssessment`): čl. 45 st. 1 names every assessment ruling, wherever issued. Čl. 47 is then the narrower rule and
prevails (`settled_if_every_assessment`). No words of the act choose expressly; the reading taken is an inference from čl. 44 and the chapter.

The situation is an appeal lodged in time by the taxpayer: the only appeal čl. 45 knows (čl. 47 also gives one to others with a legal interest). Cases open
when the law entered into force are left to the old law (čl. 85 st. 1) and are outside it.
-/

namespace BihLaw.Findings.Bih3829

open BihLaw

/-- A ruling of the Tax Administration against which the taxpayer has appealed in time (eight days, čl. 45 st. 1, čl. 47 st. 2). -/
structure Ruling where
  /-- it assesses tax liabilities ("rješenje o utvrđivanju … porezne obaveze") -/
  assesses : Bool
  /-- it is issued on the record of a control (čl. 43, 44) -/
  onControlRecord : Bool
  /-- it adjusts the liability declared in a return to the results of the control of that return (čl. 46 st. 3 b) -/
  adjustsReturn : Bool
  /-- it follows a return the Administration prepared ex officio (čl. 46 st. 3 c) -/
  exOfficioReturn : Bool

/-- What happens to enforcement until the appeal is decided. -/
inductive Enforcement where
  | proceeds
  | waits
  deriving DecidableEq

/-- Which rulings čl. 45 means by "rješenja o utvrđivanju poreznih obaveza". -/
inductive Reading where
  /-- those of čl. 44, after a control -/
  | afterControl
  /-- every ruling that assesses a liability -/
  | everyAssessment

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o Poreznoj upravi Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 11/20", article }

/-- Čl. 45 st. 3 with st. 1 and čl. 44 (quoted above). Conditions: a ruling that assesses liabilities, on the first reading issued on the record of a
control. Compliant: the appeal does not hold enforcement up. -/
def noSuspensionAt (r : Reading) : Norm Ruling Enforcement :=
  { source := src "čl. 45 st. 3",
    scope := fun s => s.assesses = true ∧ match r with
      | .afterControl => s.onControlRecord = true
      | .everyAssessment => True
    deontic := .duty fun _ e => e = .proceeds }

def noSuspension : Norm Ruling Enforcement := noSuspensionAt .afterControl

/-- Čl. 47 st. 3 with st. 1 and čl. 46 st. 3 and 4 (quoted above). Conditions: a ruling that assesses an additional liability in case b) or c).
Compliant: enforcement waits for the decision on the appeal. -/
def suspension : Norm Ruling Enforcement :=
  { source := src "čl. 47 st. 3",
    scope := fun s => s.assesses = true ∧ (s.adjustsReturn = true ∨ s.exOfficioReturn = true)
    deontic := .duty fun _ e => e = .waits }

/-- The conditions cross. -/
theorem unsettled : ¬ Settled noSuspension suspension ∧ ¬ Settled suspension noSuspension :=
  unsettled_within_act_of_incomparable rfl
    -- a control of a trader who filed no return
    (not_moreSpecific_of (t := ⟨true, true, false, false⟩) ⟨rfl, rfl⟩ (fun h => h.2.elim Bool.noConfusion Bool.noConfusion))
    -- a return made ex officio, without a control
    (not_moreSpecific_of (t := ⟨true, false, false, true⟩) ⟨rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a company declared its profit tax; the inspectors control the return, their record finds 40.000 KM more, and a ruling
issued on the record adjusts the declared liability. The company appeals on the fifth day. It is a ruling of čl. 44, so čl. 45 st. 3 has enforcement go
on; it is a ruling of čl. 46 st. 3 b) and st. 4, so čl. 47 st. 3 has it wait. -/
theorem conflict : GenuineConflict noSuspension suspension :=
  ⟨⟨true, true, true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
      fun _ h => Enforcement.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled⟩

/-- Control, the reading not taken: if čl. 45 covers every assessment ruling, čl. 47 is the special rule and prevails. -/
theorem settled_if_every_assessment : Settled suspension (noSuspensionAt .everyAssessment) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, trivial⟩, ⟨true, true, false, false⟩, ⟨rfl, trivial⟩, fun h => h.2.elim Bool.noConfusion Bool.noConfusion⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: a control ruling that adjusts no return, made or filed, collides with nothing. -/
theorem apart_without_return (s : Ruling) (h1 : s.adjustsReturn = false) (h2 : s.exOfficioReturn = false) :
    ¬ Collide noSuspension suspension s := by
  intro ⟨_, hb, _⟩
  have h := hb.1.2
  rw [h1, h2] at h
  exact h.elim Bool.noConfusion Bool.noConfusion

end BihLaw.Findings.Bih3829
